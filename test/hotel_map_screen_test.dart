import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:free_map/free_map.dart';
import 'package:hotel_reservation_app/hotel_map/hotel.dart';
import 'package:hotel_reservation_app/hotel_map/hotel_map_screen.dart';
import 'package:hotel_reservation_app/hotel_map/locator.dart';

const testHotels = [
  Hotel(id: 'a', name: 'Near Inn', position: LatLng(1.46780, 110.43010)),
  Hotel(id: 'b', name: 'Mid Lodge', position: LatLng(1.46520, 110.42762)),
];

Widget app(Future<LocateResult> Function() locate) => MaterialApp(
      home: HotelMapScreen(
        hotels: Stream.value(testHotels),
        locate: locate,
        showTiles: false, // no network in widget tests
      ),
    );

void main() {
  testWidgets('shows a marker for every hotel', (tester) async {
    await tester.pumpWidget(app(() async => const LocateResult(LocateStatus.ok)));
    await tester.pump();
    expect(find.byIcon(Icons.hotel), findsNWidgets(2));
  });

  testWidgets('every button has a tooltip', (tester) async {
    await tester.pumpWidget(app(() async => const LocateResult(LocateStatus.ok)));
    await tester.pump();
    expect(find.byTooltip('Find your location and the nearest hotel'),
        findsOneWidget);
    expect(find.byTooltip('Centre the map on FCSIT, UNIMAS'), findsOneWidget);
    expect(find.byTooltip('Zoom in'), findsOneWidget);
    expect(find.byTooltip('Zoom out'), findsOneWidget);
  });

  testWidgets('Locate me shows the nearest hotel', (tester) async {
    await tester.pumpWidget(app(() async =>
        const LocateResult(LocateStatus.ok, LatLng(1.46829, 110.42905))));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('locate-me')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nearest hotel: Near Inn'), findsOneWidget);
    expect(find.byIcon(Icons.person_pin_circle), findsOneWidget);
  });

  testWidgets('denied permission shows a message', (tester) async {
    await tester.pumpWidget(
        app(() async => const LocateResult(LocateStatus.denied)));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('locate-me')));
    await tester.pumpAndSettle();
    expect(find.textContaining('permission denied'), findsOneWidget);
    expect(find.byIcon(Icons.person_pin_circle), findsNothing);
  });

  testWidgets('blocked permission shows the settings message', (tester) async {
    await tester.pumpWidget(
        app(() async => const LocateResult(LocateStatus.deniedForever)));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('locate-me')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Settings'), findsOneWidget);
  });

  testWidgets('zoom and FCSIT buttons do not crash', (tester) async {
    await tester.pumpWidget(app(() async => const LocateResult(LocateStatus.ok)));
    await tester.pump();
    await tester.tap(find.text('Zoom in'));
    await tester.tap(find.text('Zoom out'));
    await tester.tap(find.text('FCSIT'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('stream error shows a message', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: HotelMapScreen(
        hotels: Stream.error('offline'),
        showTiles: false,
      ),
    ));
    await tester.pump();
    expect(find.text('Could not load hotels.'), findsOneWidget);
  });

  testWidgets('empty list shows Add sample hotels and seeds', (tester) async {
    var seeded = false;
    await tester.pumpWidget(MaterialApp(
      home: HotelMapScreen(
        hotels: Stream.value(const []),
        addSampleHotels: () async => seeded = true,
        showTiles: false,
      ),
    ));
    await tester.pump();
    await tester.tap(find.text('Add sample hotels'));
    await tester.pumpAndSettle();
    expect(seeded, isTrue);
    expect(find.text('Sample hotels added.'), findsOneWidget);
  });

  testWidgets('seeding failure shows a rules message', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: HotelMapScreen(
        hotels: Stream.value(const []),
        addSampleHotels: () async => throw Exception('denied'),
        showTiles: false,
      ),
    ));
    await tester.pump();
    await tester.tap(find.text('Add sample hotels'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Firestore rules'), findsOneWidget);
  });

  testWidgets('location service off shows its message', (tester) async {
    await tester.pumpWidget(
        app(() async => const LocateResult(LocateStatus.serviceOff)));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('locate-me')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Location is turned off'), findsOneWidget);
  });

  group('issue #2: distance in the marker tooltip', () {
    test('shows the distance from FCSIT', () {
      expect(hotelTooltip(testHotels.first), 'Near Inn · 129 m from FCSIT');
    });

    test('puts the address on the next line', () {
      const h = Hotel(
        id: 'c',
        name: 'Campus View Hotel',
        position: LatLng(1.46520, 110.42762),
        address: 'Near UNIMAS east campus',
      );
      expect(hotelTooltip(h),
          'Campus View Hotel · 379 m from FCSIT\nNear UNIMAS east campus');
    });

    testWidgets('marker tooltip on the map uses it', (tester) async {
      await tester.pumpWidget(
          app(() async => const LocateResult(LocateStatus.ok)));
      await tester.pump();
      expect(find.byTooltip('Near Inn · 129 m from FCSIT'), findsOneWidget);
    });
  });
}
