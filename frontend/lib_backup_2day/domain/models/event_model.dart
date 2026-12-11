import 'package:flutter/material.dart';

/// Supported event categories created by an organizer.
enum EventCategory {
  wedding('Wedding', Icons.favorite_rounded),
  birthday('Birthday', Icons.cake_rounded),
  corporate('Corporate', Icons.business_center_rounded),
  anniversary('Anniversary', Icons.workspace_premium_rounded),
  party('Party', Icons.celebration_rounded),
  exhibition('Exhibition', Icons.museum_rounded),
  other('Other', Icons.event_rounded);

  const EventCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Lifecycle status of an organizer's event.
enum EventStatus {
  upcoming('Upcoming'),
  completed('Completed'),
  cancelled('Cancelled');

  const EventStatus(this.label);
  final String label;
}

/// Service categories shared across Event Requirements, Discovery, Quotations, and Bookings.
enum ServiceCategory {
  catering('Catering', Icons.restaurant_rounded),
  decoration('Decoration', Icons.auto_awesome_rounded),
  photography('Photography', Icons.camera_alt_rounded),
  videography('Videography', Icons.videocam_rounded),
  lightingAndSound('Lighting & Sound', Icons.graphic_eq_rounded),
  venueSetup('Venue Setup', Icons.deck_rounded),
  eventCoordination('Event Coordination', Icons.assignment_turned_in_rounded),
  entertainment('Entertainment', Icons.music_note_rounded),
  security('Security', Icons.shield_outlined),
  other('Other Services', Icons.miscellaneous_services_rounded);

  const ServiceCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Status of an individual service requirement posted for an event.
enum RequirementStatus {
  draft('Draft'),
  posted('Posted'),
  quotationsReceived('Quotations Received'),
  providerSelected('Provider Selected'),
  bookingConfirmed('Booking Confirmed'),
  cancelled('Cancelled');

  const RequirementStatus(this.label);
  final String label;

  bool get isLocked =>
      this == RequirementStatus.bookingConfirmed ||
      this == RequirementStatus.cancelled;
}

/// Structured venue details for an event.
class Venue {
  const Venue({
    required this.name,
    required this.address,
    required this.city,
    required this.state,
    this.pinCode = '',
  });

  final String name;
  final String address;
  final String city;
  final String state;
  final String pinCode;

  String get shortLocation => '$name, $city';

  String get fullAddress {
    final pin = pinCode.trim().isEmpty ? '' : ' - $pinCode';
    return '$address, $city, $state$pin';
  }

  Venue copyWith({
    String? name,
    String? address,
    String? city,
    String? state,
    String? pinCode,
  }) {
    return Venue(
      name: name ?? this.name,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
    );
  }
}

/// A specific service need posted under an event.
class ServiceRequirement {
  const ServiceRequirement({
    required this.id,
    required this.eventId,
    required this.category,
    required this.title,
    required this.requirementsSummary,
    this.quantityOrTeamSize = '',
    this.serviceBudget,
    this.specialInstructions = '',
    this.status = RequirementStatus.posted,
  });

  final String id;
  final String eventId;
  final ServiceCategory category;
  final String title;
  final String requirementsSummary;
  final String quantityOrTeamSize;
  final double? serviceBudget;
  final String specialInstructions;
  final RequirementStatus status;

  ServiceRequirement copyWith({
    String? id,
    String? eventId,
    ServiceCategory? category,
    String? title,
    String? requirementsSummary,
    String? quantityOrTeamSize,
    double? serviceBudget,
    String? specialInstructions,
    RequirementStatus? status,
  }) {
    return ServiceRequirement(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      category: category ?? this.category,
      title: title ?? this.title,
      requirementsSummary: requirementsSummary ?? this.requirementsSummary,
      quantityOrTeamSize: quantityOrTeamSize ?? this.quantityOrTeamSize,
      serviceBudget: serviceBudget ?? this.serviceBudget,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      status: status ?? this.status,
    );
  }
}

/// Core Event domain model owned by an Event Organizer.
class EventModel {
  const EventModel({
    required this.id,
    required this.organizerId,
    required this.name,
    required this.category,
    required this.description,
    required this.startDateTime,
    required this.endDateTime,
    required this.isMultiDay,
    required this.venue,
    required this.guestCount,
    required this.minBudgetInr,
    required this.maxBudgetInr,
    required this.additionalNotes,
    required this.status,
    required this.requirements,
    required this.createdAt,
  });

  final String id;
  final String organizerId;
  final String name;
  final EventCategory category;
  final String description;
  final DateTime startDateTime;
  final DateTime endDateTime;
  final bool isMultiDay;
  final Venue venue;
  final int guestCount;
  final double minBudgetInr;
  final double maxBudgetInr;
  final String additionalNotes;
  final EventStatus status;
  final List<ServiceRequirement> requirements;
  final DateTime createdAt;

  int get confirmedRequirementsCount => requirements
      .where((r) => r.status == RequirementStatus.bookingConfirmed)
      .length;

  double get requirementProgress => requirements.isEmpty
      ? 0
      : confirmedRequirementsCount / requirements.length;

  EventModel copyWith({
    String? name,
    EventCategory? category,
    String? description,
    DateTime? startDateTime,
    DateTime? endDateTime,
    bool? isMultiDay,
    Venue? venue,
    int? guestCount,
    double? minBudgetInr,
    double? maxBudgetInr,
    String? additionalNotes,
    EventStatus? status,
    List<ServiceRequirement>? requirements,
  }) {
    return EventModel(
      id: id,
      organizerId: organizerId,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      startDateTime: startDateTime ?? this.startDateTime,
      endDateTime: endDateTime ?? this.endDateTime,
      isMultiDay: isMultiDay ?? this.isMultiDay,
      venue: venue ?? this.venue,
      guestCount: guestCount ?? this.guestCount,
      minBudgetInr: minBudgetInr ?? this.minBudgetInr,
      maxBudgetInr: maxBudgetInr ?? this.maxBudgetInr,
      additionalNotes: additionalNotes ?? this.additionalNotes,
      status: status ?? this.status,
      requirements: requirements ?? this.requirements,
      createdAt: createdAt,
    );
  }
}
