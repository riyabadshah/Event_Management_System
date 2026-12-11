import 'package:frontend/data/services/organizer_data_service.dart';
import 'package:frontend/domain/models/booking_model.dart';
import 'package:frontend/domain/models/event_model.dart';
import 'package:frontend/domain/models/message_model.dart';
import 'package:frontend/domain/models/notification_model.dart';
import 'package:frontend/domain/models/quotation_model.dart';
import 'package:frontend/domain/models/service_business.dart';

/// Repository managing Event Organizer events, requirements, business discovery,
/// quotation requests, quotations, bookings, notifications, and demo messages.
class OrganizerRepository {
  OrganizerRepository({required this._dataService});

  final OrganizerDataService _dataService;

  final List<EventModel> _events = [];
  final List<ServiceBusiness> _businesses = [];
  final List<QuotationRequest> _quotationRequests = [];
  final List<QuotationModel> _quotations = [];
  final List<BookingModel> _bookings = [];
  final List<AppNotification> _notifications = [];
  final List<ConversationThread> _conversations = [];
  String? _loadedOrganizerId;

  List<EventModel> get events => List.unmodifiable(_events);
  List<ServiceBusiness> get businesses => List.unmodifiable(_businesses);
  List<QuotationRequest> get quotationRequests =>
      List.unmodifiable(_quotationRequests);
  List<QuotationModel> get quotations => List.unmodifiable(_quotations);
  List<BookingModel> get bookings => List.unmodifiable(_bookings);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  List<ConversationThread> get conversations =>
      List.unmodifiable(_conversations);

  Future<void> loadWorkspace({
    required String organizerId,
    bool forceRefresh = false,
  }) async {
    if (_loadedOrganizerId == organizerId && !forceRefresh) return;
    final data = await _dataService.loadWorkspace(organizerId: organizerId);
    _events
      ..clear()
      ..addAll(data.events);
    _businesses
      ..clear()
      ..addAll(data.businesses);
    _quotationRequests
      ..clear()
      ..addAll(data.quotationRequests);
    _quotations
      ..clear()
      ..addAll(data.quotations);
    _bookings
      ..clear()
      ..addAll(data.bookings);
    _notifications
      ..clear()
      ..addAll(data.notifications);
    _conversations
      ..clear()
      ..addAll(data.conversations);
    _loadedOrganizerId = organizerId;
  }

  void clearSessionData() {
    _loadedOrganizerId = null;
    _events.clear();
    _businesses.clear();
    _quotationRequests.clear();
    _quotations.clear();
    _bookings.clear();
    _notifications.clear();
    _conversations.clear();
  }

  bool eventHasConfirmedBookings(String eventId) {
    return _bookings.any(
      (b) =>
          b.eventId == eventId &&
          b.status != BookingStatus.cancelled,
    );
  }

  bool requirementHasActiveBooking(String requirementId) {
    return _bookings.any(
      (b) =>
          b.requirementId == requirementId &&
          b.status != BookingStatus.cancelled,
    );
  }

  EventModel createEvent({
    required String organizerId,
    required String name,
    required EventCategory category,
    required String description,
    required DateTime startDateTime,
    required DateTime endDateTime,
    required bool isMultiDay,
    required Venue venue,
    required int guestCount,
    required double minBudgetInr,
    required double maxBudgetInr,
    required String additionalNotes,
    required List<ServiceRequirement> requirements,
  }) {
    final eventId = 'evt-${DateTime.now().microsecondsSinceEpoch}';
    final linkedRequirements = requirements
        .map(
          (r) => r.copyWith(
            eventId: eventId,
            status: RequirementStatus.posted,
          ),
        )
        .toList();

    final newEvent = EventModel(
      id: eventId,
      organizerId: organizerId,
      name: name.trim(),
      category: category,
      description: description.trim(),
      startDateTime: startDateTime,
      endDateTime: endDateTime,
      isMultiDay: isMultiDay,
      venue: venue,
      guestCount: guestCount,
      minBudgetInr: minBudgetInr,
      maxBudgetInr: maxBudgetInr,
      additionalNotes: additionalNotes.trim(),
      status: EventStatus.upcoming,
      requirements: linkedRequirements,
      createdAt: DateTime.now(),
    );

    _events.insert(0, newEvent);
    _notifications.insert(
      0,
      AppNotification(
        id: 'not-${DateTime.now().microsecondsSinceEpoch}',
        title: 'Event Created',
        message:
            '"${newEvent.name}" added with ${linkedRequirements.length} service requirement(s).',
        type: NotificationType.eventReminder,
        timestamp: DateTime.now(),
        isRead: false,
        relatedId: newEvent.id,
      ),
    );
    return newEvent;
  }

  bool updateEvent(EventModel updatedEvent) {
    final idx = _events.indexWhere((e) => e.id == updatedEvent.id);
    if (idx == -1) return false;
    _events[idx] = updatedEvent;
    return true;
  }

  /// Cancels an event only when no active confirmed bookings exist.
  bool cancelEvent(String eventId) {
    if (eventHasConfirmedBookings(eventId)) return false;
    final idx = _events.indexWhere((e) => e.id == eventId);
    if (idx == -1) return false;
    final event = _events[idx];
    final updatedReqs = event.requirements
        .map((r) => r.copyWith(status: RequirementStatus.cancelled))
        .toList();
    _events[idx] = event.copyWith(
      status: EventStatus.cancelled,
      requirements: updatedReqs,
    );
    return true;
  }

  void addRequirementToEvent({
    required String eventId,
    required ServiceRequirement requirement,
  }) {
    final idx = _events.indexWhere((e) => e.id == eventId);
    if (idx == -1) return;
    final event = _events[idx];
    _events[idx] = event.copyWith(
      requirements: [
        ...event.requirements,
        requirement.copyWith(eventId: eventId),
      ],
    );
  }

  bool updateRequirement({
    required String eventId,
    required ServiceRequirement updatedRequirement,
  }) {
    final idx = _events.indexWhere((e) => e.id == eventId);
    if (idx == -1) return false;
    final event = _events[idx];
    final reqIdx = event.requirements
        .indexWhere((r) => r.id == updatedRequirement.id);
    if (reqIdx == -1) return false;
    if (event.requirements[reqIdx].status.isLocked) return false;

    final nextReqs = List<ServiceRequirement>.from(event.requirements);
    nextReqs[reqIdx] = updatedRequirement;
    _events[idx] = event.copyWith(requirements: nextReqs);
    return true;
  }

  /// Submits a quotation request and creates a linked demo quotation entry.
  QuotationModel submitQuotationRequest({
    required String organizerId,
    required EventModel event,
    required ServiceRequirement requirement,
    required ServiceBusiness business,
    required DateTime requiredDateTime,
    required String eventLocation,
    required int expectedGuestCount,
    required String requiredTeamSize,
    required double minBudgetInr,
    required double maxBudgetInr,
    required String serviceDescription,
    required String specialInstructions,
    bool simulateImmediateDemoQuote = true,
  }) {
    final now = DateTime.now();
    final requestId = 'qreq-${now.microsecondsSinceEpoch}';
    final request = QuotationRequest(
      id: requestId,
      eventId: event.id,
      eventName: event.name,
      requirementId: requirement.id,
      organizerId: organizerId,
      businessId: business.id,
      businessName: business.businessName,
      category: requirement.category,
      requiredDateTime: requiredDateTime,
      eventLocation: eventLocation,
      expectedGuestCount: expectedGuestCount,
      requiredTeamSize: requiredTeamSize,
      minBudgetInr: minBudgetInr,
      maxBudgetInr: maxBudgetInr,
      serviceDescription: serviceDescription,
      specialInstructions: specialInstructions,
      createdAt: now,
      hasResponded: simulateImmediateDemoQuote,
    );
    _quotationRequests.insert(0, request);

    final estimatedTotal = ((minBudgetInr + maxBudgetInr) / 2).roundToDouble();
    final quote = QuotationModel(
      id: 'quo-${now.microsecondsSinceEpoch}',
      requestId: requestId,
      eventId: event.id,
      eventName: event.name,
      requirementId: requirement.id,
      organizerId: organizerId,
      businessId: business.id,
      businessName: business.businessName,
      ownerName: business.ownerName,
      category: requirement.category,
      quotedPriceInr: simulateImmediateDemoQuote ? estimatedTotal : null,
      proposedSchedule: simulateImmediateDemoQuote
          ? 'Aligned with event date (${requiredDateTime.day}/${requiredDateTime.month})'
          : 'Awaiting Service Owner schedule',
      proposedTeamSize: requiredTeamSize.isEmpty
          ? 'Owner-assigned crew'
          : requiredTeamSize,
      proposalDate: now,
      validUntil: now.add(const Duration(days: 7)),
      status: simulateImmediateDemoQuote
          ? QuotationStatus.received
          : QuotationStatus.pending,
      serviceDescription: serviceDescription.trim().isEmpty
          ? requirement.requirementsSummary
          : serviceDescription.trim(),
      priceBreakdown: simulateImmediateDemoQuote
          ? [
              QuotationPriceItem(
                label: '${requirement.category.label} Core Delivery',
                quantityInfo: '$expectedGuestCount guests',
                amountInr: estimatedTotal * 0.78,
              ),
              QuotationPriceItem(
                label: 'Setup, Crew & Owner Supervision',
                quantityInfo: requiredTeamSize.isEmpty
                    ? 'Standard crew'
                    : requiredTeamSize,
                amountInr: estimatedTotal * 0.22,
              ),
            ]
          : const [],
      includedServices: [
        ...business.servicesOffered.take(3),
        'Owner-supervised crew coordination',
      ],
      excludedServices: const [
        'Venue entry permits or municipal fees (if applicable)',
      ],
      paymentTerms:
          'Demo Terms: 25% advance offline agreement; balance upon service completion. No real payment is collected in this app.',
      cancellationTerms:
          'Free cancellation up to 7 days prior to event date.',
      additionalConditions: specialInstructions.trim().isEmpty
          ? 'Demo quotation generated locally for workflow testing.'
          : 'Note: ${specialInstructions.trim()}',
      isDemoData: true,
    );

    _quotations.insert(0, quote);
    _updateRequirementStatus(
      eventId: event.id,
      requirementId: requirement.id,
      status: simulateImmediateDemoQuote
          ? RequirementStatus.quotationsReceived
          : RequirementStatus.posted,
    );

    _notifications.insert(
      0,
      AppNotification(
        id: 'not-${now.microsecondsSinceEpoch}',
        title: simulateImmediateDemoQuote
            ? 'Demo Quotation Received'
            : 'Quotation Request Sent',
        message: simulateImmediateDemoQuote
            ? '${business.businessName} responded with a demo proposal for ${event.name}.'
            : 'Quotation request sent to ${business.businessName} for ${event.name}.',
        type: NotificationType.quotationReceived,
        timestamp: now,
        isRead: false,
        relatedId: quote.id,
      ),
    );

    _ensureConversation(
      organizerId: organizerId,
      business: business,
      eventName: event.name,
    );

    return quote;
  }

  /// Accepts a quotation and creates a booking if no conflicting confirmed
  /// booking exists for the requirement.
  BookingModel? acceptQuotation(String quotationId) {
    final qIdx = _quotations.indexWhere((q) => q.id == quotationId);
    if (qIdx == -1) return null;

    final quote = _quotations[qIdx];
    if (quote.status != QuotationStatus.received || quote.isExpired) {
      return null;
    }

    if (requirementHasActiveBooking(quote.requirementId)) {
      return null;
    }

    _quotations[qIdx] = quote.copyWith(status: QuotationStatus.accepted);

    final event = _events.cast<EventModel?>().firstWhere(
          (e) => e?.id == quote.eventId,
          orElse: () => null,
        );

    _updateRequirementStatus(
      eventId: quote.eventId,
      requirementId: quote.requirementId,
      status: RequirementStatus.bookingConfirmed,
    );

    final now = DateTime.now();
    final bookingId = 'bkg-${now.microsecondsSinceEpoch}';
    final refNum = 1050 + _bookings.length;

    final booking = BookingModel(
      id: bookingId,
      bookingReference: 'EF-BKG-$refNum',
      quotationId: quote.id,
      eventId: quote.eventId,
      eventName: quote.eventName,
      requirementId: quote.requirementId,
      organizerId: quote.organizerId,
      businessId: quote.businessId,
      businessName: quote.businessName,
      ownerName: quote.ownerName,
      category: quote.category,
      agreedAmountInr: quote.quotedPriceInr ?? 0,
      scheduleSummary: quote.proposedSchedule,
      eventDateTime:
          event?.startDateTime ?? now.add(const Duration(days: 14)),
      venueName: event?.venue.name ?? 'Confirmed Venue',
      status: BookingStatus.confirmed,
      latestProgressUpdate:
          'Demo Update: Booking confirmed with ${quote.businessName}.',
      lastUpdated: now,
      teamAssignmentSummary:
          'Shared by Owner ${quote.ownerName}: ${quote.proposedTeamSize} (managed by Service Owner).',
      progressUpdates: [
        BookingProgressUpdate(
          id: 'upd-${now.microsecondsSinceEpoch}',
          bookingId: bookingId,
          stage: ProgressStage.bookingConfirmed,
          statusLabel: ProgressStage.bookingConfirmed.label,
          message:
              'Demo Update: Quotation accepted and booking reference EF-BKG-$refNum created.',
          timestamp: now,
          businessName: quote.businessName,
        ),
      ],
      isDemoData: true,
    );

    _bookings.insert(0, booking);
    _notifications.insert(
      0,
      AppNotification(
        id: 'not-${now.microsecondsSinceEpoch}',
        title: 'Booking Confirmed (Demo)',
        message:
            '${booking.businessName} booked for ${booking.eventName} (${booking.bookingReference}).',
        type: NotificationType.bookingConfirmed,
        timestamp: now,
        isRead: false,
        relatedId: booking.id,
      ),
    );
    return booking;
  }

  /// Replaces an existing booking for a requirement when explicitly confirmed
  /// by the organizer, cancelling the previous booking and accepting the new quote.
  BookingModel? replaceBookingWithQuotation({
    required String newQuotationId,
    required String cancellationReason,
  }) {
    final qIdx = _quotations.indexWhere((q) => q.id == newQuotationId);
    if (qIdx == -1) return null;
    final quote = _quotations[qIdx];

    final existingIdx = _bookings.indexWhere(
      (b) =>
          b.requirementId == quote.requirementId &&
          b.status != BookingStatus.cancelled,
    );
    if (existingIdx != -1) {
      final oldBooking = _bookings[existingIdx];
      _bookings[existingIdx] = oldBooking.copyWith(
        status: BookingStatus.cancelled,
        lastUpdated: DateTime.now(),
        latestProgressUpdate:
            'Cancelled to switch provider: $cancellationReason',
        cancellationReason: cancellationReason,
      );
    }

    return acceptQuotation(newQuotationId);
  }

  void rejectQuotation(String quotationId, {String? reason}) {
    final qIdx = _quotations.indexWhere((q) => q.id == quotationId);
    if (qIdx == -1) return;
    final quote = _quotations[qIdx];
    _quotations[qIdx] = quote.copyWith(
      status: QuotationStatus.rejected,
      rejectionReason: reason?.trim().isEmpty ?? true ? null : reason!.trim(),
    );

    _notifications.insert(
      0,
      AppNotification(
        id: 'not-${DateTime.now().microsecondsSinceEpoch}',
        title: 'Quotation Rejected',
        message:
            'You rejected the quotation from ${quote.businessName} for ${quote.eventName}.',
        type: NotificationType.quotationDecision,
        timestamp: DateTime.now(),
        isRead: false,
        relatedId: quote.id,
      ),
    );
  }

  void cancelBooking(String bookingId, {required String reason}) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    final booking = _bookings[idx];
    _bookings[idx] = booking.copyWith(
      status: BookingStatus.cancelled,
      lastUpdated: DateTime.now(),
      latestProgressUpdate: 'Cancelled by organizer: $reason',
      cancellationReason: reason,
    );

    _updateRequirementStatus(
      eventId: booking.eventId,
      requirementId: booking.requirementId,
      status: RequirementStatus.posted,
    );
  }

  void sendDemoMessage({
    required String conversationId,
    required String organizerId,
    required String body,
  }) {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx == -1 || body.trim().isEmpty) return;
    final thread = _conversations[idx];
    final msg = ChatMessage(
      id: 'msg-${DateTime.now().microsecondsSinceEpoch}',
      conversationId: conversationId,
      senderId: organizerId,
      senderName: 'You',
      isFromOrganizer: true,
      body: body.trim(),
      sentAt: DateTime.now(),
    );
    _conversations[idx] = thread.copyWith(
      messages: [...thread.messages, msg],
      unreadCount: 0,
    );
  }

  ConversationThread startOrOpenConversation({
    required String organizerId,
    required ServiceBusiness business,
    required String eventName,
  }) {
    return _ensureConversation(
      organizerId: organizerId,
      business: business,
      eventName: eventName,
    );
  }

  void markConversationRead(String conversationId) {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx == -1) return;
    _conversations[idx] = _conversations[idx].copyWith(unreadCount: 0);
  }

  void markNotificationRead(String notificationId) {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx == -1) return;
    _notifications[idx] = _notifications[idx].copyWith(isRead: true);
  }

  void markAllNotificationsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
  }

  ConversationThread _ensureConversation({
    required String organizerId,
    required ServiceBusiness business,
    required String eventName,
  }) {
    final existingIdx = _conversations.indexWhere(
      (c) => c.businessId == business.id && c.organizerId == organizerId,
    );
    if (existingIdx != -1) return _conversations[existingIdx];

    final created = ConversationThread(
      id: 'msg-thread-${DateTime.now().microsecondsSinceEpoch}',
      organizerId: organizerId,
      businessId: business.id,
      businessName: business.businessName,
      ownerName: business.ownerName,
      eventName: eventName,
      messages: const [],
    );
    _conversations.insert(0, created);
    return created;
  }

  void _updateRequirementStatus({
    required String eventId,
    required String requirementId,
    required RequirementStatus status,
  }) {
    final eIdx = _events.indexWhere((e) => e.id == eventId);
    if (eIdx == -1) return;
    final event = _events[eIdx];
    final reqs = event.requirements
        .map((r) => r.id == requirementId ? r.copyWith(status: status) : r)
        .toList();
    _events[eIdx] = event.copyWith(requirements: reqs);
  }
}
