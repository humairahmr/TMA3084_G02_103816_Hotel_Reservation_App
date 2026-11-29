// test/booking_form_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';

const _validName = 'Alice';
const _validPhone = '0123456789'; // 10 digits

const _nameRequired = 'Please enter your name';
const _phoneRequired = 'Please enter your phone number';
const _dateRequired = 'Choose a check-in date';
const _policyRequired = 'Please accept the hotel policy';

Finder get _nameField => find.widgetWithText(TextFormField, 'Guest name');
Finder get _phoneField => find.widgetWithText(TextFormField, 'Phone number');
Finder get _reserveButton => find.text('Reserve');

Future<void> _pumpForm(WidgetTester tester) async {
  // Tall viewport so the whole form (including Reserve) is on screen.
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
}

Future<void> _tapReserve(WidgetTester tester) async {
  await tester.tap(_reserveButton);
  await tester.pump();
}

/// Opens the date picker and confirms its default date (today).
Future<void> _pickCheckInDate(WidgetTester tester) async {
  await tester.tap(find.text('Choose check-in date'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'AC1: tapping Reserve with every field empty shows errors for name, '
    'phone, check-in date and policy',
    (tester) async {
      await _pumpForm(tester);

      await _tapReserve(tester);

      expect(
        find.descendant(of: _nameField, matching: find.text(_nameRequired)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _phoneField, matching: find.text(_phoneRequired)),
        findsOneWidget,
      );
      expect(find.text(_dateRequired), findsOneWidget);
      expect(find.text(_policyRequired), findsOneWidget);
    },
  );

  testWidgets(
    'AC2: a phone number with fewer than 10 digits shows the phone message',
    (tester) async {
      await _pumpForm(tester);

      await tester.enterText(_nameField, _validName);
      await tester.enterText(_phoneField, '12345');
      await _tapReserve(tester);

      expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
    },
  );

  testWidgets(
    'AC3: a name with fewer than 3 characters shows the name message',
    (tester) async {
      await _pumpForm(tester);

      await tester.enterText(_nameField, 'Al');
      await tester.enterText(_phoneField, _validPhone);
      await _tapReserve(tester);

      expect(find.text('Name must have at least 3 characters'), findsOneWidget);
    },
  );

  testWidgets(
    'AC4: valid name, phone, check-in date and accepted policy opens the '
    'Choose Your Room screen',
    (tester) async {
      await _pumpForm(tester);

      await tester.enterText(_nameField, _validName);
      await tester.enterText(_phoneField, _validPhone);
      await _pickCheckInDate(tester);
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();

      await tester.tap(_reserveButton);
      await tester.pumpAndSettle();

      expect(find.text('Choose Your Room'), findsOneWidget);
    },
  );

  testWidgets(
    'AC5: typing a valid name clears the error under the name field',
    (tester) async {
      await _pumpForm(tester);

      // Create the error: tap Reserve with an empty name.
      await _tapReserve(tester);
      expect(
        find.descendant(of: _nameField, matching: find.text(_nameRequired)),
        findsOneWidget,
      );

      // Type a valid name; the error should go away.
      await tester.enterText(_nameField, _validName);
      await tester.pump();

      expect(
        find.descendant(of: _nameField, matching: find.text(_nameRequired)),
        findsNothing,
      );
    },
  );
}