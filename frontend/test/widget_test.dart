import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/app.dart';
import 'package:frontend/data/services/auth_service.dart';
import 'package:frontend/data/services/organizer_data_service.dart';

void main() {
  testWidgets('Role selection, demo login, dashboard, and navigation smoke test',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      EventFlexApp(
        authService: DemoAuthService(simulatedDelay: Duration.zero),
        organizerDataService:
            const MockOrganizerDataService(simulatedDelay: Duration.zero),
      ),
    );

    // Verify Role Selection initial screen
    expect(find.text('Welcome to EventFlex'), findsOneWidget);
    expect(find.text('Event Organizer'), findsOneWidget);
    expect(find.text('Service Owner / Business Boss'), findsOneWidget);

    // Tap Event Organizer card
    await tester.tap(find.text('Event Organizer'));
    await tester.pumpAndSettle();

    // Verify Login Screen and validation on empty submit
    expect(find.text('Organizer Sign In'), findsOneWidget);
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(
      find.text('Email address or phone number is required.'),
      findsOneWidget,
    );

    // Fill demo credentials and log in
    await tester.tap(find.text('Use Demo Account'));
    await tester.pump();
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    // Verify Organizer Home Dashboard renders derived metrics & 5 bottom nav tabs
    expect(find.text('Create New Event'), findsOneWidget);
    expect(find.text('Total events'), findsOneWidget);
    expect(find.text('Active bookings'), findsOneWidget);
    expect(find.text('Pending quotes'), findsOneWidget);
    expect(find.text('Meera & Kabir Wedding Reception'), findsWidgets);

    // Verify bottom navigation tabs exist
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('My Events'), findsWidgets);
    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Navigate to Bookings tab
    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('EF-BKG-1042'), findsOneWidget);

    // Navigate to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Ananya Sharma'), findsOneWidget);
    expect(find.byIcon(Icons.logout_rounded), findsOneWidget);
  });
}
