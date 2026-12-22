import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:frontend/data/services/auth_service.dart';
import 'package:frontend/domain/models/organizer_user.dart';
import 'package:frontend/domain/models/user_role.dart';
import 'package:http/http.dart' as http;

class ApiAuthService implements AuthService {
  ApiAuthService({
    http.Client? client,
    this.baseUrl = 'https://event-management-system-xyrw.onrender.com',
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  OrganizerUser? _currentUser;
  String? _accessToken;
  String? get accessToken => _accessToken;

  @override
  bool get isDemoMode => false;

  @override
  OrganizerUser? get currentUser => _currentUser;

  String _message(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body['detail'] != null) {
        return body['detail'].toString();
      }
    } catch (_) {}
    return 'Request failed (${response.statusCode}). Please try again.';
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthException(_message(response));
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const AuthException('Unexpected response from server.');
    }
    return decoded;
  }

  OrganizerUser _mapUser(Map<String, dynamic> data) {
    final rawUser = data['user'];
    if (rawUser is! Map) {
      throw const AuthException('Server response has no user information.');
    }

    final user = Map<String, dynamic>.from(rawUser);
    final roleValue = user['role']?.toString();

    final role = UserRole.values.firstWhere(
      (r) => r.apiValue == roleValue,
      orElse: () => throw AuthException(
        'Unsupported account role: ${roleValue ?? "unknown"}',
      ),
    );

    final id = user['id'].toString();
    final name = (user['name'] ?? '').toString();
    final email = (user['email'] ?? '').toString();

    return OrganizerUser(
      user: AppUser(
        id: id,
        role: role,
        email: email,
        phone: '',
        createdAt: DateTime.now(),
      ),
      profile: OrganizerProfile(
        userId: id,
        fullName: name.isEmpty ? 'EventFlex User' : name,
        city: '',
      ),
      isDemoAccount: false,
    );
  }

  @override
  Future<OrganizerUser> login({
    required String identifier,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': identifier.trim(),
          'password': password,
        }),
      );

      final data = _decode(response);
      _accessToken = data['access_token']?.toString();
      _currentUser = _mapUser(data);
      return _currentUser!;
    } on AuthException {
      rethrow;
    } catch (e) {
      debugPrint('EventFlex login error: $e');
      throw const AuthException(
        'Cannot connect to EventFlex server. Check that the backend is running.',
      );
    }
  }

  @override
  Future<OrganizerUser> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': fullName.trim(),
          'email': email.trim(),
          'password': password,
          'role': 'organizer',
        }),
      );

      final data = _decode(response);
      _accessToken = data['access_token']?.toString();
      _currentUser = _mapUser(data);
      return _currentUser!;
    } on AuthException {
      rethrow;
    } catch (e) {
      debugPrint('EventFlex signup error: $e');
      throw const AuthException(
        'Cannot connect to EventFlex server. Check that the backend is running.',
      );
    }
  }


  @override
  Future<void> requestEmailOtp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': fullName.trim(),
          'email': email.trim().toLowerCase(),
          'password': password,
          'role': 'organizer',
        }),
      );

      _decode(response);
    } on AuthException {
      rethrow;
    } catch (e) {
      debugPrint('EventFlex OTP request error: $e');
      throw const AuthException(
        'Cannot connect to EventFlex server. Check that the backend is running.',
      );
    }
  }

  @override
  Future<OrganizerUser> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/auth/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim().toLowerCase(),
          'otp': otp.trim(),
        }),
      );

      final data = _decode(response);
      _accessToken = data['access_token']?.toString();
      _currentUser = _mapUser(data);
      return _currentUser!;
    } on AuthException {
      rethrow;
    } catch (e) {
      debugPrint('EventFlex OTP verification error: $e');
      throw const AuthException(
        'Cannot connect to EventFlex server. Check that the backend is running.',
      );
    }
  }


  @override
  Future<void> sendPasswordReset({required String identifier}) async {
    throw const AuthException(
      'Password reset is not configured on the server yet.',
    );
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
    throw const AuthException(
      'Profile updates are not connected to the backend yet.',
    );
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
    _accessToken = null;
  }

  void dispose() {
    _client.close();
  }
}