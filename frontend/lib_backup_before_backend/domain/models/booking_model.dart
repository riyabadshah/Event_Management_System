import 'package:frontend/domain/models/event_model.dart';

/// Overall status of a confirmed or pending service booking.
enum BookingStatus {
  pending('Pending'),
  confirmed('Confirmed'),
  inProgress('In Progress'),
  completed('Completed'),
  cancelled('Cancelled');

  const BookingStatus(this.label);
  final String label;

  bool get isActive =>
      this == BookingStatus.pending ||
      this == BookingStatus.confirmed ||
      this == BookingStatus.inProgress;
}

/// Progress timeline stages published by the Service Owner.
enum ProgressStage {
  bookingConfirmed('Booking confirmed'),
  preparationStarted('Preparation started'),
  teamAssigned('Team assigned'),
  serviceSetupStarted('Service setup started'),
  serviceInProgress('Service in progress'),
  serviceCompleted('Service completed');

  const ProgressStage(this.label);
  final String label;
}

/// Individual progress update published by a Service Owner for a booking.
class BookingProgressUpdate {
  const BookingProgressUpdate({
    required this.id,
    required this.bookingId,
    required this.stage,
    required this.statusLabel,
    required this.message,
    required this.timestamp,
    required this.businessName,
    this.isDemoUpdate = true,
  });

  final String id;
  final String bookingId;
  final ProgressStage stage;
  final String statusLabel;
  final String message;
  final DateTime timestamp;
  final String businessName;
  final bool isDemoUpdate;
}

/// Confirmed booking created from an accepted quotation.
class BookingModel {
  const BookingModel({
    required this.id,
    required this.bookingReference,
    required this.quotationId,
    required this.eventId,
    required this.eventName,
    required this.requirementId,
    required this.organizerId,
    required this.businessId,
    required this.businessName,
    required this.ownerName,
    required this.category,
    required this.agreedAmountInr,
    required this.scheduleSummary,
    required this.eventDateTime,
    required this.venueName,
    required this.status,
    required this.latestProgressUpdate,
    required this.lastUpdated,
    required this.teamAssignmentSummary,
    required this.progressUpdates,
    this.cancellationReason,
    this.isDemoData = true,
  });

  final String id;
  final String bookingReference;
  final String quotationId;
  final String eventId;
  final String eventName;
  final String requirementId;
  final String organizerId;
  final String businessId;
  final String businessName;
  final String ownerName;
  final ServiceCategory category;
  final double agreedAmountInr;
  final String scheduleSummary;
  final DateTime eventDateTime;
  final String venueName;
  final BookingStatus status;
  final String latestProgressUpdate;
  final DateTime lastUpdated;
  final String teamAssignmentSummary;
  final List<BookingProgressUpdate> progressUpdates;
  final String? cancellationReason;
  final bool isDemoData;

  double get stageCompletionRatio {
    if (status == BookingStatus.cancelled) return 0;
    if (progressUpdates.isEmpty) return 0;
    final latestStageIndex = progressUpdates
        .map((u) => u.stage.index)
        .reduce((a, b) => a > b ? a : b);
    return (latestStageIndex + 1) / ProgressStage.values.length;
  }

  BookingModel copyWith({
    BookingStatus? status,
    String? latestProgressUpdate,
    DateTime? lastUpdated,
    List<BookingProgressUpdate>? progressUpdates,
    String? cancellationReason,
  }) {
    return BookingModel(
      id: id,
      bookingReference: bookingReference,
      quotationId: quotationId,
      eventId: eventId,
      eventName: eventName,
      requirementId: requirementId,
      organizerId: organizerId,
      businessId: businessId,
      businessName: businessName,
      ownerName: ownerName,
      category: category,
      agreedAmountInr: agreedAmountInr,
      scheduleSummary: scheduleSummary,
      eventDateTime: eventDateTime,
      venueName: venueName,
      status: status ?? this.status,
      latestProgressUpdate: latestProgressUpdate ?? this.latestProgressUpdate,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      teamAssignmentSummary: teamAssignmentSummary,
      progressUpdates: progressUpdates ?? this.progressUpdates,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      isDemoData: isDemoData,
    );
  }
}
