import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/reservation.dart';
import 'package:hotel_reservation_app/room_type.dart';

Finder get _nameField => find.widgetWithText(TextFormField, 'Guest name');
Finder get _phoneField => find.widgetWithText(TextFormField, 'Phone number');

Future<void> _fillValidForm(
  WidgetTester tester,
  Future<void> Function(Reservation) onReserve,
) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
      MaterialApp(home: BookingFormPage(onReserve: onReserve)));
  await tester.enterText(_nameField, 'Alice');
  await tester.enterText(_phoneField, '0123456789');
  await tester.tap(find.text('Choose check-in date'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(SwitchListTile));
  await tester.tap(find.byType(CheckboxListTile));
  await tester.pump();
}

void main() {
  test('toMap holds every booking field', () {
    final r = Reservation(
      guestName: 'Alice',
      phone: '0123456789',
      checkIn: DateTime(2026, 12, 20),
      guests: 2,
      room: RoomPreference.family,
      breakfast: true,
    );
    expect(r.toMap(), {
      'guestName': 'Alice',
      'phone': '0123456789',
      'checkIn': DateTime(2026, 12, 20),
      'guests': 2,
      'room': 'family',
      'breakfast': true,
    });
  });

  testWidgets('valid booking is saved, then the room list opens',
      (tester) async {
    Reservation? saved;
    await _fillValidForm(tester, (r) async => saved = r);
    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();
    expect(saved, isNotNull);
    expect(saved!.guestName, 'Alice');
    expect(saved!.phone, '0123456789');
    expect(saved!.guests, 2);
    expect(saved!.room, RoomPreference.double);
    expect(saved!.breakfast, isTrue);
    expect(find.text('Choose Your Room'), findsOneWidget);
  });

  testWidgets('save failure shows a message and stays on the form',
      (tester) async {
    await _fillValidForm(tester, (r) async => throw Exception('offline'));
    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();
    expect(find.text('Could not save the booking. Please try again.'),
        findsOneWidget);
    expect(find.text('Choose Your Room'), findsNothing);
  });

  testWidgets('invalid form is not saved', (tester) async {
    var called = false;
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        home: BookingFormPage(onReserve: (r) async => called = true)));
    await tester.tap(find.text('Reserve'));
    await tester.pump();
    expect(called, isFalse);
  });
}
