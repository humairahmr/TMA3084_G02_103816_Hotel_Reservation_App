// Run with an Android emulator open:
//   flutter test integration_test/app_test.dart
//
// Fake hotels, a fake GPS fix and a fake save keep this test independent
// of Firebase sign-in and of the emulator's location settings.
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:free_map/free_map.dart';
import 'package:hotel_reservation_app/app.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/gemini/gemini_page.dart';
import 'package:hotel_reservation_app/home_shell.dart';
import 'package:hotel_reservation_app/hotel_map/hotel.dart';
import 'package:hotel_reservation_app/hotel_map/hotel_map_screen.dart';
import 'package:hotel_reservation_app/hotel_map/locator.dart';
import 'package:hotel_reservation_app/reservation.dart';
import 'package:integration_test/integration_test.dart';

const fcsitPoint = LatLng(1.46829, 110.42905);

Widget buildApp({
  required Future<LocateResult> Function() locate,
  required List<Reservation> saved,
}) {
  return HotelApp(
    home: HomeShell(
      email: 'tester@unimas.my',
      onSignOut: () async {},
      pages: [
        BookingFormPage(onReserve: (r) async => saved.add(r)),
        HotelMapScreen(
          hotels: Stream.value(sampleHotels),
          locate: locate,
        ),
        GeminiPage(ask: (q) async => 'Bring an umbrella.'),
      ],
    ),
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await dotenv.load(fileName: '.env', isOptional: true);
  });

  testWidgets('guest books a room, then finds the nearest hotel',
      (tester) async {
    final saved = <Reservation>[];
    await tester.pumpWidget(buildApp(
      locate: () async => const LocateResult(LocateStatus.ok, fcsitPoint),
      saved: saved,
    ));
    await tester.pumpAndSettle();

    // 1. Book a room.
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Guest name'), 'Integration Guest');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone number'), '0123456789');
    await tester.tap(find.text('Choose check-in date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tester.ensureVisible(find.text('Reserve'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();
    expect(saved.single.guestName, 'Integration Guest');
    expect(find.text('Choose Your Room'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 2. Open the map and find the nearest hotel.
    await tester.tap(find.text('Hotels'));
    await tester.pumpAndSettle();
    // The map only draws markers inside the visible area, so hotels far
    // from FCSIT (e.g. Summer Mall Suites) are not built at this zoom.
    expect(
      find.descendant(
          of: find.byType(MarkerLayer), matching: find.byIcon(Icons.hotel)),
      findsWidgets,
    );
    await tester.tap(find.byKey(const ValueKey('locate-me')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nearest hotel: Campus View Hotel'),
        findsOneWidget);
  });

  testWidgets('guest denies location and sees a message', (tester) async {
    await tester.pumpWidget(buildApp(
      locate: () async => const LocateResult(LocateStatus.denied),
      saved: [],
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hotels'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('locate-me')));
    await tester.pumpAndSettle();
    expect(find.textContaining('permission denied'), findsOneWidget);
  });
}
