import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prathyasha/main.dart';

void main() {
  testWidgets('Prathyasha loads core tabs, modals, filters, and toggles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PrathyashaApp());
    await tester.pumpAndSettle();

    // Home tab checks
    expect(find.text('Prathyasha'), findsOneWidget);
    expect(find.text('KERALA'), findsOneWidget);
    expect(find.text('Request Blood'), findsOneWidget);
    expect(find.text('Request Food'), findsOneWidget);
    expect(find.text('Disaster Rescue SOS'), findsOneWidget);

    // Open Blood Request modal and submit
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

    // Programs tab checks
    await tester.tap(find.text('Programs'));
    await tester.pumpAndSettle();
    expect(find.text('Pothichoru — Hospital Meal Drive'), findsOneWidget);
    expect(find.text('VERIFIED • RESERVED PROGRAM'), findsOneWidget);

    // Discover tab checks + Join toggle
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.text('Volunteer Opportunities'), findsOneWidget);
    final joinBtn = find.text('Join Drive').first;
    await tester.ensureVisible(joinBtn);
    await tester.pumpAndSettle();
    await tester.tap(joinBtn);
    await tester.pumpAndSettle();
    expect(find.text('Joined'), findsWidgets);

    // My Squad tab checks + segmented switch
    await tester.tap(find.text('My Squad'));
    await tester.pumpAndSettle();
    expect(find.text('Muhammed Fayis'), findsOneWidget);
    await tester.tap(find.text('Squad Roster (6)'));
    await tester.pumpAndSettle();
    expect(find.text('Arjun Nair'), findsOneWidget);
  });
}
