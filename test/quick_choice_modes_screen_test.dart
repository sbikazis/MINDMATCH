import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quick_play/presentation/quick_choice_modes_screen.dart';

void main() {
  testWidgets('Would You Rather can complete five untimed choices', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      home: QuickChoiceModesScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Would You Rather'), findsOneWidget);
    await tester.tap(find.text('PLAY WITHOUT TIMER'));
    await tester.pumpAndSettle();

    const choices = [
      'Explore somewhere new',
      'Create something',
      'Understand every language',
      'Plan it all',
      'One big idea',
    ];
    for (var round = 0; round < 5; round++) {
      expect(find.text('ROUND ${round + 1} OF 5'), findsOneWidget);
      await tester.tap(find.text(choices[round]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Five choices made.'), findsOneWidget);
    expect(find.text('There are no scores here—just five moments of discovery.'), findsOneWidget);
  });

  testWidgets('10-second Sprint is offered alongside untimed play', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      home: QuickChoiceModesScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('10-Second Sprint'), findsOneWidget);
    expect(find.text('Would You Rather'), findsOneWidget);
    expect(find.textContaining('untimed mode is always available'), findsOneWidget);
  });
}
