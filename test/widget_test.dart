import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prathyasha/main.dart';
import 'package:prathyasha/screens/discover_screen.dart';
import 'package:prathyasha/screens/dispatch_screen.dart';
import 'package:prathyasha/screens/walkie_talkie_screen.dart';

void main() {
  testWidgets(
    'Prathyasha Public Mode, Registration, and Volunteer Mode 5-tab flows',
    (WidgetTester tester) async {
      await tester.pumpWidget(const PrathyashaApp());
      await tester.pumpAndSettle();

      // --- Public Mode (default: 2 bottom tabs) ---
      expect(find.text('Prathyasha'), findsOneWidget);
      expect(find.text('KERALA'), findsOneWidget);
      expect(find.text('Get Help'), findsOneWidget);
      expect(find.text('Emergency Info'), findsOneWidget);
      expect(find.text('Request Blood'), findsOneWidget);
      expect(find.text('Request Food'), findsOneWidget);
      expect(find.text('Disaster Rescue SOS'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text("Today's Free Meal Points"),
        200,
      );
      await tester.pumpAndSettle();
      expect(find.text("Today's Free Meal Points"), findsOneWidget);

      // Scroll back up to tap Request Blood
      await tester.scrollUntilVisible(find.text('Request Blood'), -200);
      await tester.pumpAndSettle();

      // Submit a Blood Request in Public Mode
      await tester.tap(find.text('Request Blood'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('A-'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Hospital Name & Ward'),
        'Baby Memorial Hospital, Kozhikode',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Bystander Contact Number'),
        '+91 98470 55511',
      );
      final broadcastBtn = find.text('Broadcast A- Blood Alert');
      await tester.ensureVisible(broadcastBtn);
      await tester.pumpAndSettle();
      await tester.tap(broadcastBtn);
      await tester.pumpAndSettle();

      final createdBlood = find.text('A- Blood Needed — 1 Unit');
      await tester.scrollUntilVisible(createdBlood, 250);
      await tester.pumpAndSettle();
      expect(createdBlood, findsOneWidget);

      // Emergency Info tab + Volunteer Registration flow
      await tester.tap(find.text('Emergency Info'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Kerala Emergency Helplines'),
        200,
      );
      await tester.pumpAndSettle();
      expect(find.text('Kerala Emergency Helplines'), findsOneWidget);
      expect(find.text('112'), findsOneWidget);
      expect(find.text('108'), findsOneWidget);

      final joinVolunteerBtn = find.text('Join as a Volunteer');
      await tester.scrollUntilVisible(joinVolunteerBtn, -200);
      await tester.pumpAndSettle();
      await tester.tap(joinVolunteerBtn);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Anandu Krishnan',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone Number'),
        '+91 94470 12345',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'District / Area'),
        'Kondotty, Malappuram',
      );
      await tester.tap(find.text('Verify & Enter Volunteer Mode'));
      await tester.pumpAndSettle();

      // --- Volunteer Mode (5 bottom tabs) ---
      expect(find.text('Public Mode'), findsOneWidget);
      expect(find.text('Dispatch'), findsOneWidget);
      expect(find.text('Dispatch Feed'), findsOneWidget);
      final dispatchScroll = find
          .descendant(
            of: find.byType(DispatchScreen),
            matching: find.byType(ListView),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('A- Blood Needed — 1 Unit'),
        200,
        scrollable: find
            .descendant(of: dispatchScroll, matching: find.byType(Scrollable))
            .first,
      );
      await tester.pumpAndSettle();
      expect(find.text('A- Blood Needed — 1 Unit'), findsOneWidget);

      // Programs & Drives tab (keeps Pothichoru + Discover join toggle)
      await tester.tap(find.text('Programs'));
      await tester.pumpAndSettle();
      expect(find.text('Pothichoru — Hospital Meal Drive'), findsOneWidget);
      expect(find.text('VERIFIED • RESERVED PROGRAM'), findsOneWidget);

      await tester.tap(find.text('Volunteer Drives (6)'));
      await tester.pumpAndSettle();
      expect(find.text('Volunteer Opportunities'), findsOneWidget);
      final discoverList = find
          .descendant(
            of: find.byType(DiscoverScreen),
            matching: find.byType(ListView),
          )
          .first;
      final discoverScroll = find
          .descendant(of: discoverList, matching: find.byType(Scrollable))
          .first;
      await tester.scrollUntilVisible(
        find.text('Join Drive').first,
        200,
        scrollable: discoverScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Join Drive').first);
      await tester.pumpAndSettle();
      expect(find.text('Joined'), findsWidgets);

      // Squad Chat tab
      await tester.tap(find.text('Chat'));
      await tester.pumpAndSettle();
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).clearSnackBars();
      await tester.pumpAndSettle();
      expect(find.text('Squad Chat'), findsOneWidget);
      expect(find.text('#all-volunteers'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        'On standby near Kondotty junction.',
      );
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      expect(find.text('On standby near Kondotty junction.'), findsOneWidget);

      // Walkie-Talkie tab
      await tester.tap(find.text('Radio'));
      await tester.pumpAndSettle();
      expect(find.text('Walkie-Talkie'), findsOneWidget);
      final radioList = find
          .descendant(
            of: find.byType(WalkieTalkieScreen),
            matching: find.byType(ListView),
          )
          .first;
      final radioScroll = find
          .descendant(of: radioList, matching: find.byType(Scrollable))
          .first;
      await tester.scrollUntilVisible(
        find.text('HOLD TO TALK'),
        200,
        scrollable: radioScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('HOLD TO TALK'), findsOneWidget);
      final sosBeacon = find.text('SOS Beacon');
      await tester.scrollUntilVisible(
        sosBeacon,
        200,
        scrollable: radioScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(sosBeacon);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('SOS BEACON').first,
        200,
        scrollable: radioScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('SOS BEACON'), findsWidgets);

      // My Squad tab shows newly registered volunteer + roster switch
      await tester.tap(find.text('My Squad'));
      await tester.pumpAndSettle();
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).clearSnackBars();
      await tester.pumpAndSettle();
      expect(find.text('Anandu Krishnan'), findsOneWidget);
      await tester.tap(find.text('Squad Roster (6)'));
      await tester.pumpAndSettle();
      expect(find.text('Arjun Nair'), findsOneWidget);
    },
  );
}
