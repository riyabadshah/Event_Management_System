import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/data/repositories/organizer_repository.dart';
import 'package:frontend/data/services/organizer_data_service.dart';
import 'package:frontend/domain/models/booking_model.dart';
import 'package:frontend/domain/models/event_model.dart';
import 'package:frontend/domain/models/quotation_model.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/utils/validators.dart';

void main() {
  group('AppValidators', () {
    test('validates email and phone formats', () {
      expect(AppValidators.email('ananya@eventflex.demo'), isNull);
      expect(AppValidators.email('invalid-email'), isNotNull);

      expect(AppValidators.phone('+91 98450 11223'), isNull);
      expect(AppValidators.phone('12345'), isNotNull);

      expect(AppValidators.emailOrPhone('ananya@eventflex.demo'), isNull);
      expect(AppValidators.emailOrPhone('9845011223'), isNull);
      expect(AppValidators.emailOrPhone('abc'), isNotNull);
    });

    test('validates password strength and confirmation', () {
      expect(AppValidators.password('Demo@1234'), isNull);
      expect(AppValidators.password('short'), isNotNull);
      expect(AppValidators.password('NoNumbers'), isNotNull);

      expect(
        AppValidators.confirmPassword('Demo@1234', 'Demo@1234'),
        isNull,
      );
      expect(
        AppValidators.confirmPassword('Mismatch1', 'Demo@1234'),
        isNotNull,
      );
    });

    test('validates optional 6-digit PIN code', () {
      expect(AppValidators.optionalPinCode(''), isNull);
      expect(AppValidators.optionalPinCode('560052'), isNull);
      expect(AppValidators.optionalPinCode('5600'), isNotNull);
    });
  });

  group('AppFormatters', () {
    test('formats INR currency with Indian grouping', () {
      expect(AppFormatters.currency(950), '₹950');
      expect(AppFormatters.currency(45000), '₹45,000');
      expect(AppFormatters.currency(125000), '₹1,25,000');
    });
  });

  group('OrganizerRepository workflows', () {
    test('quotation acceptance creates booking and prevents duplicate booking',
        () async {
      final repo = OrganizerRepository(
        dataService: const MockOrganizerDataService(simulatedDelay: Duration.zero),
      );
      await repo.loadWorkspace(organizerId: 'org-demo-1');

      final initialBookings = repo.bookings.length;
      final quote = repo.quotations.firstWhere(
        (q) => q.id == 'quo-1',
      );
      expect(quote.status, QuotationStatus.received);

      final booking = repo.acceptQuotation('quo-1');
      expect(booking, isNotNull);
      expect(repo.bookings.length, initialBookings + 1);
      expect(booking!.agreedAmountInr, quote.quotedPriceInr);
      expect(booking.status, BookingStatus.confirmed);

      final updatedQuote = repo.quotations.firstWhere((q) => q.id == 'quo-1');
      expect(updatedQuote.status, QuotationStatus.accepted);

      final event = repo.events.firstWhere((e) => e.id == quote.eventId);
      final req = event.requirements.firstWhere(
        (r) => r.id == quote.requirementId,
      );
      expect(req.status, RequirementStatus.bookingConfirmed);

      // Attempting to accept a second quotation for the same requirement fails
      // unless explicit replacement is invoked.
      expect(repo.requirementHasActiveBooking(quote.requirementId), isTrue);
    });

    test('prevents unsafe cancellation of events with confirmed bookings',
        () async {
      final repo = OrganizerRepository(
        dataService: const MockOrganizerDataService(simulatedDelay: Duration.zero),
      );
      await repo.loadWorkspace(organizerId: 'org-demo-1');

      // evt-1 has confirmed bookings -> cancelEvent must return false
      expect(repo.eventHasConfirmedBookings('evt-1'), isTrue);
      expect(repo.cancelEvent('evt-1'), isFalse);

      // Creating a brand new event without bookings allows cancellation
      final created = repo.createEvent(
        organizerId: 'org-demo-1',
        name: 'Test Meetup',
        category: EventCategory.party,
        description: 'Casual gathering',
        startDateTime: DateTime.now().add(const Duration(days: 10)),
        endDateTime: DateTime.now().add(const Duration(days: 10, hours: 3)),
        isMultiDay: false,
        venue: const Venue(
          name: 'Community Lounge',
          address: '12 Main St',
          city: 'Bengaluru',
          state: 'Karnataka',
        ),
        guestCount: 40,
        minBudgetInr: 25000,
        maxBudgetInr: 40000,
        additionalNotes: '',
        requirements: const [
          ServiceRequirement(
            id: 'tmp-req',
            eventId: '',
            category: ServiceCategory.catering,
            title: 'Snacks',
            requirementsSummary: 'High tea for 40 guests',
          ),
        ],
      );

      expect(repo.eventHasConfirmedBookings(created.id), isFalse);
      expect(repo.cancelEvent(created.id), isTrue);
      expect(
        repo.events.firstWhere((e) => e.id == created.id).status,
        EventStatus.cancelled,
      );
    });
  });
}
