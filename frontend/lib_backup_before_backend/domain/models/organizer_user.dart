import 'package:frontend/domain/models/user_role.dart';

/// Base platform user identity ready for Firebase Auth or REST API mapping.
class AppUser {
  const AppUser({
    required this.id,
    required this.role,
    required this.email,
    required this.phone,
    required this.createdAt,
  });

  final String id;
  final UserRole role;
  final String email;
  final String phone;
  final DateTime createdAt;
}

/// Organizer profile details linked to an [AppUser].
class OrganizerProfile {
  const OrganizerProfile({
    required this.userId,
    required this.fullName,
    required this.city,
    this.notifyQuotations = true,
    this.notifyBookingProgress = true,
    this.notifyEventReminders = true,
  });

  final String userId;
  final String fullName;
  final String city;
  final bool notifyQuotations;
  final bool notifyBookingProgress;
  final bool notifyEventReminders;

  OrganizerProfile copyWith({
    String? fullName,
    String? city,
    bool? notifyQuotations,
    bool? notifyBookingProgress,
    bool? notifyEventReminders,
  }) {
    return OrganizerProfile(
      userId: userId,
      fullName: fullName ?? this.fullName,
      city: city ?? this.city,
      notifyQuotations: notifyQuotations ?? this.notifyQuotations,
      notifyBookingProgress:
          notifyBookingProgress ?? this.notifyBookingProgress,
      notifyEventReminders: notifyEventReminders ?? this.notifyEventReminders,
    );
  }
}

/// Combined session user view for the Event Organizer / Customer role.
class OrganizerUser {
  const OrganizerUser({
    required this.user,
    required this.profile,
    this.isDemoAccount = true,
  });

  final AppUser user;
  final OrganizerProfile profile;
  final bool isDemoAccount;

  String get id => user.id;
  UserRole get role => user.role;
  String get email => user.email;
  String get phone => user.phone;
  String get fullName => profile.fullName;
  String get city => profile.city;

  String get firstName {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Organizer';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'EF';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  OrganizerUser copyWith({
    AppUser? user,
    OrganizerProfile? profile,
    bool? isDemoAccount,
  }) {
    return OrganizerUser(
      user: user ?? this.user,
      profile: profile ?? this.profile,
      isDemoAccount: isDemoAccount ?? this.isDemoAccount,
    );
  }
}
