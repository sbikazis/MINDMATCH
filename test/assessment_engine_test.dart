import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/assessment/domain/assessment_engine.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';

void main() {
  const definition = AssessmentDefinition(
    id: 'sample',
    title: 'Sample assessment',
    dimensionLabels: {'reasoning': 'Reasoning', 'reflection': 'Reflection'},
    questions: [
      AssessmentQuestionDefinition(
        id: 'choice',
        type: AssessmentQuestionType.singleChoice,
        optionCount: 3,
        dimensionWeights: {'reasoning': 1},
        optionScores: {0: 0, 1: 50, 2: 100},
      ),
      AssessmentQuestionDefinition(
        id: 'multi',
        type: AssessmentQuestionType.multipleChoice,
        optionCount: 4,
        dimensionWeights: {'reasoning': 2, 'reflection': 1},
        optionScores: {0: 0, 1: 25, 2: 75, 3: 100},
      ),
      AssessmentQuestionDefinition(
        id: 'scale',
        type: AssessmentQuestionType.ratingScale,
        minimum: 1,
        maximum: 5,
        dimensionWeights: {'reflection': 1},
      ),
      AssessmentQuestionDefinition(
        id: 'note',
        type: AssessmentQuestionType.freeText,
        required: false,
      ),
    ],
  );

  test('evaluates weighted dimensions and exposes chart-ready points', () {
    final result = AssessmentEngine.evaluate(definition, const [
      AssessmentAnswer(questionId: 'choice', selectedOptions: [2]),
      AssessmentAnswer(questionId: 'multi', selectedOptions: [1, 3]),
      AssessmentAnswer(questionId: 'scale', scaleValue: 3),
      AssessmentAnswer(questionId: 'note', text: 'A short reflection'),
    ], completedAt: DateTime.utc(2026, 1, 1));

    expect(result.overallScore, closeTo(65.625, 0.01));
    expect(result.dimensions.map((item) => item.key), ['reasoning', 'reflection']);
    expect(result.dimensions.first.score, closeTo(75, 0.01));
    expect(result.dimensions.last.score, 56.25);
    expect(AssessmentEngine.chartData(result).map((point) => point.value),
        [result.dimensions.first.score, result.dimensions.last.score]);
    expect(result.toJson()['assessmentId'], 'sample');
    expect((result.toJson()['questionDefinitions'] as List).length, 4);
  });

  test('supports optional unanswered questions and unscored free text', () {
    final result = AssessmentEngine.evaluate(definition, const [
      AssessmentAnswer(questionId: 'choice', selectedOptions: [1]),
      AssessmentAnswer(questionId: 'multi', selectedOptions: [2]),
      AssessmentAnswer(questionId: 'scale', scaleValue: 5),
    ]);
    expect(result.answeredCount, 3);
    expect(result.scoredQuestionCount, 3);
    expect(result.overallScore, isNotNull);
  });

  test('rejects missing required answers, duplicate answers and invalid choices', () {
    expect(
      () => AssessmentEngine.evaluate(definition, const [
        AssessmentAnswer(questionId: 'choice', selectedOptions: [9]),
        AssessmentAnswer(questionId: 'multi', selectedOptions: [1]),
        AssessmentAnswer(questionId: 'scale', scaleValue: 3),
      ]),
      throwsArgumentError,
    );
    expect(
      AssessmentEngine.validate(definition, const [
        AssessmentAnswer(questionId: 'choice', selectedOptions: [1]),
        AssessmentAnswer(questionId: 'choice', selectedOptions: [2]),
      ]),
      isNotEmpty,
    );
    expect(
      AssessmentEngine.validate(definition, const [
        AssessmentAnswer(questionId: 'choice', selectedOptions: [1]),
      ]),
      isNotEmpty,
    );
  });

  test('validates rating bounds, multi-select duplicates and text length', () {
    expect(
      AssessmentEngine.validate(definition, const [
        AssessmentAnswer(questionId: 'choice', selectedOptions: [1]),
        AssessmentAnswer(questionId: 'multi', selectedOptions: [1, 1]),
        AssessmentAnswer(questionId: 'scale', scaleValue: 8),
      ]),
      isNotEmpty,
    );
    expect(
      AssessmentEngine.validate(definition, [
        const AssessmentAnswer(questionId: 'choice', selectedOptions: [1]),
        const AssessmentAnswer(questionId: 'multi', selectedOptions: [1]),
        const AssessmentAnswer(questionId: 'scale', scaleValue: 3),
        AssessmentAnswer(questionId: 'note', text: List<String>.filled(2001, 'x').join()),
      ]),
      isNotEmpty,
    );
  });

  test('legacy four-option packs adapt to the shared report model', () {
    const questions = [
      QuizQuestion(id: 'a', prompt: 'A?', options: ['A', 'B', 'C', 'D'], category: 'Focus'),
      QuizQuestion(id: 'b', prompt: 'B?', options: ['A', 'B', 'C', 'D'], category: 'Focus'),
    ];
    final report = AssessmentEngine.evaluateLegacyChoices(
      assessmentId: 'legacy-pack',
      title: 'Legacy pack',
      questions: questions,
      answers: const [0, 3],
      dimensionByQuestionId: const {'a': 'focus', 'b': 'focus'},
      optionScoresByQuestionId: const {
        'a': {0: 0, 1: 33.333, 2: 66.667, 3: 100},
        'b': {0: 0, 1: 33.333, 2: 66.667, 3: 100},
      },
    );
    expect(report.overallScore, closeTo(50, 0.01));
    expect(report.dimensions.single.key, 'focus');
    expect(report.questionCount, 2);
    expect(report.answeredCount, 2);
  });

  test('choice option counts are derived from authored options', () {
    const question = AssessmentQuestionDefinition(
      id: 'derived-options',
      type: AssessmentQuestionType.singleChoice,
      options: ['First', 'Second', 'Third'],
    );
    expect(question.optionCount, 3);
  });

  test('compatibility scoring is exact and rejects mismatched answer sets', () {
    expect(AssessmentEngine.compatibilityPercent([0, 1, 2, 3], [0, 3, 2, 1]), 50);
    expect(AssessmentEngine.compatibilityPercent([0, 1], [0]), isNull);
    expect(AssessmentEngine.compatibilityPercent([], []), isNull);
  });

  test('paired compatibility reports reject out-of-range opponent choices', () {
    const questions = [
      QuizQuestion(id: 'pair', prompt: 'Pair?', options: ['A', 'B', 'C', 'D'], category: 'PAIR'),
    ];
    expect(
      () => AssessmentEngine.evaluateCompatibility(
        assessmentId: 'pair',
        title: 'Pair',
        questions: questions,
        answers: const [1],
        otherAnswers: const [7],
      ),
      throwsArgumentError,
    );
  });

  test('free-text-only assessments do not invent a numeric score', () {
    const textOnly = AssessmentDefinition(
      id: 'reflection',
      title: 'Reflection',
      questions: [
        AssessmentQuestionDefinition(
          id: 'thought',
          type: AssessmentQuestionType.freeText,
        ),
      ],
    );
    final result = AssessmentEngine.evaluate(textOnly, const [
      AssessmentAnswer(questionId: 'thought', text: 'A considered response'),
    ]);
    expect(result.overallScore, isNull);
    expect(result.dimensions, isEmpty);
  });
}
