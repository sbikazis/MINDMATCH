import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/features/results/presentation/pages/step05_result_screen.dart';

void main() {
  const emotionalCategories = [
    'SELF_AWARENESS',
    'EMOTIONAL_REGULATION',
    'EMPATHY',
    'COMMUNICATION',
    'RELATIONSHIPS',
  ];
  const philosophyCategories = [
    'KNOWLEDGE',
    'ETHICS',
    'MEANING',
    'SOCIETY',
    'LIFE_PRACTICE',
  ];

  List<QuizQuestion> questionsFor(List<String> categories, String prefix) => [
        for (var index = 0; index < categories.length; index++)
          QuizQuestion(
            id: '${prefix}_${index + 1}',
            category: categories[index],
            prompt: 'Prompt',
            options: const ['A', 'B', 'C', 'D'],
          ),
      ];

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
    await tester.pumpWidget(app(
      'emotional_intelligence',
      questionsFor(emotionalCategories, 'ei'),
    ));

    expect(find.text('Rapport d’intelligence émotionnelle'), findsOneWidget);
    expect(find.textContaining('Note brièvement tes émotions'), findsOneWidget);
    expect(find.textContaining('Conscience de soi'), findsOneWidget);
    expect(find.textContaining('Keep a short emotion'), findsNothing);
  });

  testWidgets('French philosophy report localizes all current labels and descriptions', (tester) async {
    await tester.pumpWidget(app(
      'philosophy',
      questionsFor(philosophyCategories, 'ph'),
    ));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Courants philosophiques et penseurs'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Courants philosophiques et penseurs'), findsOneWidget);
    expect(find.text('Philosophical currents and thinkers'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Stoïcisme'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Stoïcisme'), findsOneWidget);
    expect(find.textContaining('Penseurs : Zénon de Kition'), findsOneWidget);
    expect(find.textContaining('Principes : Se concentrer'), findsOneWidget);
    expect(find.text('Philosophical currents and thinkers'), findsNothing);
    expect(find.textContaining('Thinkers:'), findsNothing);
    expect(find.textContaining('Principles:'), findsNothing);
  });
}
