import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/auth/auth_errors.dart';
import 'package:hotel_reservation_app/auth/sign_in_page.dart';
import 'package:hotel_reservation_app/validators.dart';

Future<void> noop(String e, String p) async {}

Widget page({AuthAction signIn = noop, AuthAction signUp = noop}) =>
    MaterialApp(home: SignInPage(signIn: signIn, signUp: signUp));

Future<void> fill(WidgetTester tester, String email, String password) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
  await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'), password);
}

void main() {
  group('authErrorMessage', () {
    test('known codes have friendly text', () {
      expect(authErrorMessage('email-already-in-use'), contains('already'));
      expect(authErrorMessage('invalid-email'), contains('not valid'));
      expect(authErrorMessage('weak-password'), contains('stronger'));
      expect(authErrorMessage('wrong-password'), 'Wrong email or password.');
      expect(authErrorMessage('user-not-found'), 'Wrong email or password.');
      expect(authErrorMessage('invalid-credential'), 'Wrong email or password.');
      expect(authErrorMessage('too-many-requests'), contains('wait'));
      expect(authErrorMessage('network-request-failed'), contains('internet'));
    });
    test('unknown code is shown in brackets', () {
      expect(authErrorMessage('odd-code'), contains('(odd-code)'));
    });
  });

  group('validatePassword', () {
    test('empty', () => expect(validatePassword(''), 'Please enter a password'));
    test('null', () => expect(validatePassword(null), 'Please enter a password'));
    test('too short', () =>
        expect(validatePassword('12345'), contains('at least 6')));
    test('ok', () => expect(validatePassword('123456'), isNull));
  });

  group('SignInPage', () {
    testWidgets('empty form shows both errors', (tester) async {
      await tester.pumpWidget(page());
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pump();
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter a password'), findsOneWidget);
    });

    testWidgets('valid sign in calls signIn with trimmed email',
        (tester) async {
      String? got;
      await tester.pumpWidget(page(signIn: (e, p) async => got = '$e|$p'));
      await fill(tester, '  guest@unimas.my ', 'secret1');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(got, 'guest@unimas.my|secret1');
    });

    testWidgets('switch to sign up calls signUp', (tester) async {
      var signedUp = false;
      await tester.pumpWidget(page(signUp: (e, p) async => signedUp = true));
      await tester.tap(find.text('New guest? Create an account'));
      await tester.pump();
      expect(find.text('Create Account'), findsOneWidget);
      await fill(tester, 'new@unimas.my', 'secret1');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign up'));
      await tester.pumpAndSettle();
      expect(signedUp, isTrue);
    });

    testWidgets('switch back to sign in', (tester) async {
      await tester.pumpWidget(page());
      await tester.tap(find.text('New guest? Create an account'));
      await tester.pump();
      await tester.tap(find.text('Already have an account? Sign in'));
      await tester.pump();
      expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    });

    testWidgets('Firebase error is shown', (tester) async {
      await tester.pumpWidget(page(
          signIn: (e, p) async =>
              throw FirebaseAuthException(code: 'wrong-password')));
      await fill(tester, 'guest@unimas.my', 'secret1');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Wrong email or password.'), findsOneWidget);
    });

    testWidgets('other error is shown', (tester) async {
      await tester.pumpWidget(page(signIn: (e, p) async => throw Exception()));
      await fill(tester, 'guest@unimas.my', 'secret1');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Something went wrong. Please try again.'),
          findsOneWidget);
    });
  });
}
