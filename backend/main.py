from datetime import datetime, timedelta, timezone
from enum import Enum
import base64, hashlib, hmac, json, os, secrets
from typing import Optional

import requests

from dotenv import load_dotenv

from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel, ConfigDict, EmailStr, Field
from sqlalchemy import create_engine, ForeignKey, String, Integer, Float, DateTime, Text, func
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, relationship, sessionmaker, Session

load_dotenv()

DATABASE_URL = os.getenv(
    "DATABASE_URL", "sqlite:///./eventflex.db"
).strip()

if DATABASE_URL.startswith("postgres://"):
    DATABASE_URL = "postgresql+psycopg://" + DATABASE_URL[len("postgres://"):]
elif DATABASE_URL.startswith("postgresql://"):
    DATABASE_URL = "postgresql+psycopg://" + DATABASE_URL[len("postgresql://"):]

SECRET_KEY = os.getenv("EVENTFLEX_SECRET_KEY", "CHANGE_THIS_DEV_SECRET_BEFORE_DEPLOYING")
TOKEN_HOURS = int(os.getenv("TOKEN_HOURS", "24"))
BREVO_API_KEY = os.getenv("BREVO_API_KEY", "")
BREVO_SENDER_EMAIL = os.getenv("BREVO_SENDER_EMAIL", "")
BREVO_SENDER_NAME = os.getenv("BREVO_SENDER_NAME", "EventFlex")


def send_otp_email(recipient_email: str, otp: str):
    if not BREVO_API_KEY or not BREVO_SENDER_EMAIL:
        raise HTTPException(
            status_code=503,
            detail="Email service is not configured."
        )

    payload = {
        "sender": {
            "name": BREVO_SENDER_NAME,
            "email": BREVO_SENDER_EMAIL
        },
        "to": [{"email": recipient_email}],
        "subject": "Your EventFlex verification code",
        "textContent": (
            f"Your EventFlex verification code is {otp}. "
            "It expires in 10 minutes. Do not share this code."
        ),
        "htmlContent": (
            "<h2>Welcome to EventFlex!</h2>"
            f"<p>Your verification code is <strong>{otp}</strong>.</p>"
            "<p>This code expires in 10 minutes. "
            "Do not share it with anyone.</p>"
        )
    }

    try:
        response = requests.post(
            "https://api.brevo.com/v3/smtp/email",
            headers={
                "accept": "application/json",
                "api-key": BREVO_API_KEY,
                "content-type": "application/json"
            },
            json=payload,
            timeout=15
        )
    except requests.RequestException:
        raise HTTPException(
            status_code=502,
            detail="Unable to contact the email service. Please try again."
        )

    if response.status_code not in (200, 201, 202):
        print(
            f"Brevo email API failed: "
            f"status={response.status_code}, "
            f"response={response.text[:1000]}"
        )
        raise HTTPException(
            status_code=502,
            detail="Email could not be sent. Check email service configuration."
        )
connect_args = {"check_same_thread": False} if DATABASE_URL.startswith("sqlite") else {}
engine = create_engine(DATABASE_URL, connect_args=connect_args)
SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False)

class Base(DeclarativeBase): pass
class Role(str, Enum):
    organizer = "organizer"
    service_owner = "service_owner"
class Status(str, Enum):
    open = "open"
    quoted = "quoted"
    accepted = "accepted"
    rejected = "rejected"
    confirmed = "confirmed"
    completed = "completed"

class User(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(120))
    email: Mapped[str] = mapped_column(String(255), unique=True, index=True)
    password_hash: Mapped[str] = mapped_column(String(255))
    role: Mapped[str] = mapped_column(String(30))
    created_at: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)

class Business(Base):
    __tablename__ = "businesses"
    id: Mapped[int] = mapped_column(primary_key=True)
    owner_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    name: Mapped[str] = mapped_column(String(160))
    category: Mapped[str] = mapped_column(String(80))
    city: Mapped[str] = mapped_column(String(100))
    description: Mapped[str] = mapped_column(Text, default="")
    price_from: Mapped[float] = mapped_column(Float, default=0)

class Event(Base):
    __tablename__ = "events"
    id: Mapped[int] = mapped_column(primary_key=True)
    organizer_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    name: Mapped[str] = mapped_column(String(160))
    description: Mapped[str] = mapped_column(Text, default="")
    venue: Mapped[str] = mapped_column(String(255))
    start_date: Mapped[str] = mapped_column(String(30))
    end_date: Mapped[str] = mapped_column(String(30))
    budget: Mapped[float] = mapped_column(Float, default=0)
    created_at: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)

class Requirement(Base):
    __tablename__ = "requirements"
    id: Mapped[int] = mapped_column(primary_key=True)
    event_id: Mapped[int] = mapped_column(ForeignKey("events.id"), index=True)
    organizer_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    category: Mapped[str] = mapped_column(String(80))
    quantity: Mapped[int] = mapped_column(Integer, default=1)
    budget: Mapped[float] = mapped_column(Float, default=0)
    instructions: Mapped[str] = mapped_column(Text, default="")
    status: Mapped[str] = mapped_column(String(30), default="open")
    created_at: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)

class Quote(Base):
    __tablename__ = "quotes"
    id: Mapped[int] = mapped_column(primary_key=True)
    requirement_id: Mapped[int] = mapped_column(ForeignKey("requirements.id"), index=True)
    business_id: Mapped[int] = mapped_column(ForeignKey("businesses.id"), index=True)
    owner_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    amount: Mapped[float] = mapped_column(Float)
    message: Mapped[str] = mapped_column(Text, default="")
    status: Mapped[str] = mapped_column(String(30), default="sent")
    created_at: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)

class Booking(Base):
    __tablename__ = "bookings"
    id: Mapped[int] = mapped_column(primary_key=True)
    quote_id: Mapped[int] = mapped_column(ForeignKey("quotes.id"), unique=True)
    requirement_id: Mapped[int] = mapped_column(ForeignKey("requirements.id"), index=True)
    business_id: Mapped[int] = mapped_column(ForeignKey("businesses.id"), index=True)
    organizer_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    status: Mapped[str] = mapped_column(String(30), default="confirmed")
    created_at: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)

class TeamMember(Base):
    __tablename__ = "team_members"
    id: Mapped[int] = mapped_column(primary_key=True)
    business_id: Mapped[int] = mapped_column(ForeignKey("businesses.id"), index=True)
    name: Mapped[str] = mapped_column(String(120))
    skills: Mapped[str] = mapped_column(String(255), default="")
    phone: Mapped[str] = mapped_column(String(30), default="")
    availability: Mapped[str] = mapped_column(String(120), default="")

class StaffAssignment(Base):
    __tablename__ = "staff_assignments"
    id: Mapped[int] = mapped_column(primary_key=True)
    booking_id: Mapped[int] = mapped_column(ForeignKey("bookings.id"), index=True)
    team_member_id: Mapped[int] = mapped_column(ForeignKey("team_members.id"), index=True)
    task: Mapped[str] = mapped_column(String(255))
    duty_date: Mapped[str] = mapped_column(String(30))
    shift_time: Mapped[str] = mapped_column(String(80))
    instructions: Mapped[str] = mapped_column(Text, default="")
    attendance_status: Mapped[str] = mapped_column(String(30), default="not_marked")


class PendingRegistration(Base):
    __tablename__ = "pending_registrations"

    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(120))
    email: Mapped[str] = mapped_column(String(255), unique=True, index=True)
    password_hash: Mapped[str] = mapped_column(String(255))
    role: Mapped[str] = mapped_column(String(30))
    otp_hash: Mapped[str] = mapped_column(String(64))
    expires_at: Mapped[datetime] = mapped_column(DateTime)
    attempts: Mapped[int] = mapped_column(Integer, default=0)
    last_sent_at: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)


class PendingServiceCategory(Base):
    __tablename__ = "pending_service_categories"
    id: Mapped[int] = mapped_column(primary_key=True)
    email: Mapped[str] = mapped_column(String(255), index=True)
    category: Mapped[str] = mapped_column(String(80))


class OwnerServiceCategory(Base):
    __tablename__ = "owner_service_categories"
    id: Mapped[int] = mapped_column(primary_key=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    category: Mapped[str] = mapped_column(String(80))


Base.metadata.create_all(bind=engine)
app = FastAPI(title="EventFlex API", version="0.3.0", description="Development API for EventFlex; SQLite by default.")

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:8080",
        "http://127.0.0.1:8080",
    ],
    allow_origin_regex=r"https://.*",
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


bearer = HTTPBearer(auto_error=False)

def get_db():
    db = SessionLocal()
    try: yield db
    finally: db.close()

def hash_password(password: str) -> str:
    salt = secrets.token_bytes(16)
    digest = hashlib.pbkdf2_hmac("sha256", password.encode(), salt, 260_000)
    return base64.urlsafe_b64encode(salt + digest).decode()

def verify_password(password: str, encoded: str) -> bool:
    try:
        raw = base64.urlsafe_b64decode(encoded.encode()); salt, expected = raw[:16], raw[16:]
        actual = hashlib.pbkdf2_hmac("sha256", password.encode(), salt, 260_000)
        return hmac.compare_digest(actual, expected)
    except Exception: return False

def create_token(user: User) -> str:
    payload = {"sub": user.id, "role": user.role, "exp": int((datetime.now(timezone.utc) + timedelta(hours=TOKEN_HOURS)).timestamp())}
    body = base64.urlsafe_b64encode(json.dumps(payload, separators=(",", ":")).encode()).decode().rstrip("=")
    sig = hmac.new(SECRET_KEY.encode(), body.encode(), hashlib.sha256).digest()
    return body + "." + base64.urlsafe_b64encode(sig).decode().rstrip("=")

def current_user(credentials: Optional[HTTPAuthorizationCredentials] = Depends(bearer), db: Session = Depends(get_db)) -> User:
    if not credentials: raise HTTPException(401, "Bearer token required")
    try:
        body, sig = credentials.credentials.split(".", 1)
        expected = base64.urlsafe_b64encode(hmac.new(SECRET_KEY.encode(), body.encode(), hashlib.sha256).digest()).decode().rstrip("=")
        if not hmac.compare_digest(sig, expected): raise ValueError("signature")
        payload = json.loads(base64.urlsafe_b64decode(body + "=" * (-len(body) % 4)))
        if int(payload["exp"]) < int(datetime.now(timezone.utc).timestamp()): raise ValueError("expired")
        user = db.get(User, int(payload["sub"]))
        if not user: raise ValueError("user")
        return user
    except Exception: raise HTTPException(401, "Invalid or expired token")

def require_role(*roles: str):
    def dependency(user: User = Depends(current_user)) -> User:
        if user.role not in roles: raise HTTPException(403, "You are not allowed to perform this action")
        return user
    return dependency

class RegisterIn(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)
    role: Role
    categories: list[str] = Field(default_factory=list)


class VerifyOTPIn(BaseModel):
    email: EmailStr
    otp: str = Field(pattern=r"^\d{6}$")


class LoginIn(BaseModel): email: EmailStr; password: str
class BusinessIn(BaseModel):
    name: str = Field(min_length=2, max_length=160); category: str; city: str; description: str = ""; price_from: float = Field(default=0, ge=0)
class EventIn(BaseModel):
    name: str; description: str = ""; venue: str; start_date: str; end_date: str; budget: float = Field(default=0, ge=0)
class RequirementIn(BaseModel): category: str; quantity: int = Field(default=1, ge=1); budget: float = Field(default=0, ge=0); instructions: str = ""
class QuoteIn(BaseModel): business_id: int; amount: float = Field(gt=0); message: str = ""
class TeamMemberIn(BaseModel): name: str; skills: str = ""; phone: str = ""; availability: str = ""
class AssignmentIn(BaseModel): team_member_id: int; task: str; duty_date: str; shift_time: str; instructions: str = ""
class AttendanceIn(BaseModel): attendance_status: str = Field(pattern="^(present|absent|checked_in|checked_out)$")

CATEGORY_ALIAS_GROUPS = [
    {"photography & videography", "photography", "videography"},
]

def _category_key(category: str) -> str:
    return " ".join((category or "").strip().casefold().split())

def _expand_category_aliases(categories) -> set[str]:
    expanded = set()
    for category in categories:
        key = _category_key(category)
        if not key:
            continue
        expanded.add(key)
        for group in CATEGORY_ALIAS_GROUPS:
            if key in group:
                expanded.update(group)
    return expanded

@app.get("/")
def root(): return {"app": "EventFlex API", "docs": "/docs", "health": "/health"}
@app.get("/health")
def health(): return {"status": "ok", "database": "connected"}
@app.post("/auth/register", status_code=201)

def register(data: RegisterIn, db: Session = Depends(get_db)):
    email = data.email.lower().strip()

    allowed_categories = {
        "catering": "Catering",
        "decoration": "Decoration",
        "photography & videography": "Photography & Videography",
        "photography": "Photography & Videography",
        "videography": "Photography & Videography",
        "lighting & sound": "Lighting & Sound",
        "venue setup": "Venue Setup",
        "event coordination": "Event Coordination",
        "entertainment": "Entertainment",
        "security": "Security",
        "other services": "Other Services",
    }
    selected_categories = []

    if data.role == Role.service_owner:
        for category in data.categories:
            key = category.strip().casefold()
            if key not in allowed_categories:
                raise HTTPException(
                    status_code=422,
                    detail=f"Unsupported service category: {category}"
                )
            canonical = allowed_categories[key]
            if canonical not in selected_categories:
                selected_categories.append(canonical)

        if not selected_categories:
            raise HTTPException(
                status_code=422,
                detail="Select at least one service category."
            )

    if db.query(User).filter(User.email == email).first():
        raise HTTPException(
            status_code=409,
            detail="Email already registered"
        )

    otp = f"{secrets.randbelow(1_000_000):06d}"
    otp_hash = hmac.new(
        SECRET_KEY.encode(),
        otp.encode(),
        hashlib.sha256
    ).hexdigest()

    pending = (
        db.query(PendingRegistration)
        .filter(PendingRegistration.email == email)
        .first()
    )

    if pending is None:
        pending = PendingRegistration(
            name=data.name.strip(),
            email=email,
            password_hash=hash_password(data.password),
            role=data.role.value,
            otp_hash=otp_hash,
            expires_at=datetime.utcnow() + timedelta(minutes=10),
            attempts=0,
            last_sent_at=datetime.utcnow()
        )
    else:
        pending.name = data.name.strip()
        pending.password_hash = hash_password(data.password)
        pending.role = data.role.value
        pending.otp_hash = otp_hash
        pending.expires_at = datetime.utcnow() + timedelta(minutes=10)
        pending.attempts = 0
        pending.last_sent_at = datetime.utcnow()

    # Email send hone se pehle database mein changes save nahi karte.
    send_otp_email(email, otp)

    try:
        db.query(PendingServiceCategory).filter(
            PendingServiceCategory.email == email
        ).delete(synchronize_session=False)

        for category in selected_categories:
            db.add(PendingServiceCategory(
                email=email,
                category=category
            ))

        db.add(pending)
        db.commit()
    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Registration could not be saved. Please try again."
        )

    return {
        "message": "Verification code sent to your email.",
        "email": email,
        "expires_in_minutes": 10
    }

@app.post("/auth/login")
def login(data: LoginIn, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == data.email.lower().strip()).first()
    if not user or not verify_password(data.password, user.password_hash): raise HTTPException(401, "Invalid email or password")
    return {"access_token": create_token(user), "token_type": "bearer", "user": {"id": user.id, "name": user.name, "email": user.email, "role": user.role}}


@app.post("/auth/verify-otp")
def verify_otp(data: VerifyOTPIn, db: Session = Depends(get_db)):
    email = data.email.lower().strip()

    pending = (
        db.query(PendingRegistration)
        .filter(PendingRegistration.email == email)
        .first()
    )

    if pending is None:
        raise HTTPException(
            status_code=404,
            detail="No pending registration found. Please register again."
        )

    if datetime.utcnow() > pending.expires_at:
        db.delete(pending)
        db.commit()
        raise HTTPException(
            status_code=400,
            detail="OTP expired. Please register again."
        )

    if pending.attempts >= 5:
        raise HTTPException(
            status_code=429,
            detail="Too many incorrect attempts. Please register again."
        )

    submitted_hash = hmac.new(
        SECRET_KEY.encode(),
        data.otp.encode(),
        hashlib.sha256
    ).hexdigest()

    if not hmac.compare_digest(submitted_hash, pending.otp_hash):
        pending.attempts += 1
        db.commit()
        raise HTTPException(
            status_code=400,
            detail="Invalid OTP."
        )

    if db.query(User).filter(User.email == email).first():
        db.delete(pending)
        db.commit()
        raise HTTPException(
            status_code=409,
            detail="Email already registered. Please log in."
        )

    user = User(
        name=pending.name,
        email=pending.email,
        password_hash=pending.password_hash,
        role=pending.role
    )

    try:
        db.add(user)
        db.flush()
        token = create_token(user)
        user_data = {
            "id": user.id,
            "name": user.name,
            "email": user.email,
            "role": user.role
        }
        pending_categories = (
            db.query(PendingServiceCategory)
            .filter(PendingServiceCategory.email == email)
            .all()
        )

        if user.role == "service_owner":
            for item in pending_categories:
                db.add(OwnerServiceCategory(
                    user_id=user.id,
                    category=item.category
                ))

        for item in pending_categories:
            db.delete(item)

        db.delete(pending)
        db.commit()
    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Account creation failed. Please try again."
        )

    return {
        "message": "Email verified and account created successfully.",
        "access_token": token,
        "token_type": "bearer",
        "user": user_data
    }


@app.get("/auth/me")
def me(user: User = Depends(current_user)):
    return {"id": user.id, "name": user.name, "email": user.email, "role": user.role}

@app.post("/businesses", status_code=201)
def create_business(data: BusinessIn, user: User = Depends(require_role("service_owner")), db: Session = Depends(get_db)):
    item = Business(owner_id=user.id, **data.model_dump()); db.add(item); db.commit(); db.refresh(item); return item
@app.get("/businesses")
def list_businesses(category: Optional[str] = None, city: Optional[str] = None, db: Session = Depends(get_db)):
    q = db.query(Business)
    if category: q = q.filter(Business.category.ilike(f"%{category}%"))
    if city: q = q.filter(Business.city.ilike(f"%{city}%"))
    return q.order_by(Business.id.desc()).all()

@app.post("/events", status_code=201)
def create_event(data: EventIn, user: User = Depends(require_role("organizer")), db: Session = Depends(get_db)):
    item = Event(organizer_id=user.id, **data.model_dump()); db.add(item); db.commit(); db.refresh(item); return item
@app.get("/events")
def list_events(user: User = Depends(current_user), db: Session = Depends(get_db)):
    q = db.query(Event)
    if user.role == "organizer": q = q.filter(Event.organizer_id == user.id)
    return q.order_by(Event.id.desc()).all()
@app.post("/events/{event_id}/requirements", status_code=201)
def create_requirement(event_id: int, data: RequirementIn, user: User = Depends(require_role("organizer")), db: Session = Depends(get_db)):
    event = db.get(Event, event_id)
    if not event or event.organizer_id != user.id: raise HTTPException(404, "Event not found")
    item = Requirement(event_id=event.id, organizer_id=user.id, **data.model_dump()); db.add(item); db.commit(); db.refresh(item); return item
@app.get("/requirements")
def list_requirements(user: User = Depends(current_user), db: Session = Depends(get_db)):
    q = db.query(Requirement)

    if user.role == "organizer":
        q = q.filter(Requirement.organizer_id == user.id)
    else:
        categories = [
            item.category
            for item in db.query(OwnerServiceCategory)
            .filter(OwnerServiceCategory.user_id == user.id)
            .all()
        ]

        if not categories:
            return []

        normalized_categories = sorted(_expand_category_aliases(categories))

        q = q.filter(
            Requirement.status.in_(["open", "quoted"]),
            func.lower(Requirement.category).in_(normalized_categories)
        )

    return q.order_by(Requirement.id.desc()).all()
@app.post("/requirements/{requirement_id}/quotes", status_code=201)
def send_quote(requirement_id: int, data: QuoteIn, user: User = Depends(require_role("service_owner")), db: Session = Depends(get_db)):
    req = db.get(Requirement, requirement_id)
    business = db.get(Business, data.business_id)

    if not req:
        raise HTTPException(404, "Requirement not found")

    if not business or business.owner_id != user.id:
        raise HTTPException(403, "Business does not belong to your account")

    if req.organizer_id == user.id:
        raise HTTPException(400, "Cannot quote your own requirement")

    owner_categories = [
        item.category.casefold()
        for item in db.query(OwnerServiceCategory)
        .filter(OwnerServiceCategory.user_id == user.id)
        .all()
    ]

    if not owner_categories or _category_key(req.category) not in _expand_category_aliases(owner_categories):
        raise HTTPException(
            status_code=403,
            detail="You cannot quote a requirement outside your selected service categories."
        )

    if req.status not in ["open", "quoted"]:
        raise HTTPException(
            status_code=409,
            detail="This requirement is no longer accepting quotations."
        )

    quote = Quote(
        requirement_id=req.id,
        business_id=business.id,
        owner_id=user.id,
        amount=data.amount,
        message=data.message
    )
    req.status = "quoted"
    db.add(quote)
    db.commit()
    db.refresh(quote)
    return quote
@app.get("/quotes")
def list_quotes(user: User = Depends(current_user), db: Session = Depends(get_db)):
    if user.role == "service_owner": return db.query(Quote).filter(Quote.owner_id == user.id).order_by(Quote.id.desc()).all()
    req_ids = [r.id for r in db.query(Requirement.id).filter(Requirement.organizer_id == user.id).all()]
    return db.query(Quote).filter(Quote.requirement_id.in_(req_ids)).order_by(Quote.id.desc()).all() if req_ids else []
@app.post("/quotes/{quote_id}/accept", status_code=201)
def accept_quote(quote_id: int, user: User = Depends(require_role("organizer")), db: Session = Depends(get_db)):
    quote = db.get(Quote, quote_id)
    if not quote: raise HTTPException(404, "Quote not found")
    req = db.get(Requirement, quote.requirement_id)
    if req.organizer_id != user.id: raise HTTPException(403, "Not your requirement")
    if quote.status != "sent": raise HTTPException(409, "Quote is no longer available")
    quote.status = "accepted"; req.status = "accepted"
    booking = Booking(quote_id=quote.id, requirement_id=req.id, business_id=quote.business_id, organizer_id=user.id)
    db.add(booking); db.commit(); db.refresh(booking); return booking
@app.get("/bookings")
def list_bookings(user: User = Depends(current_user), db: Session = Depends(get_db)):
    q = db.query(Booking)
    if user.role == "organizer": q = q.filter(Booking.organizer_id == user.id)
    else:
        biz_ids = [b.id for b in db.query(Business.id).filter(Business.owner_id == user.id).all()]
        q = q.filter(Booking.business_id.in_(biz_ids)) if biz_ids else q.filter(Booking.id == -1)
    return q.order_by(Booking.id.desc()).all()

@app.post("/businesses/{business_id}/team", status_code=201)
def add_team_member(business_id: int, data: TeamMemberIn, user: User = Depends(require_role("service_owner")), db: Session = Depends(get_db)):
    business = db.get(Business, business_id)
    if not business or business.owner_id != user.id: raise HTTPException(404, "Business not found")
    item = TeamMember(business_id=business_id, **data.model_dump()); db.add(item); db.commit(); db.refresh(item); return item
@app.get("/businesses/{business_id}/team")
def list_team(business_id: int, user: User = Depends(require_role("service_owner")), db: Session = Depends(get_db)):
    business = db.get(Business, business_id)
    if not business or business.owner_id != user.id: raise HTTPException(404, "Business not found")
    return db.query(TeamMember).filter(TeamMember.business_id == business_id).all()
@app.post("/bookings/{booking_id}/assignments", status_code=201)
def assign_team(booking_id: int, data: AssignmentIn, user: User = Depends(require_role("service_owner")), db: Session = Depends(get_db)):
    booking = db.get(Booking, booking_id); member = db.get(TeamMember, data.team_member_id)
    if not booking: raise HTTPException(404, "Booking not found")
    business = db.get(Business, booking.business_id)
    if not business or business.owner_id != user.id: raise HTTPException(403, "Booking is not for your business")
    if not member or member.business_id != business.id: raise HTTPException(400, "Team member must belong to the booking's business")
    item = StaffAssignment(booking_id=booking_id, **data.model_dump()); db.add(item); db.commit(); db.refresh(item); return item
@app.get("/bookings/{booking_id}/assignments")
def list_assignments(booking_id: int, user: User = Depends(current_user), db: Session = Depends(get_db)):
    booking = db.get(Booking, booking_id)
    if not booking: raise HTTPException(404, "Booking not found")
    if user.role == "organizer" and booking.organizer_id != user.id: raise HTTPException(403, "Forbidden")
    if user.role == "service_owner":
        business = db.get(Business, booking.business_id)
        if not business or business.owner_id != user.id: raise HTTPException(403, "Forbidden")
    return db.query(StaffAssignment).filter(StaffAssignment.booking_id == booking_id).all()
@app.patch("/assignments/{assignment_id}/attendance")
def update_attendance(assignment_id: int, data: AttendanceIn, user: User = Depends(require_role("service_owner")), db: Session = Depends(get_db)):
    assignment = db.get(StaffAssignment, assignment_id)
    if not assignment: raise HTTPException(404, "Assignment not found")
    booking = db.get(Booking, assignment.booking_id); business = db.get(Business, booking.business_id) if booking else None
    if not business or business.owner_id != user.id: raise HTTPException(403, "Forbidden")
    assignment.attendance_status = data.attendance_status; db.commit(); db.refresh(assignment); return assignment
