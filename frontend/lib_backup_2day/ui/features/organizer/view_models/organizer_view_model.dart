import 'package:flutter/foundation.dart';
import 'package:frontend/data/repositories/organizer_repository.dart';
import 'package:frontend/domain/models/booking_model.dart';
import 'package:frontend/domain/models/event_model.dart';
import 'package:frontend/domain/models/message_model.dart';
import 'package:frontend/domain/models/notification_model.dart';
import 'package:frontend/domain/models/quotation_model.dart';
import 'package:frontend/domain/models/service_business.dart';

/// Sort modes for Discover Service Businesses.
enum BusinessSortOption {
  relevant('Relevant'),
  priceLowToHigh('Price: Low to High'),
  experience('Experience');

  const BusinessSortOption(this.label);
  final String label;
}

/// Budget filter options in INR for Discover Service Businesses.
enum BudgetFilterRange {
  all('Any Budget'),
  under50k('Under ₹50,000'),
  between50kAnd100k('₹50,000 – ₹1,00,000'),
  above100k('Above ₹1,00,000');

  const BudgetFilterRange(this.label);
  final String label;
}

/// ViewModel powering the Event Organizer / Customer workspace.
class OrganizerViewModel extends ChangeNotifier {
  OrganizerViewModel({required this._repository});

  final OrganizerRepository _repository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Bottom Navigation: 0=Home, 1=My Events, 2=Bookings, 3=Messages, 4=Profile
  int _selectedTabIndex = 0;
  int get selectedTabIndex => _selectedTabIndex;

  // Discover search & filter state (preserved across Business Profile navigation)
  ServiceCategory? _discoverCategoryFilter;
  ServiceCategory? get discoverCategoryFilter => _discoverCategoryFilter;

  String _discoverSearchQuery = '';
  String get discoverSearchQuery => _discoverSearchQuery;

  String _discoverLocationQuery = '';
  String get discoverLocationQuery => _discoverLocationQuery;

  BudgetFilterRange _discoverBudgetRange = BudgetFilterRange.all;
  BudgetFilterRange get discoverBudgetRange => _discoverBudgetRange;

  BusinessSortOption _discoverSortOption = BusinessSortOption.relevant;
  BusinessSortOption get discoverSortOption => _discoverSortOption;

  List<EventModel> get events => _repository.events;
  List<ServiceBusiness> get businesses => _repository.businesses;
  List<QuotationRequest> get quotationRequests =>
      _repository.quotationRequests;
  List<QuotationModel> get quotations => _repository.quotations;
  List<BookingModel> get bookings => _repository.bookings;
  List<AppNotification> get notifications => _repository.notifications;
  List<ConversationThread> get conversations => _repository.conversations;

  int get totalEventsCount => events.length;

  int get activeBookingsCount =>
      bookings.where((b) => b.status.isActive).length;

  int get pendingQuotationsCount => quotations
      .where(
        (q) =>
            q.status == QuotationStatus.pending ||
            q.status == QuotationStatus.received,
      )
      .length;

  int get unreadNotificationsCount =>
      notifications.where((n) => !n.isRead).length;

  int get unreadMessagesCount =>
      conversations.fold(0, (sum, c) => sum + c.unreadCount);

  List<EventModel> get upcomingEvents {
    final list = events
        .where((e) => e.status == EventStatus.upcoming)
        .toList()
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
    return list;
  }

  List<BookingModel> get recentlyUpdatedBookings {
    final list = List<BookingModel>.from(bookings)
      ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
    return list;
  }

  List<ServiceBusiness> get recommendedBusinesses {
    final list = List<ServiceBusiness>.from(businesses)
      ..sort((a, b) => (b.demoRating ?? 0).compareTo(a.demoRating ?? 0));
    return list;
  }

  List<ServiceBusiness> get filteredBusinesses {
    final nameQuery = _discoverSearchQuery.trim().toLowerCase();
    final locQuery = _discoverLocationQuery.trim().toLowerCase();

    final filtered = businesses.where((b) {
      if (_discoverCategoryFilter != null &&
          b.primaryCategory != _discoverCategoryFilter &&
          !b.categories.contains(_discoverCategoryFilter)) {
        return false;
      }

      if (locQuery.isNotEmpty &&
          !b.location.toLowerCase().contains(locQuery) &&
          !b.city.toLowerCase().contains(locQuery)) {
        return false;
      }

      final price = b.startingPriceInr;
      final matchesBudget = switch (_discoverBudgetRange) {
        BudgetFilterRange.all => true,
        BudgetFilterRange.under50k => price != null && price < 50000,
        BudgetFilterRange.between50kAnd100k =>
          price != null && price >= 50000 && price <= 100000,
        BudgetFilterRange.above100k => price != null && price > 100000,
      };
      if (!matchesBudget) return false;

      if (nameQuery.isEmpty) return true;
      return b.businessName.toLowerCase().contains(nameQuery) ||
          b.ownerName.toLowerCase().contains(nameQuery) ||
          b.shortDescription.toLowerCase().contains(nameQuery) ||
          b.primaryCategory.label.toLowerCase().contains(nameQuery) ||
          b.servicesOffered.any((s) => s.toLowerCase().contains(nameQuery));
    }).toList();

    switch (_discoverSortOption) {
      case BusinessSortOption.relevant:
        break;
      case BusinessSortOption.priceLowToHigh:
        filtered.sort(
          (a, b) => (a.startingPriceInr ?? 99999999)
              .compareTo(b.startingPriceInr ?? 99999999),
        );
      case BusinessSortOption.experience:
        filtered.sort((a, b) => b.yearsExperience.compareTo(a.yearsExperience));
    }

    return filtered;
  }

  Future<void> initialize({
    required String organizerId,
    bool forceRefresh = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.loadWorkspace(
        organizerId: organizerId,
        forceRefresh: forceRefresh,
      );
    } catch (_) {
      _errorMessage = 'Failed to load organizer workspace data.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSession() {
    _selectedTabIndex = 0;
    _discoverCategoryFilter = null;
    _discoverSearchQuery = '';
    _discoverLocationQuery = '';
    _discoverBudgetRange = BudgetFilterRange.all;
    _discoverSortOption = BusinessSortOption.relevant;
    _repository.clearSessionData();
    notifyListeners();
  }

  void setTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void setDiscoverFilters({
    ServiceCategory? category,
    bool clearCategory = false,
    String? searchQuery,
    String? locationQuery,
    BudgetFilterRange? budgetRange,
    BusinessSortOption? sortOption,
  }) {
    if (clearCategory) {
      _discoverCategoryFilter = null;
    } else if (category != null) {
      _discoverCategoryFilter = category;
    }
    if (searchQuery != null) _discoverSearchQuery = searchQuery;
    if (locationQuery != null) _discoverLocationQuery = locationQuery;
    if (budgetRange != null) _discoverBudgetRange = budgetRange;
    if (sortOption != null) _discoverSortOption = sortOption;
    notifyListeners();
  }

  void resetDiscoverFilters() {
    _discoverCategoryFilter = null;
    _discoverSearchQuery = '';
    _discoverLocationQuery = '';
    _discoverBudgetRange = BudgetFilterRange.all;
    _discoverSortOption = BusinessSortOption.relevant;
    notifyListeners();
  }

  bool eventHasConfirmedBookings(String eventId) =>
      _repository.eventHasConfirmedBookings(eventId);

  bool requirementHasActiveBooking(String requirementId) =>
      _repository.requirementHasActiveBooking(requirementId);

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
    final created = _repository.createEvent(
      organizerId: organizerId,
      name: name,
      category: category,
      description: description,
      startDateTime: startDateTime,
      endDateTime: endDateTime,
      isMultiDay: isMultiDay,
      venue: venue,
      guestCount: guestCount,
      minBudgetInr: minBudgetInr,
      maxBudgetInr: maxBudgetInr,
      additionalNotes: additionalNotes,
      requirements: requirements,
    );
    notifyListeners();
    return created;
  }

  bool updateEvent(EventModel updatedEvent) {
    final ok = _repository.updateEvent(updatedEvent);
    if (ok) notifyListeners();
    return ok;
  }

  bool cancelEvent(String eventId) {
    final ok = _repository.cancelEvent(eventId);
    if (ok) notifyListeners();
    return ok;
  }

  void addRequirement({
    required String eventId,
    required ServiceCategory category,
    required String title,
    required String requirementsSummary,
    required String quantityOrTeamSize,
    double? serviceBudget,
    required String specialInstructions,
  }) {
    _repository.addRequirementToEvent(
      eventId: eventId,
      requirement: ServiceRequirement(
        id: 'req-${DateTime.now().microsecondsSinceEpoch}',
        eventId: eventId,
        category: category,
        title: title.trim(),
        requirementsSummary: requirementsSummary.trim(),
        quantityOrTeamSize: quantityOrTeamSize.trim(),
        serviceBudget: serviceBudget,
        specialInstructions: specialInstructions.trim(),
        status: RequirementStatus.posted,
      ),
    );
    notifyListeners();
  }

  bool updateRequirement({
    required String eventId,
    required ServiceRequirement updatedRequirement,
  }) {
    final ok = _repository.updateRequirement(
      eventId: eventId,
      updatedRequirement: updatedRequirement,
    );
    if (ok) notifyListeners();
    return ok;
  }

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
    final quote = _repository.submitQuotationRequest(
      organizerId: organizerId,
      event: event,
      requirement: requirement,
      business: business,
      requiredDateTime: requiredDateTime,
      eventLocation: eventLocation,
      expectedGuestCount: expectedGuestCount,
      requiredTeamSize: requiredTeamSize,
      minBudgetInr: minBudgetInr,
      maxBudgetInr: maxBudgetInr,
      serviceDescription: serviceDescription,
      specialInstructions: specialInstructions,
      simulateImmediateDemoQuote: simulateImmediateDemoQuote,
    );
    notifyListeners();
    return quote;
  }

  BookingModel? acceptQuotation(String quotationId) {
    final booking = _repository.acceptQuotation(quotationId);
    if (booking != null) notifyListeners();
    return booking;
  }

  BookingModel? replaceBookingWithQuotation({
    required String newQuotationId,
    required String cancellationReason,
  }) {
    final booking = _repository.replaceBookingWithQuotation(
      newQuotationId: newQuotationId,
      cancellationReason: cancellationReason,
    );
    if (booking != null) notifyListeners();
    return booking;
  }

  void rejectQuotation(String quotationId, {String? reason}) {
    _repository.rejectQuotation(quotationId, reason: reason);
    notifyListeners();
  }

  void cancelBooking(String bookingId, {required String reason}) {
    _repository.cancelBooking(bookingId, reason: reason);
    notifyListeners();
  }

  void sendDemoMessage({
    required String conversationId,
    required String organizerId,
    required String body,
  }) {
    _repository.sendDemoMessage(
      conversationId: conversationId,
      organizerId: organizerId,
      body: body,
    );
    notifyListeners();
  }

  ConversationThread startOrOpenConversation({
    required String organizerId,
    required ServiceBusiness business,
    required String eventName,
  }) {
    final thread = _repository.startOrOpenConversation(
      organizerId: organizerId,
      business: business,
      eventName: eventName,
    );
    notifyListeners();
    return thread;
  }

  void markConversationRead(String conversationId) {
    _repository.markConversationRead(conversationId);
    notifyListeners();
  }

  void markNotificationRead(String notificationId) {
    _repository.markNotificationRead(notificationId);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _repository.markAllNotificationsRead();
    notifyListeners();
  }

  List<QuotationModel> quotationsForEvent(String eventId) =>
      quotations.where((q) => q.eventId == eventId).toList();

  List<QuotationModel> quotationsForRequirement(String requirementId) =>
      quotations.where((q) => q.requirementId == requirementId).toList();

  List<BookingModel> bookingsForEvent(String eventId) =>
      bookings.where((b) => b.eventId == eventId).toList();

  int receivedQuotationsCountForEvent(String eventId) => quotations
      .where(
        (q) =>
            q.eventId == eventId &&
            (q.status == QuotationStatus.received ||
                q.status == QuotationStatus.accepted),
      )
      .length;

  EventModel? findEventById(String id) {
    for (final e in events) {
      if (e.id == id) return e;
    }
    return null;
  }

  QuotationModel? findQuotationById(String id) {
    for (final q in quotations) {
      if (q.id == id) return q;
    }
    return null;
  }

  BookingModel? findBookingById(String id) {
    for (final b in bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  ServiceBusiness? findBusinessById(String id) {
    for (final b in businesses) {
      if (b.id == id) return b;
    }
    return null;
  }
}
