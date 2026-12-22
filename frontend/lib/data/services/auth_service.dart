import 'package:frontend/domain/models/organizer_user.dart';
import 'package:frontend/domain/models/user_role.dart';

/// Exception thrown by [AuthService] implementations with a user-friendly message.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Abstract authentication contract ready for Firebase Auth or REST API integration.
abstract class AuthService {
  bool get isDemoMode;

   OrganizerUser? get currentUser;

  Future<OrganizerUser> login({
    required String identifier,
    required String password,
    bool rememberMe = false,
  });

  Future<OrganizerUser> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });

  Future<void> requestEmailOtp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });

  Future<OrganizerUser> verifyEmailOtp({
    required String email,
    required String otp,
  });

  Future<void> sendPasswordReset({required String identifier});

  Future<OrganizerUser> updateProfile({
    required String fullName,
    required String phone,
    required String city,
    bool? notifyQuotations,
    bool? notifyBookingProgress,
    bool? notifyEventReminders,
  });

  Future<void> logout();
}

class _DemoCredentialRecord {
  const _DemoCredentialRecord({
    required this.user,
    required this.password,
  });

  final OrganizerUser user;
  final String password;
}

/// Local demo authentication implementation when no backend is connected.
///
/// Accounts exist strictly in memory for the current app session and are not
/// persisted across restarts.
class DemoAuthService implements AuthService {
  DemoAuthService({this.simulatedDelay = const Duration(milliseconds: 450)}) {
    final demoUser = OrganizerUser(
      user: AppUser(
        id: 'org-demo-1',
        role: UserRole.organizer,
        email: demoEmail,
        phone: demoPhone,
        createdAt: DateTime(2026, 10, 12),
      ),
      profile: const OrganizerProfile(
        userId: 'org-demo-1',
        fullName: 'Ananya Sharma',
        city: 'Bengaluru, Karnataka',
      ),
      isDemoAccount: true,
    );
    _records.add(_DemoCredentialRecord(user: demoUser, password: demoPassword));
  }

  static const String demoEmail = 'ananya@eventflex.demo';
  static const String demoPhone = '+91 98450 11223';
  static const String demoPassword = 'Demo@1234';

  final Duration simulatedDelay;
  final List<_DemoCredentialRecord> _records = [];
  OrganizerUser? _currentUser;

  @override
  bool get isDemoMode => true;

  @override
  OrganizerUser? get currentUser => _currentUser;

  String _normalizePhone(String input) =>
      input.replaceAll(RegExp(r'[\s\-\(\)]'), '');

  @override
  Future<OrganizerUser> login({
    required String identifier,
    required String password,
    bool rememberMe = false,
  }) async {
    await Future<void>.delayed(simulatedDelay);

    final normalizedId = identifier.trim().toLowerCase();
    final normalizedPhone = _normalizePhone(identifier.trim());

    for (final record in _records) {
      final matchesEmail = record.user.email.toLowerCase() == normalizedId;
      final matchesPhone =
          _normalizePhone(record.user.phone) == normalizedPhone &&
          normalizedPhone.isNotEmpty;

      if (matchesEmail || matchesPhone) {
        if (record.password != password) {
          throw const AuthException(
            'Incorrect password for this demo account. Tap "Use Demo Account" or verify your password.',
          );
        }
        _currentUser = record.user;
        return record.user;
      }
    }

    throw const AuthException(
      'No demo account found matching that email or phone. Tap "Create an account" or use the demo credentials.',
    );
  }

  @override
  Future<OrganizerUser> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(simulatedDelay);

    final normalizedEmail = email.trim().toLowerCase();
    final normalizedPhone = _normalizePhone(phone.trim());

    final exists = _records.any(
      (r) =>
          r.user.email.toLowerCase() == normalizedEmail ||
          _normalizePhone(r.user.phone) == normalizedPhone,
    );
    if (exists) {
      throw const AuthException(
        'A demo account with this email or phone already exists in this session.',
      );
    }

    final userId = 'org-demo-${_records.length + 1}';
    final newUser = OrganizerUser(
      user: AppUser(
        id: userId,
        role: UserRole.organizer,
        email: email.trim(),
        phone: phone.trim(),
        createdAt: DateTime.now(),
      ),
      profile: OrganizerProfile(
        userId: userId,
        fullName: fullName.trim(),
        city: 'Bengaluru, Karnataka',
      ),
      isDemoAccount: true,
    );
    _records.add(_DemoCredentialRecord(user: newUser, password: password));
    _currentUser = newUser;
    return newUser;
  }

  
  @override
  Future<void> requestEmailOtp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    throw const AuthException(
      'Email OTP verification requires the EventFlex backend.',
    );
  }

  @override
  Future<OrganizerUser> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    throw const AuthException(
      'Email OTP verification requires the EventFlex backend.',
    );
  }

  
  @override
  Future<void> sendPasswordReset({required String identifier}) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (identifier.trim().isEmpty) {
      throw const AuthException('Enter your email address or phone number.');
    }
  }

  @override
  Future<OrganizerUser> updateProfile({
    required String fullName,
    required String phone,
    required String city,
    bool? notifyQuotations,
    bool? notifyBookingProgress,
    bool? notifyEventReminders,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final current = _currentUser;
    if (current == null) {
      throw const AuthException('Your demo session has expired. Sign in again.');
    }

    final updated = current.copyWith(
      user: AppUser(
        id: current.user.id,
        role: current.user.role,
        email: current.user.email,
        phone: phone.trim(),
        createdAt: current.user.createdAt,
      ),
      profile: current.profile.copyWith(
        fullName: fullName.trim(),
        city: city.trim(),
        notifyQuotations: notifyQuotations,
        notifyBookingProgress: notifyBookingProgress,
        notifyEventReminders: notifyEventReminders,
      ),
    );

    final idx = _records.indexWhere((r) => r.user.id == current.id);
    if (idx != -1) {
      _records[idx] = _DemoCredentialRecord(
        user: updated,
        password: _records[idx].password,
      );
    }
    _currentUser = updated;
    return updated;
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    _currentUser = null;
  }
}
