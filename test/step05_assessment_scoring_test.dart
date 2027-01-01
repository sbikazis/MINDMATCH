import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/assessment/domain/step05_assessment_scoring.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';

void main() {
  const assessmentCategories = {
    'emotional_intelligence': [
      'SELF_AWARENESS',
      'EMOTIONAL_REGULATION',
      'EMPATHY',
      'COMMUNICATION',
      'RELATIONSHIPS',
    ],
    'professional_interests': [
      'INVESTIGATIVE',
      'CREATIVE',
      'SOCIAL',
      'ENTERPRISING',
      'ORGANIZING',
    ],
    'philosophy': [
      'KNOWLEDGE',
      'ETHICS',
      'MEANING',
      'SOCIETY',
      'LIFE_PRACTICE',
    ],
  };

  for (final entry in assessmentCategories.entries) {
    test('${entry.key} scores five independent dimensions on the 0–100 scale', () {
      final questions = <QuizQuestion>[
        for (final category in entry.value)
          for (var index = 0; index < 6; index++)
            QuizQuestion(
              id: '${entry.key}_${category}_$index',
              category: category,
              prompt: 'Prompt',
              options: const ['A', 'B', 'C', 'D'],
            ),
      ];

      final low = scoreStep05Assessment(
        assessmentId: entry.key,
        questions: questions,
        answers: List<int>.filled(30, 0),
      );
      final high = scoreStep05Assessment(
        assessmentId: entry.key,
        questions: questions,
        answers: List<int>.filled(30, 3),
      );

      expect(low.dimensionScores.keys.toSet(), entry.value.toSet());
      expect(low.dimensionScores.values, everyElement(0));
      expect(low.overallScore, 0);
      expect(high.dimensionScores.values, everyElement(100));
      expect(high.overallScore, 100);
    });
  }

  test('rejects unsupported assessments, incomplete rounds and invalid choices', () {
    const questions = [
      QuizQuestion(id: 'q', category: 'SELF_AWARENESS', prompt: 'Q?', options: ['A', 'B', 'C', 'D']),
    ];
    expect(
      () => scoreStep05Assessment(assessmentId: 'unknown', questions: questions, answers: const [0]),
      throwsArgumentError,
    );
    expect(
      () => scoreStep05Assessment(assessmentId: 'emotional_intelligence', questions: questions, answers: const []),
      throwsArgumentError,
    );
    expect(
      () => scoreStep05Assessment(assessmentId: 'emotional_intelligence', questions: questions, answers: const [4]),
      throwsArgumentError,
    );
  });
}
