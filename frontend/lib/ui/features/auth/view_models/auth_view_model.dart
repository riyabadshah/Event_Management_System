import 'package:flutter/foundation.dart';
import 'package:frontend/data/repositories/auth_repository.dart';
import 'package:frontend/data/services/auth_service.dart';
import 'package:frontend/domain/models/organizer_user.dart';

/// ViewModel managing Organizer authentication state, profile updates, and errors.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({required this._authRepository});

  final AuthRepository _authRepository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _rememberMe = true;
  bool get rememberMe => _rememberMe;

  String? _rememberedIdentifier;
  String? get rememberedIdentifier => _rememberedIdentifier;

  bool get isDemoMode => _authRepository.isDemoMode;

  OrganizerUser? get currentUser => _authRepository.currentUser;

  bool get isAuthenticated => currentUser != null;

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.login(
        identifier: identifier,
        password: password,
        rememberMe: _rememberMe,
      );
      _rememberedIdentifier = _rememberMe ? identifier.trim() : null;
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Unable to sign in right now. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.signup(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      );
      _rememberedIdentifier = _rememberMe ? email.trim() : null;
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Unable to create account right now. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

    Future<bool> requestEmailOtp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.requestEmailOtp(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      );
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Unable to send OTP. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.verifyEmailOtp(
        email: email,
        otp: otp,
      );
      _rememberedIdentifier = _rememberMe ? email.trim() : null;
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'OTP verification failed. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendPasswordReset(String identifier) async {
    try {
      await _authRepository.sendPasswordReset(identifier: identifier);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    required String phone,
    required String city,
    bool? notifyQuotations,
    bool? notifyBookingProgress,
    bool? notifyEventReminders,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.updateProfile(
        fullName: fullName,
        phone: phone,
        city: city,
        notifyQuotations: notifyQuotations,
        notifyBookingProgress: notifyBookingProgress,
        notifyEventReminders: notifyEventReminders,
      );
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authRepository.logout();
    } finally {
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    }
  }
}
