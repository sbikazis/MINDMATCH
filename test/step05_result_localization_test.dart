import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/features/results/presentation/pages/step05_result_screen.dart';

void main() {
  Widget app(String assessmentId, List<QuizQuestion> questions) => MaterialApp(
        locale: const Locale('fr'),
        supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Step05ResultScreen(
          assessmentId: assessmentId,
          answers: List<int>.filled(questions.length, 2),
          questions: questions,
        ),
      );

  testWidgets('French emotional-intelligence report localizes its guidance', (tester) async {
    const question = QuizQuestion(
      id: 'ei_01',
      category: 'SELF_AWARENESS',
      prompt: 'Prompt',
      options: ['A', 'B', 'C', 'D'],
    );
    await tester.pumpWidget(app('emotional_intelligence', [question]));

    expect(find.text('Rapport d’intelligence émotionnelle'), findsOneWidget);
    expect(find.textContaining('Note brièvement tes émotions'), findsOneWidget);
    expect(find.textContaining('Conscience de soi'), findsOneWidget);
    expect(find.textContaining('Keep a short emotion'), findsNothing);
  });

  testWidgets('French philosophy report localizes all current labels and descriptions', (tester) async {
    const question = QuizQuestion(
      id: 'ph_01',
      category: 'KNOWLEDGE',
      prompt: 'Prompt',
      options: ['A', 'B', 'C', 'D'],
    );
    await tester.pumpWidget(app('philosophy', [question]));

    expect(find.text('Courants philosophiques et penseurs'), findsOneWidget);
    expect(find.text('Stoïcisme'), findsOneWidget);
    expect(find.textContaining('Penseurs : Zénon de Kition'), findsOneWidget);
    expect(find.textContaining('Principes : Se concentrer'), findsOneWidget);
    expect(find.text('Philosophical currents and thinkers'), findsNothing);
    expect(find.textContaining('Thinkers:'), findsNothing);
    expect(find.textContaining('Principles:'), findsNothing);
  });
}
