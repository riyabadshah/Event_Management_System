import 'package:frontend/data/services/auth_service.dart';
import 'package:frontend/domain/models/organizer_user.dart';

/// Repository coordinating organizer authentication state and session actions.
class AuthRepository {
  AuthRepository({required this._authService});

  final AuthService _authService;

  bool get isDemoMode => _authService.isDemoMode;

  OrganizerUser? get currentUser => _authService.currentUser;

  Future<OrganizerUser> login({
    required String identifier,
    required String password,
    bool rememberMe = false,
  }) {
    return _authService.login(
      identifier: identifier,
      password: password,
      rememberMe: rememberMe,
    );
  }

  Future<OrganizerUser> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) {
    return _authService.signup(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );
  }

    Future<void> requestEmailOtp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) {
    return _authService.requestEmailOtp(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );
  }

  Future<OrganizerUser> verifyEmailOtp({
    required String email,
    required String otp,
  }) {
    return _authService.verifyEmailOtp(
      email: email,
      otp: otp,
    );
  }

  Future<void> sendPasswordReset({required String identifier}) {
    return _authService.sendPasswordReset(identifier: identifier);
  }

  Future<OrganizerUser> updateProfile({
    required String fullName,
    required String phone,
    required String city,
    bool? notifyQuotations,
    bool? notifyBookingProgress,
    bool? notifyEventReminders,
  }) {
    return _authService.updateProfile(
      fullName: fullName,
      phone: phone,
      city: city,
      notifyQuotations: notifyQuotations,
      notifyBookingProgress: notifyBookingProgress,
      notifyEventReminders: notifyEventReminders,
    );
  }

  Future<void> logout() => _authService.logout();
}
