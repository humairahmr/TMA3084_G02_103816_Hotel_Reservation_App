import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/app.dart';
import 'package:hotel_reservation_app/home_shell.dart';

void main() {
  Widget shell({Future<void> Function()? onSignOut}) => HotelApp(
        home: HomeShell(
          email: 'guest@unimas.my',
          onSignOut: onSignOut ?? () async {},
          pages: const [
            Center(child: Text('BOOK PAGE')),
            Center(child: Text('MAP PAGE')),
            Center(child: Text('GEMINI PAGE')),
          ],
        ),
      );

  testWidgets('opens on the Book tab', (tester) async {
    await tester.pumpWidget(shell());
    expect(find.text('BOOK PAGE'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('tabs switch pages', (tester) async {
    await tester.pumpWidget(shell());
    await tester.tap(find.text('Hotels'));
    await tester.pumpAndSettle();
    final stack = tester.widget<IndexedStack>(find.byType(IndexedStack));
    expect(stack.index, 1);
    await tester.tap(find.text('Ask Gemini'));
    await tester.pumpAndSettle();
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 2);
  });

  testWidgets('account tab shows email and signs out', (tester) async {
    var signedOut = false;
    await tester.pumpWidget(shell(onSignOut: () async => signedOut = true));
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('guest@unimas.my'), findsOneWidget);
    await tester.tap(find.text('Sign out'));
    await tester.pump();
    expect(signedOut, isTrue);
  });

  testWidgets('HotelApp defaults to the booking form', (tester) async {
    await tester.pumpWidget(const HotelApp());
    expect(find.text('Book a Room'), findsOneWidget);
  });
}
