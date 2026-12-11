import 'package:frontend/domain/models/booking_model.dart';
import 'package:frontend/domain/models/event_model.dart';
import 'package:frontend/domain/models/message_model.dart';
import 'package:frontend/domain/models/notification_model.dart';
import 'package:frontend/domain/models/quotation_model.dart';
import 'package:frontend/domain/models/service_business.dart';

/// Bundle representing the organizer's initial workspace data.
class OrganizerWorkspaceData {
  const OrganizerWorkspaceData({
    required this.events,
    required this.businesses,
    required this.quotationRequests,
    required this.quotations,
    required this.bookings,
    required this.notifications,
    required this.conversations,
  });

  final List<EventModel> events;
  final List<ServiceBusiness> businesses;
  final List<QuotationRequest> quotationRequests;
  final List<QuotationModel> quotations;
  final List<BookingModel> bookings;
  final List<AppNotification> notifications;
  final List<ConversationThread> conversations;
}

/// Abstract service contract for Event Organizer data operations,
/// structured for future Firebase or REST API integration.
abstract class OrganizerDataService {
  Future<OrganizerWorkspaceData> loadWorkspace({required String organizerId});
}

/// Mock data provider with realistic INR sample data clearly marked as demo data.
class MockOrganizerDataService implements OrganizerDataService {
  const MockOrganizerDataService({
    this.simulatedDelay = const Duration(milliseconds: 280),
  });

  final Duration simulatedDelay;

  @override
  Future<OrganizerWorkspaceData> loadWorkspace({
    required String organizerId,
  }) async {
    await Future<void>.delayed(simulatedDelay);

    final now = DateTime.now();

    final events = <EventModel>[
      EventModel(
        id: 'evt-1',
        organizerId: organizerId,
        name: 'Meera & Kabir Wedding Reception',
        category: EventCategory.wedding,
        description:
            'Evening wedding reception featuring live culinary counters, floral mandap stage styling, and full photo/video coverage.',
        startDateTime: now.add(const Duration(days: 12, hours: 5)),
        endDateTime: now.add(const Duration(days: 12, hours: 11)),
        isMultiDay: false,
        venue: const Venue(
          name: 'Orchid Heritage Convention Hall',
          address: '42 Palace Grounds Road, Vasanth Nagar',
          city: 'Bengaluru',
          state: 'Karnataka',
          pinCode: '560052',
        ),
        guestCount: 250,
        minBudgetInr: 450000,
        maxBudgetInr: 650000,
        additionalNotes:
            'Need vegetarian and Jain live counters separated cleanly.',
        status: EventStatus.upcoming,
        createdAt: now.subtract(const Duration(days: 16)),
        requirements: const [
          ServiceRequirement(
            id: 'req-1',
            eventId: 'evt-1',
            category: ServiceCategory.catering,
            title: 'Reception Dinner & Live Counters',
            requirementsSummary:
                '250 guests, North & South Indian spread, chaat counter, 10 servers',
            quantityOrTeamSize: '250 plates • 10 service crew',
            serviceBudget: 240000,
            specialInstructions: 'Separate Jain prep station required.',
            status: RequirementStatus.bookingConfirmed,
          ),
          ServiceRequirement(
            id: 'req-2',
            eventId: 'evt-1',
            category: ServiceCategory.decoration,
            title: 'Floral Stage & Entrance Arch',
            requirementsSummary:
                'Lavender, ivory, and marigold stage backdrop with aisle lighting',
            quantityOrTeamSize: '1 main stage + 24 guest tables',
            serviceBudget: 125000,
            specialInstructions: 'Venue handover starts at 11:00 AM.',
            status: RequirementStatus.quotationsReceived,
          ),
          ServiceRequirement(
            id: 'req-3',
            eventId: 'evt-1',
            category: ServiceCategory.photography,
            title: 'Candid Photography & Reel Coverage',
            requirementsSummary:
                '6-hour reception coverage with next-day preview gallery',
            quantityOrTeamSize: '3-member owner-led crew',
            serviceBudget: 85000,
            specialInstructions: 'Include pre-reception family portraits.',
            status: RequirementStatus.bookingConfirmed,
          ),
        ],
      ),
      EventModel(
        id: 'evt-2',
        organizerId: organizerId,
        name: 'NovaTech Annual Product Expo',
        category: EventCategory.exhibition,
        description:
            'Two-day B2B technology exhibition with keynote stage lighting, sound engineering, and guest hospitality.',
        startDateTime: now.add(const Duration(days: 24, hours: 2)),
        endDateTime: now.add(const Duration(days: 25, hours: 9)),
        isMultiDay: true,
        venue: const Venue(
          name: 'Horizon Trade Centre, Hall 3',
          address: 'Whitefield Main Road, ITPL Zone',
          city: 'Bengaluru',
          state: 'Karnataka',
          pinCode: '560066',
        ),
        guestCount: 400,
        minBudgetInr: 300000,
        maxBudgetInr: 500000,
        additionalNotes:
            'Morning soundcheck required by 8:00 AM on both days.',
        status: EventStatus.upcoming,
        createdAt: now.subtract(const Duration(days: 8)),
        requirements: const [
          ServiceRequirement(
            id: 'req-4',
            eventId: 'evt-2',
            category: ServiceCategory.lightingAndSound,
            title: 'Keynote Stage Audio & Truss Lighting',
            requirementsSummary:
                'Line-array PA, 6 wireless lapel mics, stage wash & LED truss',
            quantityOrTeamSize: '2-day setup • 4 AV technicians',
            serviceBudget: 140000,
            specialInstructions: 'Backup mixer required.',
            status: RequirementStatus.quotationsReceived,
          ),
          ServiceRequirement(
            id: 'req-5',
            eventId: 'evt-2',
            category: ServiceCategory.security,
            title: 'Access Control & Exhibition Floor Security',
            requirementsSummary:
                'Badge check at 2 entry gates and overnight booth watch',
            quantityOrTeamSize: '8 security personnel',
            serviceBudget: 55000,
            specialInstructions: 'Uniformed team coordinated via owner.',
            status: RequirementStatus.posted,
          ),
        ],
      ),
      EventModel(
        id: 'evt-3',
        organizerId: organizerId,
        name: 'Aarav’s 30th Rooftop Birthday',
        category: EventCategory.birthday,
        description:
            'Intimate sunset birthday evening with acoustic entertainment, finger food catering, and warm ambient decor.',
        startDateTime: now.subtract(const Duration(days: 14)),
        endDateTime: now.subtract(const Duration(days: 14, hours: -5)),
        isMultiDay: false,
        venue: const Venue(
          name: 'Skydeck Lounge Indiranagar',
          address: '100 Feet Road, HAL 2nd Stage',
          city: 'Bengaluru',
          state: 'Karnataka',
          pinCode: '560038',
        ),
        guestCount: 75,
        minBudgetInr: 90000,
        maxBudgetInr: 140000,
        additionalNotes: 'Completed smoothly.',
        status: EventStatus.completed,
        createdAt: now.subtract(const Duration(days: 40)),
        requirements: const [
          ServiceRequirement(
            id: 'req-6',
            eventId: 'evt-3',
            category: ServiceCategory.entertainment,
            title: 'Sunset Acoustic Duo & DJ',
            requirementsSummary: '4-hour live acoustic + Bollywood/house DJ set',
            quantityOrTeamSize: '2 artists + 1 sound tech',
            serviceBudget: 45000,
            specialInstructions: 'Volume cap after 10:30 PM.',
            status: RequirementStatus.bookingConfirmed,
          ),
        ],
      ),
    ];

    const businesses = <ServiceBusiness>[
      ServiceBusiness(
        id: 'biz-1',
        businessName: 'Royal Spice & Table Catering',
        ownerName: 'Vikram Patel',
        primaryCategory: ServiceCategory.catering,
        categories: [ServiceCategory.catering, ServiceCategory.eventCoordination],
        location: 'Indiranagar, Bengaluru',
        city: 'Bengaluru',
        yearsExperience: 11,
        shortDescription:
            'Multi-cuisine wedding & corporate catering with owner-managed live stations and banquet servers.',
        aboutBusiness:
            'Demo Profile: Royal Spice & Table handles 50 to 1,500 guest banquets across Bengaluru. Owner Vikram Patel directly schedules and supervises chefs, captains, and waitstaff.',
        servicesOffered: [
          'Live chaat, pasta & tandoor counters',
          'Dedicated Jain & vegan prep kitchens',
          'Uniformed servers & dining setup',
          'Full post-event kitchen cleanup',
        ],
        portfolioHighlights: [
          'Grand Wedding Banquet — 450 guests',
          'Tech Park Leadership Dinner — 200 guests',
          'Garden Reception Tasting Table',
        ],
        startingPriceInr: 75000,
        demoRating: 4.9,
        demoReviewCount: 38,
        demoReviews: [
          BusinessReview(
            id: 'rev-1',
            reviewerName: 'Nadia K. (Demo)',
            eventType: 'Wedding Reception',
            rating: 5.0,
            comment:
                'Every live counter ran on time and the serving crew was courteous throughout.',
            dateLabel: 'Nov 2026',
          ),
        ],
      ),
      ServiceBusiness(
        id: 'biz-2',
        businessName: 'Bloom & Loom Event Styling',
        ownerName: 'Elena D’Souza',
        primaryCategory: ServiceCategory.decoration,
        categories: [ServiceCategory.decoration, ServiceCategory.venueSetup],
        location: 'Koramangala, Bengaluru',
        city: 'Bengaluru',
        yearsExperience: 8,
        shortDescription:
            'Custom floral arches, mandap design, and contemporary table styling managed by an in-house decor team.',
        aboutBusiness:
            'Demo Profile: Bloom & Loom designs custom floral and fabric installations for weddings, birthdays, and brand launches. All decorators and setup helpers are managed internally by Elena D’Souza.',
        servicesOffered: [
          'Stage backdrop & floral arch installation',
          'Guest table centerpieces & candle decor',
          'Welcome signage & photo-booth corners',
        ],
        portfolioHighlights: [
          'Lavender & Ivory Ballroom Mandap',
          'Minimalist Glasshouse Birthday Table',
        ],
        startingPriceInr: 55000,
        demoRating: 4.8,
        demoReviewCount: 27,
        demoReviews: [
          BusinessReview(
            id: 'rev-2',
            reviewerName: 'Priya S. (Demo)',
            eventType: 'Reception Gala',
            rating: 4.9,
            comment: 'Beautiful color matching and punctual morning setup.',
            dateLabel: 'Oct 2026',
          ),
        ],
      ),
      ServiceBusiness(
        id: 'biz-3',
        businessName: 'Prism Frame Studios',
        ownerName: 'Rohan Kulkarni',
        primaryCategory: ServiceCategory.photography,
        categories: [ServiceCategory.photography, ServiceCategory.videography],
        location: 'Jayanagar, Bengaluru',
        city: 'Bengaluru',
        yearsExperience: 9,
        shortDescription:
            'Editorial event photography, candid coverage, and 4K highlight films for weddings and corporate events.',
        aboutBusiness:
            'Demo Profile: Prism Frame Studios assigns lead photographers, second shooters, and cinematographers directly under owner Rohan Kulkarni.',
        servicesOffered: [
          'Candid & traditional photography',
          '4K cinema highlight reels',
          'Next-day curated preview gallery',
        ],
        portfolioHighlights: [
          'Heritage Palace Reception Film',
          'Product Keynote Documentary',
        ],
        startingPriceInr: 45000,
        demoRating: 4.9,
        demoReviewCount: 31,
        demoReviews: [
          BusinessReview(
            id: 'rev-3',
            reviewerName: 'Arjun M. (Demo)',
            eventType: 'Anniversary',
            rating: 5.0,
            comment: 'Great low-light portraits and zero disruption to guests.',
            dateLabel: 'Nov 2026',
          ),
        ],
      ),
      ServiceBusiness(
        id: 'biz-4',
        businessName: 'PulseWave Audio & Stage',
        ownerName: 'Devon Fernandez',
        primaryCategory: ServiceCategory.lightingAndSound,
        categories: [
          ServiceCategory.lightingAndSound,
          ServiceCategory.entertainment,
          ServiceCategory.venueSetup,
        ],
        location: 'Whitefield, Bengaluru',
        city: 'Bengaluru',
        yearsExperience: 7,
        shortDescription:
            'Concert-grade PA systems, conference wireless mics, stage truss lighting, and live DJ setups.',
        aboutBusiness:
            'Demo Profile: PulseWave Audio & Stage supports exhibitions, corporate summits, and receptions with owner-supervised AV engineers and DJs.',
        servicesOffered: [
          'Keynote PA & digital mixing console',
          'Wireless handheld & lapel microphones',
          'Intelligent stage wash & ambient uplights',
        ],
        portfolioHighlights: [
          '400-Seat Tech Keynote Rig',
          'Rooftop Sunset DJ Console',
        ],
        startingPriceInr: 35000,
        demoRating: 4.7,
        demoReviewCount: 22,
        demoReviews: [],
      ),
      ServiceBusiness(
        id: 'biz-5',
        businessName: 'Sentinel Event Guard & Concierge',
        ownerName: 'Karthik Rao',
        primaryCategory: ServiceCategory.security,
        categories: [
          ServiceCategory.security,
          ServiceCategory.eventCoordination,
        ],
        location: 'MG Road, Bengaluru',
        city: 'Bengaluru',
        yearsExperience: 10,
        shortDescription:
            'Trained entry-gate security, VIP escorts, and floor coordination crews supervised by the owner.',
        aboutBusiness:
            'Demo Profile: Sentinel Event Guard provides uniformed entry marshals, badge verification staff, and crowd coordination for exhibitions and private galas.',
        servicesOffered: [
          'Entry gate badge & invite verification',
          'Overnight exhibition booth watch',
          'Parking & VIP arrival coordination',
        ],
        portfolioHighlights: [
          '3-Day Trade Expo Access Control',
          'Private Gala VIP Security',
        ],
        startingPriceInr: 25000,
        demoRating: 4.8,
        demoReviewCount: 19,
        demoReviews: [],
      ),
    ];

    final quotationRequests = <QuotationRequest>[
      QuotationRequest(
        id: 'qreq-1',
        eventId: 'evt-1',
        eventName: 'Meera & Kabir Wedding Reception',
        requirementId: 'req-2',
        organizerId: organizerId,
        businessId: 'biz-2',
        businessName: 'Bloom & Loom Event Styling',
        category: ServiceCategory.decoration,
        requiredDateTime: now.add(const Duration(days: 12, hours: 5)),
        eventLocation: 'Orchid Heritage Convention Hall, Bengaluru',
        expectedGuestCount: 250,
        requiredTeamSize: '5–6 decor specialists',
        minBudgetInr: 100000,
        maxBudgetInr: 130000,
        serviceDescription:
            'Floral reception stage backdrop, welcome arch, and 24 guest table floral runners.',
        specialInstructions: 'Match ivory and lavender reception palette.',
        createdAt: now.subtract(const Duration(days: 2)),
        hasResponded: true,
      ),
      QuotationRequest(
        id: 'qreq-2',
        eventId: 'evt-2',
        eventName: 'NovaTech Annual Product Expo',
        requirementId: 'req-4',
        organizerId: organizerId,
        businessId: 'biz-4',
        businessName: 'PulseWave Audio & Stage',
        category: ServiceCategory.lightingAndSound,
        requiredDateTime: now.add(const Duration(days: 24, hours: 2)),
        eventLocation: 'Horizon Trade Centre, Hall 3, Bengaluru',
        expectedGuestCount: 400,
        requiredTeamSize: '4 AV technicians',
        minBudgetInr: 120000,
        maxBudgetInr: 150000,
        serviceDescription:
            'Two-day keynote sound system, 6 wireless mics, and truss stage lighting.',
        specialInstructions: '8:00 AM soundcheck required.',
        createdAt: now.subtract(const Duration(days: 1)),
        hasResponded: true,
      ),
      QuotationRequest(
        id: 'qreq-3',
        eventId: 'evt-2',
        eventName: 'NovaTech Annual Product Expo',
        requirementId: 'req-5',
        organizerId: organizerId,
        businessId: 'biz-5',
        businessName: 'Sentinel Event Guard & Concierge',
        category: ServiceCategory.security,
        requiredDateTime: now.add(const Duration(days: 24, hours: 2)),
        eventLocation: 'Horizon Trade Centre, Hall 3, Bengaluru',
        expectedGuestCount: 400,
        requiredTeamSize: '8 security personnel',
        minBudgetInr: 45000,
        maxBudgetInr: 60000,
        serviceDescription:
            'Two-day exhibition entry gate check-in and overnight booth security.',
        specialInstructions: 'Uniformed personnel coordinated by owner.',
        createdAt: now.subtract(const Duration(hours: 10)),
        hasResponded: false,
      ),
    ];

    final quotations = <QuotationModel>[
      QuotationModel(
        id: 'quo-1',
        requestId: 'qreq-1',
        eventId: 'evt-1',
        eventName: 'Meera & Kabir Wedding Reception',
        requirementId: 'req-2',
        organizerId: organizerId,
        businessId: 'biz-2',
        businessName: 'Bloom & Loom Event Styling',
        ownerName: 'Elena D’Souza',
        category: ServiceCategory.decoration,
        quotedPriceInr: 118000,
        proposedSchedule: 'Setup 11:00 AM – 4:30 PM • Strike 11:45 PM',
        proposedTeamSize: '6 decor specialists (owner-supervised)',
        proposalDate: now.subtract(const Duration(hours: 6)),
        validUntil: now.add(const Duration(days: 5)),
        status: QuotationStatus.received,
        serviceDescription:
            'Complete lavender & ivory floral stage arch, draped backdrop, welcome easel, and 24 candlelit table runners.',
        priceBreakdown: const [
          QuotationPriceItem(
            label: '18ft Custom Floral Stage Backdrop & Draping',
            quantityInfo: '1 main stage',
            amountInr: 62000,
          ),
          QuotationPriceItem(
            label: 'Guest Table Floral Runners & Glass Candles',
            quantityInfo: '24 tables',
            amountInr: 36000,
          ),
          QuotationPriceItem(
            label: 'Welcome Arch, Transport & Installation Crew',
            quantityInfo: '6-member team',
            amountInr: 20000,
          ),
        ],
        includedServices: const [
          'Fresh seasonal hydrangeas, roses & orchids',
          '6-member setup & midnight strike crew',
          'Pre-event venue dimension walkthrough',
        ],
        excludedServices: const [
          'Stage platform carpentry (provided by venue)',
          'Generator backup power',
        ],
        paymentTerms:
            'Demo Terms: 30% booking advance upon offline agreement, 70% on setup completion. No payment collected inside app.',
        cancellationTerms:
            'Free cancellation up to 7 days before event; 25% floral procurement fee within 7 days.',
        additionalConditions:
            'Venue must provide loading bay access by 10:45 AM.',
      ),
      QuotationModel(
        id: 'quo-2',
        requestId: 'qreq-2',
        eventId: 'evt-2',
        eventName: 'NovaTech Annual Product Expo',
        requirementId: 'req-4',
        organizerId: organizerId,
        businessId: 'biz-4',
        businessName: 'PulseWave Audio & Stage',
        ownerName: 'Devon Fernandez',
        category: ServiceCategory.lightingAndSound,
        quotedPriceInr: 132000,
        proposedSchedule: '2 Days • 7:30 AM – 7:00 PM daily',
        proposedTeamSize: '4 AV technicians',
        proposalDate: now.subtract(const Duration(days: 1)),
        validUntil: now.add(const Duration(days: 8)),
        status: QuotationStatus.received,
        serviceDescription:
            'Dual line-array PA system, 6 Shure wireless mics, backup digital console, and full-stage LED wash truss for both expo days.',
        priceBreakdown: const [
          QuotationPriceItem(
            label: 'Keynote Audio Rig & Backup Mixer (2 Days)',
            quantityInfo: 'Hall 3 coverage',
            amountInr: 68000,
          ),
          QuotationPriceItem(
            label: 'Stage Truss & Programmable Wash Lights',
            quantityInfo: '24 fixtures',
            amountInr: 42000,
          ),
          QuotationPriceItem(
            label: '4 On-Site AV Technicians & Calibration',
            quantityInfo: '2 full days',
            amountInr: 22000,
          ),
        ],
        includedServices: const [
          '8:00 AM daily soundcheck',
          'Spare wireless handheld & lapel units',
          'Dedicated cable management & safety taping',
        ],
        excludedServices: const [
          'LED video wall panels',
          '3-phase venue power drops',
        ],
        paymentTerms:
            'Demo Terms: 25% advance confirmation, balance upon event completion.',
        cancellationTerms:
            'Full refund if cancelled 10+ days prior; 30% fee within 10 days.',
        additionalConditions:
            'Demo quotation data for UI verification.',
      ),
      QuotationModel(
        id: 'quo-3',
        requestId: 'qreq-3',
        eventId: 'evt-2',
        eventName: 'NovaTech Annual Product Expo',
        requirementId: 'req-5',
        organizerId: organizerId,
        businessId: 'biz-5',
        businessName: 'Sentinel Event Guard & Concierge',
        ownerName: 'Karthik Rao',
        category: ServiceCategory.security,
        quotedPriceInr: null,
        proposedSchedule: 'Pending Service Owner proposal',
        proposedTeamSize: 'Requested: 8 security personnel',
        proposalDate: now.subtract(const Duration(hours: 10)),
        validUntil: now.add(const Duration(days: 10)),
        status: QuotationStatus.pending,
        serviceDescription:
            'Awaiting itemized proposal from Sentinel Event Guard & Concierge.',
        priceBreakdown: const [],
        includedServices: const ['Requested 2-day gate & overnight watch'],
        excludedServices: const [],
        paymentTerms: 'Provided once Service Owner responds.',
        cancellationTerms: 'Provided once Service Owner responds.',
        additionalConditions: 'Demo pending request.',
      ),
      QuotationModel(
        id: 'quo-4',
        requestId: 'qreq-old',
        eventId: 'evt-1',
        eventName: 'Meera & Kabir Wedding Reception',
        requirementId: 'req-2',
        organizerId: organizerId,
        businessId: 'biz-4',
        businessName: 'PulseWave Audio & Stage',
        ownerName: 'Devon Fernandez',
        category: ServiceCategory.decoration,
        quotedPriceInr: 148000,
        proposedSchedule: 'Setup 12:00 PM – 5:00 PM',
        proposedTeamSize: '5 crew members',
        proposalDate: now.subtract(const Duration(days: 12)),
        validUntil: now.subtract(const Duration(days: 2)),
        status: QuotationStatus.expired,
        serviceDescription:
            'Ambient lighting & truss drape package (validity window elapsed).',
        priceBreakdown: const [
          QuotationPriceItem(
            label: 'Lighting & Drape Package',
            quantityInfo: '1 hall',
            amountInr: 148000,
          ),
        ],
        includedServices: const ['Uplighting and perimeter draping'],
        excludedServices: const ['Fresh florals'],
        paymentTerms: 'Demo Terms',
        cancellationTerms: 'Standard 7-day notice',
        additionalConditions: 'Expired demo quotation.',
      ),
    ];

    final bookings = <BookingModel>[
      BookingModel(
        id: 'bkg-1',
        bookingReference: 'EF-BKG-1042',
        quotationId: 'quo-seed-1',
        eventId: 'evt-1',
        eventName: 'Meera & Kabir Wedding Reception',
        requirementId: 'req-1',
        organizerId: organizerId,
        businessId: 'biz-1',
        businessName: 'Royal Spice & Table Catering',
        ownerName: 'Vikram Patel',
        category: ServiceCategory.catering,
        agreedAmountInr: 235000,
        scheduleSummary: 'Setup 2:00 PM • Dinner Service 7:30 PM – 11:00 PM',
        eventDateTime: now.add(const Duration(days: 12, hours: 5)),
        venueName: 'Orchid Heritage Convention Hall',
        status: BookingStatus.inProgress,
        latestProgressUpdate:
            'Demo Update: Service Owner assigned 10 servers, 2 chefs & 1 captain.',
        lastUpdated: now.subtract(const Duration(hours: 3)),
        teamAssignmentSummary:
            'Shared by Owner Vikram Patel: 10 banquet servers, 2 live-counter chefs, 1 floor captain (managed by Service Owner).',
        progressUpdates: [
          BookingProgressUpdate(
            id: 'upd-1',
            bookingId: 'bkg-1',
            stage: ProgressStage.bookingConfirmed,
            statusLabel: ProgressStage.bookingConfirmed.label,
            message:
                'Demo Update: Quotation accepted and reception dinner slot confirmed.',
            timestamp: now.subtract(const Duration(days: 9)),
            businessName: 'Royal Spice & Table Catering',
          ),
          BookingProgressUpdate(
            id: 'upd-2',
            bookingId: 'bkg-1',
            stage: ProgressStage.preparationStarted,
            statusLabel: ProgressStage.preparationStarted.label,
            message:
                'Demo Update: Finalized 250-guest menu sheet and separate Jain prep protocol.',
            timestamp: now.subtract(const Duration(days: 4)),
            businessName: 'Royal Spice & Table Catering',
          ),
          BookingProgressUpdate(
            id: 'upd-3',
            bookingId: 'bkg-1',
            stage: ProgressStage.teamAssigned,
            statusLabel: ProgressStage.teamAssigned.label,
            message:
                'Demo Update: Owner assigned 10 servers, 2 chefs & 1 captain for Orchid Hall.',
            timestamp: now.subtract(const Duration(hours: 3)),
            businessName: 'Royal Spice & Table Catering',
          ),
        ],
      ),
      BookingModel(
        id: 'bkg-2',
        bookingReference: 'EF-BKG-1045',
        quotationId: 'quo-seed-2',
        eventId: 'evt-1',
        eventName: 'Meera & Kabir Wedding Reception',
        requirementId: 'req-3',
        organizerId: organizerId,
        businessId: 'biz-3',
        businessName: 'Prism Frame Studios',
        ownerName: 'Rohan Kulkarni',
        category: ServiceCategory.photography,
        agreedAmountInr: 82000,
        scheduleSummary: 'Coverage 5:30 PM – 11:30 PM',
        eventDateTime: now.add(const Duration(days: 12, hours: 5)),
        venueName: 'Orchid Heritage Convention Hall',
        status: BookingStatus.confirmed,
        latestProgressUpdate:
            'Demo Update: Shot list & family portrait schedule confirmed.',
        lastUpdated: now.subtract(const Duration(days: 1)),
        teamAssignmentSummary:
            'Shared by Owner Rohan Kulkarni: 2 candid photographers + 1 cinematographer.',
        progressUpdates: [
          BookingProgressUpdate(
            id: 'upd-4',
            bookingId: 'bkg-2',
            stage: ProgressStage.bookingConfirmed,
            statusLabel: ProgressStage.bookingConfirmed.label,
            message:
                'Demo Update: Booking confirmed for 6-hour reception coverage.',
            timestamp: now.subtract(const Duration(days: 6)),
            businessName: 'Prism Frame Studios',
          ),
          BookingProgressUpdate(
            id: 'upd-5',
            bookingId: 'bkg-2',
            stage: ProgressStage.preparationStarted,
            statusLabel: ProgressStage.preparationStarted.label,
            message:
                'Demo Update: Family portrait timeline & lighting notes reviewed.',
            timestamp: now.subtract(const Duration(days: 1)),
            businessName: 'Prism Frame Studios',
          ),
        ],
      ),
      BookingModel(
        id: 'bkg-3',
        bookingReference: 'EF-BKG-0991',
        quotationId: 'quo-seed-3',
        eventId: 'evt-3',
        eventName: 'Aarav’s 30th Rooftop Birthday',
        requirementId: 'req-6',
        organizerId: organizerId,
        businessId: 'biz-4',
        businessName: 'PulseWave Audio & Stage',
        ownerName: 'Devon Fernandez',
        category: ServiceCategory.entertainment,
        agreedAmountInr: 42000,
        scheduleSummary: '6:30 PM – 10:30 PM',
        eventDateTime: now.subtract(const Duration(days: 14)),
        venueName: 'Skydeck Lounge Indiranagar',
        status: BookingStatus.completed,
        latestProgressUpdate:
            'Demo Update: Service completed and equipment cleared.',
        lastUpdated: now.subtract(const Duration(days: 14)),
        teamAssignmentSummary:
            'Shared by Owner Devon Fernandez: 1 DJ + 1 acoustic guitarist + 1 sound tech.',
        progressUpdates: [
          BookingProgressUpdate(
            id: 'upd-6',
            bookingId: 'bkg-3',
            stage: ProgressStage.bookingConfirmed,
            statusLabel: ProgressStage.bookingConfirmed.label,
            message: 'Demo Update: Rooftop booking confirmed.',
            timestamp: now.subtract(const Duration(days: 22)),
            businessName: 'PulseWave Audio & Stage',
          ),
          BookingProgressUpdate(
            id: 'upd-7',
            bookingId: 'bkg-3',
            stage: ProgressStage.serviceCompleted,
            statusLabel: ProgressStage.serviceCompleted.label,
            message: 'Demo Update: Event performance completed smoothly.',
            timestamp: now.subtract(const Duration(days: 14)),
            businessName: 'PulseWave Audio & Stage',
          ),
        ],
      ),
    ];

    final notifications = <AppNotification>[
      AppNotification(
        id: 'not-1',
        title: 'Quotation Received (Demo)',
        message:
            'Bloom & Loom Event Styling quoted ₹1,18,000 for Meera & Kabir Wedding Reception.',
        type: NotificationType.quotationReceived,
        timestamp: now.subtract(const Duration(hours: 6)),
        isRead: false,
        relatedId: 'quo-1',
      ),
      AppNotification(
        id: 'not-2',
        title: 'Service Progress Updated (Demo)',
        message:
            'Royal Spice & Table Catering shared a Team Assigned update for EF-BKG-1042.',
        type: NotificationType.bookingProgress,
        timestamp: now.subtract(const Duration(hours: 3)),
        isRead: false,
        relatedId: 'bkg-1',
      ),
      AppNotification(
        id: 'not-3',
        title: 'Expo AV Quotation Ready (Demo)',
        message:
            'PulseWave Audio & Stage sent a ₹1,32,000 proposal for NovaTech Annual Product Expo.',
        type: NotificationType.quotationReceived,
        timestamp: now.subtract(const Duration(days: 1)),
        isRead: true,
        relatedId: 'quo-2',
      ),
    ];

    final conversations = <ConversationThread>[
      ConversationThread(
        id: 'msg-thread-1',
        organizerId: organizerId,
        businessId: 'biz-1',
        businessName: 'Royal Spice & Table Catering',
        ownerName: 'Vikram Patel',
        eventName: 'Meera & Kabir Wedding Reception',
        unreadCount: 1,
        messages: [
          ChatMessage(
            id: 'm-1',
            conversationId: 'msg-thread-1',
            senderId: 'biz-1',
            senderName: 'Vikram Patel',
            isFromOrganizer: false,
            body:
                'Hello! We have finalized the Jain counter layout and assigned 10 servers for your reception.',
            sentAt: now.subtract(const Duration(hours: 3)),
          ),
        ],
      ),
      ConversationThread(
        id: 'msg-thread-2',
        organizerId: organizerId,
        businessId: 'biz-2',
        businessName: 'Bloom & Loom Event Styling',
        ownerName: 'Elena D’Souza',
        eventName: 'Meera & Kabir Wedding Reception',
        unreadCount: 0,
        messages: [
          ChatMessage(
            id: 'm-2',
            conversationId: 'msg-thread-2',
            senderId: organizerId,
            senderName: 'You',
            isFromOrganizer: true,
            body:
                'Hi Elena, can we confirm ivory hydrangeas with soft lavender accents for the stage arch?',
            sentAt: now.subtract(const Duration(days: 1, hours: 2)),
          ),
          ChatMessage(
            id: 'm-3',
            conversationId: 'msg-thread-2',
            senderId: 'biz-2',
            senderName: 'Elena D’Souza',
            isFromOrganizer: false,
            body:
                'Yes! Included in the ₹1,18,000 quotation we just shared.',
            sentAt: now.subtract(const Duration(hours: 6)),
          ),
        ],
      ),
    ];

    return OrganizerWorkspaceData(
      events: events,
      businesses: businesses,
      quotationRequests: quotationRequests,
      quotations: quotations,
      bookings: bookings,
      notifications: notifications,
      conversations: conversations,
    );
  }
}
