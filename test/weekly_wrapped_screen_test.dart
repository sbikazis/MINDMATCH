import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/history/presentation/pages/weekly_wrapped_screen.dart';

void main() {
  tearDown(() {
    MindMatchHistory.instance.entries.value = const [];
  });

  testWidgets('weekly wrapped shows a gentle empty state before three sessions', (tester) async {
    MindMatchHistory.instance.entries.value = const [];
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      home: WeeklyWrappedScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('YOUR WEEK IS JUST STARTING'), findsOneWidget);
    expect(find.textContaining('3 completed quiz sessions'), findsOneWidget);
  });

  testWidgets('weekly wrapped reports only real recent local sessions', (tester) async {
    final now = DateTime.now();
    MindMatchHistory.instance.entries.value = List.generate(3, (index) => QuizHistoryEntry(
      id: 'test-$index',
      completedAt: now.subtract(Duration(hours: index)),
      answers: const [0, 1, 2],
      questionIds: const ['hobby_learning', 'hobby_collect', 'read_genre'],
    ));

    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      home: WeeklyWrappedScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('YOUR WEEK IN MINDMATCH'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.textContaining('No population comparisons'), findsOneWidget);
  });
}
