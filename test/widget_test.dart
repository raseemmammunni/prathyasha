import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prathyasha/main.dart';
import 'package:prathyasha/screens/alerts_weather_screen.dart';
import 'package:prathyasha/screens/discover_screen.dart';
import 'package:prathyasha/screens/dispatch_screen.dart';
import 'package:prathyasha/screens/emergency_info_screen.dart';
import 'package:prathyasha/screens/public_help_screen.dart';
import 'package:prathyasha/screens/walkie_talkie_screen.dart';
import 'package:prathyasha/services/location_service.dart';
import 'package:prathyasha/widgets/live_home_hero_card.dart';

class _FakeLocationService extends LocationService {
  const _FakeLocationService(this.result);

  final DetectedLocation result;

  @override
  Future<DetectedLocation> detectCurrentLocation({
    String fallbackDistrict = 'Kozhikode',
  }) async {
    return result;
  }
}

void main() {
  testWidgets(
    'Prathyasha unified Hero Card falls back gracefully when location is unavailable',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const PrathyashaApp(
          locationService: _FakeLocationService(
            DetectedLocation.unavailable(district: 'Kozhikode'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LiveHomeHeroCard), findsOneWidget);
      expect(
        find.text('Location unavailable — Tap to select'),
        findsOneWidget,
      );
      expect(find.text('Alerts & Next Steps →'), findsOneWidget);
    },
  );

  testWidgets(
    'Prathyasha auto-detects location, Public Mode (3 tabs), district switcher, checklist, Registration, and Volunteer Mode',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const PrathyashaApp(
          locationService: _FakeLocationService(
            DetectedLocation(
              status: LocationDetectionStatus.detected,
              district: 'Kozhikode',
              displayLabel: 'Kozhikode, Kerala',
              isAutoDetected: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // --- Public Mode (default: 3 bottom tabs + unified live Hero Card) ---
      expect(find.text('Prathyasha'), findsOneWidget);
      expect(find.text('KERALA'), findsOneWidget);
      expect(find.byType(LiveHomeHeroCard), findsOneWidget);
      expect(find.text('Kozhikode, Kerala'), findsOneWidget);
      expect(find.text('Alerts & Next Steps →'), findsOneWidget);
      expect(find.text('Get Help'), findsOneWidget);
      expect(find.text('Alerts & News'), findsOneWidget);
      expect(find.text('Emergency Info'), findsOneWidget);
      expect(find.text('Request Blood'), findsOneWidget);

      final publicScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(PublicHelpScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
          .first;

      await tester.scrollUntilVisible(
        find.text('Request Food'),
        150,
        scrollable: publicScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Request Food'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Disaster Rescue SOS'),
        150,
        scrollable: publicScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Disaster Rescue SOS'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text("Today's Free Meal Points"),
        200,
        scrollable: publicScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text("Today's Free Meal Points"), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Request Blood'),
        -200,
        scrollable: publicScroll,
      );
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
      await tester.scrollUntilVisible(
        createdBlood,
        250,
        scrollable: publicScroll,
      );
      await tester.pumpAndSettle();
      expect(createdBlood, findsOneWidget);

      // Jump straight to Alerts & News tab
      await tester.tap(find.text('Alerts & News'));
      await tester.pumpAndSettle();
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).clearSnackBars();
      await tester.pumpAndSettle();

      expect(find.text('Kozhikode'), findsWidgets);
      expect(find.text('What to Do Next'), findsOneWidget);

      // Switch district from Kozhikode -> Wayanad (Red Alert)
      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Wayanad'),
        250,
        scrollable: find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wayanad'));
      await tester.pumpAndSettle();
      expect(find.text('Wayanad'), findsWidgets);
      expect(find.textContaining('RED ALERT'), findsWidgets);

      final alertsScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(AlertsWeatherScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
          .first;

      await tester.scrollUntilVisible(
        find.text('5-Day Weather & Rain Forecast'),
        220,
        scrollable: alertsScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('5-Day Weather & Rain Forecast'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Hazard Risk Status'),
        220,
        scrollable: alertsScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Flood Risk'), findsOneWidget);
      expect(find.text('Landslide Risk'), findsOneWidget);

      // Tick an interactive "What To Do Next" checklist item
      final grabBag = find.text('Pack 72-hour Emergency Grab-Bag');
      await tester.scrollUntilVisible(
        grabBag,
        220,
        scrollable: alertsScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('1 / 4 READY'), findsOneWidget);
      await tester.tap(grabBag);
      await tester.pumpAndSettle();
      expect(find.text('2 / 4 READY'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Official Alert Bulletins'),
        240,
        scrollable: alertsScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Official Alert Bulletins'), findsOneWidget);

      // --- Emergency Info tab + Volunteer Registration flow ---
      await tester.tap(find.text('Emergency Info'));
      await tester.pumpAndSettle();
      final infoScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(EmergencyInfoScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
          .first;

      await tester.scrollUntilVisible(
        find.text('Kerala Emergency Helplines'),
        200,
        scrollable: infoScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Kerala Emergency Helplines'), findsOneWidget);
      expect(find.text('112'), findsOneWidget);
      expect(find.text('108'), findsOneWidget);

      final joinVolunteerBtn = find.text('Join as a Volunteer');
      await tester.scrollUntilVisible(
        joinVolunteerBtn,
        -200,
        scrollable: infoScroll,
      );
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
      expect(
        find.descendant(
          of: find.byType(DispatchScreen),
          matching: find.byType(LiveHomeHeroCard),
        ),
        findsOneWidget,
      );
      final dispatchScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(DispatchScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Dispatch Feed'),
        150,
        scrollable: dispatchScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Dispatch Feed'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('A- Blood Needed — 1 Unit'),
        200,
        scrollable: dispatchScroll,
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
      final discoverScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(DiscoverScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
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
      final radioScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(WalkieTalkieScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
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
