import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/home/presentation/pages/home_screen.dart';

void main() {
  testWidgets('home shows the MINDMATCH brand and the Mind Duel entry', (tester) async {
    await tester.pumpWidget(const MaterialApp(locale: Locale('en'), home: HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('MINDMATCH'), findsOneWidget);
    expect(find.text('MIND DUEL'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('home opens Mind Duel and explains that live rooms need configuration', (tester) async {
    await tester.pumpWidget(const MaterialApp(locale: Locale('en'), home: HomeScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Can you read your friend’s mind?'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // The screen restores its secure-storage draft asynchronously.
    // Wait for the choose-stage action to become available before asserting it.
    for (var attempt = 0; attempt < 30 && find.text('Play solo').evaluate().isEmpty; attempt++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('Play solo'), findsOneWidget);
    expect(find.text('Create an invite'), findsOneWidget);
    expect(find.text('I have an offline code'), findsOneWidget);
    expect(find.text('Live duel with a friend'), findsOneWidget);

    await tester.tap(find.text('Live duel with a friend'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Live rooms are not configured yet.'), findsOneWidget);
  });
}
