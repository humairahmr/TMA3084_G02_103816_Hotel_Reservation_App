import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/gemini/gemini_page.dart';

Widget page(AskFn ask) => MaterialApp(home: GeminiPage(ask: ask));

void main() {
  testWidgets('starts with the default question', (tester) async {
    await tester.pumpWidget(page((q) async => ''));
    expect(find.text(defaultQuestion), findsOneWidget);
  });

  testWidgets('shows the answer', (tester) async {
    String? asked;
    await tester.pumpWidget(page((q) async {
      asked = q;
      return 'Pack light clothes and an umbrella.';
    }));
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(asked, defaultQuestion);
    expect(find.text('Gemini says'), findsOneWidget);
    expect(find.text('Pack light clothes and an umbrella.'), findsOneWidget);
  });

  testWidgets('empty answer shows a retry message', (tester) async {
    await tester.pumpWidget(page((q) async => ''));
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.text('Gemini gave no answer. Try again.'), findsOneWidget);
  });

  testWidgets('error shows a message', (tester) async {
    await tester.pumpWidget(page((q) async => throw Exception('offline')));
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not reach Gemini'), findsOneWidget);
  });

  testWidgets('blank question is not sent', (tester) async {
    var called = false;
    await tester.pumpWidget(page((q) async {
      called = true;
      return 'x';
    }));
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Ask'));
    await tester.pump();
    expect(called, isFalse);
    expect(find.text('Type a question first.'), findsOneWidget);
  });
}
