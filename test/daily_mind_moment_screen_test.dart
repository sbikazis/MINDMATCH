import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/daily/domain/daily_mind_moment.dart';
import 'package:mindmatch/features/daily/presentation/daily_mind_moment_screen.dart';

void main() {
  testWidgets('daily mind moment completes the story and reveals its result', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        home: DailyMindMomentScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(dailyMindMomentFor(DateTime.now()).title.en), findsOneWidget);
    await tester.tap(find.text('ENTER THE MOMENT'));
    await tester.pumpAndSettle();

    for (var step = 0; step < dailyMindMomentPrompts.length; step++) {
      expect(find.text('${step + 1} / 3'), findsOneWidget);
      await tester.tap(find.text(dailyMindMomentPrompts[step].options[step].en));
      await tester.pumpAndSettle();

      await tester.tap(find.text(step == 2 ? 'REVEAL MY MOMENT' : 'CONTINUE'));
      await tester.pumpAndSettle();
    }

    expect(find.text('YOUR MOMENT, DECODED'), findsOneWidget);
    expect(find.text('WHAT SHAPED THIS READ'), findsOneWidget);
    expect(find.text('A question to keep'), findsOneWidget);
    expect(find.text('A tiny experiment'), findsOneWidget);
  });

  testWidgets('daily moment cannot continue before a choice is selected', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        home: DailyMindMomentScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ENTER THE MOMENT'));
    await tester.pumpAndSettle();

    final continueButton = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('CONTINUE'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(continueButton.onPressed, isNull);
  });
}
