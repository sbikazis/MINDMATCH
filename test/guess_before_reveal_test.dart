import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/challenges/data/challenge_codec.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_catalog.dart';
import 'package:mindmatch/features/results/presentation/pages/result_screen.dart';

void main() {
  testWidgets('classic match asks for a prediction before showing the score', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final questions = quickMixQuestions(seed: 7);
    final friendAnswers = List<int>.filled(questions.length, 0);

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      home: ResultScreen(
        answers: List<int>.filled(questions.length, 0),
        quizQuestions: questions,
        incomingChallenge: ChallengeData(answers: friendAnswers, questionIds: questions.map((q) => q.id).toList()),
        saveToHistory: false,
        showBannerAd: false,
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('How many answers do you think matched?'), findsOneWidget);
    expect(find.text('100%'), findsNothing);

    await tester.tap(find.text('REVEAL THE MATCH'));
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOneWidget);
    expect(find.textContaining('Your prediction: 0 / 7'), findsOneWidget);
    // Let any short-lived UI timers (for example, ad placeholders) finish
    // before the widget tree is disposed by the test binding.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
