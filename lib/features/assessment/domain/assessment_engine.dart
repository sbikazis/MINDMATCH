import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';

/// Supported response shapes shared by all assessment experiences.
enum AssessmentQuestionType {
  singleChoice,
  multipleChoice,
  ratingScale,
  freeText,
}

class AssessmentQuestionDefinition {
  const AssessmentQuestionDefinition({
    required this.id,
    required this.type,
    this.prompt = '',
    this.options = const [],
    int? optionCount,
    this.minimum = 0,
    this.maximum = 100,
    this.required = true,
    this.dimensionWeights = const {},
    this.optionScores = const {},
  }) : _optionCount = optionCount;

  final String id;
  final AssessmentQuestionType type;
  final String prompt;
  final List<String> options;
  final int? _optionCount;
  int get optionCount => _optionCount ?? options.length;
  final int minimum;
  final int maximum;
  final bool required;

  /// Relative contribution of this question to each named dimension.
  final Map<String, double> dimensionWeights;

  /// Explicit normalized score (0–100) for each option index.
  /// Missing entries are intentionally unscored, not treated as zero.
  final Map<int, double> optionScores;
}

class AssessmentDefinition {
  const AssessmentDefinition({
    required this.id,
    required this.title,
    required this.questions,
    this.dimensionLabels = const {},
    this.version = 1,
  });

  final String id;
  final String title;
  final List<AssessmentQuestionDefinition> questions;
  final Map<String, String> dimensionLabels;
  final int version;
}

class AssessmentAnswer {
  const AssessmentAnswer({
    required this.questionId,
    this.selectedOptions = const [],
    this.scaleValue,
    this.text,
  });

  final String questionId;
  final List<int> selectedOptions;
  final int? scaleValue;
  final String? text;

  Map<String, Object?> toJson() => {
        'questionId': questionId,
        if (selectedOptions.isNotEmpty) 'selectedOptions': selectedOptions,
        if (scaleValue != null) 'scaleValue': scaleValue,
        if (text != null) 'text': text,
      };

  factory AssessmentAnswer.fromJson(Map<String, Object?> json) {
    final rawOptions = json['selectedOptions'];
    return AssessmentAnswer(
      questionId: json['questionId'] as String,
      selectedOptions: rawOptions is List
          ? List<int>.unmodifiable(rawOptions.cast<int>())
          : const [],
      scaleValue: (json['scaleValue'] as num?)?.toInt(),
      text: json['text'] as String?,
    );
  }
}

class AssessmentDimensionResult {
  const AssessmentDimensionResult({
    required this.key,
    required this.label,
    required this.score,
    required this.questionCount,
  });

  final String key;
  final String label;
  final double score;
  final int questionCount;

  Map<String, Object?> toJson() => {
        'key': key,
        'label': label,
        'score': score,
        'questionCount': questionCount,
      };
}

class AssessmentResult {
  const AssessmentResult({
    required this.assessmentId,
    required this.assessmentTitle,
    required this.completedAt,
    required this.answers,
    required this.questionDefinitions,
    required this.dimensions,
    required this.questionCount,
    required this.answeredCount,
    required this.scoredQuestionCount,
    this.overallScore,
  });

  final String assessmentId;
  final String assessmentTitle;
  final DateTime completedAt;
  final List<AssessmentAnswer> answers;
  final List<AssessmentQuestionDefinition> questionDefinitions;
  final List<AssessmentDimensionResult> dimensions;
  final int questionCount;
  final int answeredCount;
  final int scoredQuestionCount;
  final double? overallScore;

  Map<String, Object?> toJson() => {
        'version': 1,
        'assessmentId': assessmentId,
        'assessmentTitle': assessmentTitle,
        'completedAt': completedAt.toUtc().toIso8601String(),
        'answers': answers.map((answer) => answer.toJson()).toList(),
        'questionDefinitions': questionDefinitions.map((question) => {
          'id': question.id,
          'type': question.type.name,
          'prompt': question.prompt,
          'options': question.options,
          'optionCount': question.optionCount,
          'minimum': question.minimum,
          'maximum': question.maximum,
          'required': question.required,
          'dimensionWeights': question.dimensionWeights,
          'optionScores': question.optionScores.map((key, value) => MapEntry(key.toString(), value)),
        }).toList(),
        'dimensions': dimensions.map((dimension) => dimension.toJson()).toList(),
        'questionCount': questionCount,
        'answeredCount': answeredCount,
        'scoredQuestionCount': scoredQuestionCount,
        if (overallScore != null) 'overallScore': overallScore,
      };
}

class AssessmentChartPoint {
  const AssessmentChartPoint({
    required this.label,
    required this.value,
    required this.dimensionKey,
  });

  final String label;
  final double value;
  final String dimensionKey;
}

/// Pure assessment validation and scoring. It performs no storage or UI work.
class AssessmentEngine {
  const AssessmentEngine._();

  static List<String> validate(
    AssessmentDefinition definition,
    List<AssessmentAnswer> answers,
  ) {
    final errors = <String>[];
    final questionIds = definition.questions.map((question) => question.id).toList();
    if (definition.id.trim().isEmpty || definition.title.trim().isEmpty ||
        definition.version < 1 || definition.questions.isEmpty) {
      return const ['An assessment needs an ID and at least one question.'];
    }
    if (questionIds.any((id) => id.trim().isEmpty) ||
        questionIds.toSet().length != questionIds.length) {
      errors.add('Question IDs must be non-empty and unique.');
    }
    final answerIds = answers.map((answer) => answer.questionId).toList();
    if (answerIds.toSet().length != answerIds.length) {
      errors.add('A question cannot have more than one submitted answer.');
    }
    final questionsById = {
      for (final question in definition.questions) question.id: question,
    };
    for (final answer in answers) {
      final question = questionsById[answer.questionId];
      if (question == null) {
        errors.add('An answer references an unknown question.');
        continue;
      }
      if (question.required &&
          answer.selectedOptions.isEmpty &&
          answer.scaleValue == null &&
          (answer.text == null || answer.text!.trim().isEmpty)) {
        errors.add('A required question has no answer.');
        continue;
      }
      switch (question.type) {
        case AssessmentQuestionType.singleChoice:
          if (answer.selectedOptions.length != 1 ||
              answer.selectedOptions.any((value) => value < 0 || value >= question.optionCount)) {
            errors.add('A single-choice answer must select exactly one valid option.');
          }
          if (answer.scaleValue != null || answer.text != null) {
            errors.add('A single-choice answer contains an incompatible value.');
          }
          break;
        case AssessmentQuestionType.multipleChoice:
          if (answer.selectedOptions.toSet().length != answer.selectedOptions.length ||
              answer.selectedOptions.any((value) => value < 0 || value >= question.optionCount)) {
            errors.add('A multiple-choice answer contains duplicate or invalid options.');
          }
          if (answer.scaleValue != null || answer.text != null) {
            errors.add('A multiple-choice answer contains an incompatible value.');
          }
          break;
        case AssessmentQuestionType.ratingScale:
          final value = answer.scaleValue;
          if (value == null || value < question.minimum || value > question.maximum ||
              answer.selectedOptions.isNotEmpty || answer.text != null) {
            errors.add('A rating answer is outside its allowed range.');
          }
          break;
        case AssessmentQuestionType.freeText:
          final value = answer.text;
          if ((question.required && (value == null || value.trim().isEmpty)) ||
              (value?.length ?? 0) > 2000 ||
              answer.selectedOptions.isNotEmpty || answer.scaleValue != null) {
            errors.add('A text answer is empty or exceeds the 2,000 character limit.');
          }
          break;
      }
    }
    for (final question in definition.questions) {
      if (question.required && !answerIds.contains(question.id)) {
        errors.add('A required question is unanswered.');
      }
    }
    for (final question in definition.questions) {
      if ((question.type == AssessmentQuestionType.singleChoice ||
              question.type == AssessmentQuestionType.multipleChoice) &&
          question.optionCount < 1 ||
          (question.options.isNotEmpty && question.options.length != question.optionCount)) {
        errors.add('Choice questions must define at least one option.');
      }
      if (question.type == AssessmentQuestionType.ratingScale &&
          question.maximum <= question.minimum) {
        errors.add('Rating scales must have a maximum greater than the minimum.');
      }
      if (question.dimensionWeights.keys.any((key) => key.trim().isEmpty) ||
          question.dimensionWeights.values.any((weight) => !weight.isFinite || weight <= 0) ||
          question.optionScores.entries.any((entry) =>
              entry.key < 0 ||
              entry.key >= question.optionCount ||
              !entry.value.isFinite ||
              entry.value < 0 ||
              entry.value > 100)) {
        errors.add('Scoring weights and option scores must be valid normalized values.');
      }
    }
    return List<String>.unmodifiable(errors.toSet());
  }

  static AssessmentResult evaluate(
    AssessmentDefinition definition,
    List<AssessmentAnswer> answers, {
    DateTime? completedAt,
  }) {
    final errors = validate(definition, answers);
    if (errors.isNotEmpty) throw ArgumentError(errors.join(' '));

    final answerById = {for (final answer in answers) answer.questionId: answer};
    final weightedTotals = <String, double>{};
    final totalWeights = <String, double>{};
    final questionCounts = <String, int>{};
    var scoredQuestions = 0;

    for (final question in definition.questions) {
      final answer = answerById[question.id];
      if (answer == null || question.dimensionWeights.isEmpty) continue;
      final score = _score(question, answer);
      if (score == null) continue;
      scoredQuestions++;
      for (final entry in question.dimensionWeights.entries) {
        weightedTotals.update(entry.key, (value) => value + score * entry.value,
            ifAbsent: () => score * entry.value);
        totalWeights.update(entry.key, (value) => value + entry.value,
            ifAbsent: () => entry.value);
        questionCounts.update(entry.key, (value) => value + 1, ifAbsent: () => 1);
      }
    }

    final dimensions = weightedTotals.keys.map((key) {
      final score = weightedTotals[key]! / totalWeights[key]!;
      return AssessmentDimensionResult(
        key: key,
        label: definition.dimensionLabels[key] ?? key,
        score: score.clamp(0, 100).toDouble(),
        questionCount: questionCounts[key] ?? 0,
      );
    }).toList(growable: false)
      ..sort((a, b) => a.key.compareTo(b.key));

    final overall = dimensions.isEmpty
        ? null
        : dimensions.fold<double>(0, (sum, item) => sum + item.score) / dimensions.length;

    return AssessmentResult(
      assessmentId: definition.id,
      assessmentTitle: definition.title,
      completedAt: completedAt ?? DateTime.now(),
      answers: List<AssessmentAnswer>.unmodifiable(answers),
      questionDefinitions: List<AssessmentQuestionDefinition>.unmodifiable(definition.questions),
      dimensions: List<AssessmentDimensionResult>.unmodifiable(dimensions),
      questionCount: definition.questions.length,
      answeredCount: answers.length,
      scoredQuestionCount: scoredQuestions,
      overallScore: overall,
    );
  }

  static double? _score(
    AssessmentQuestionDefinition question,
    AssessmentAnswer answer,
  ) {
    switch (question.type) {
      case AssessmentQuestionType.singleChoice:
      case AssessmentQuestionType.multipleChoice:
        if (answer.selectedOptions.any((option) => !question.optionScores.containsKey(option))) {
          return null;
        }
        final values = answer.selectedOptions
            .map((option) => question.optionScores[option]!)
            .toList(growable: false);
        if (values.isEmpty) return null;
        return values.reduce((a, b) => a + b) / values.length;
      case AssessmentQuestionType.ratingScale:
        final value = answer.scaleValue;
        if (value == null || question.maximum == question.minimum) return null;
        return ((value - question.minimum) /
                (question.maximum - question.minimum) *
                100)
            .clamp(0, 100)
            .toDouble();
      case AssessmentQuestionType.freeText:
        return null;
    }
  }

  static List<AssessmentChartPoint> chartData(AssessmentResult result) =>
      List<AssessmentChartPoint>.unmodifiable(
        result.dimensions.map((dimension) => AssessmentChartPoint(
              label: dimension.label,
              value: dimension.score,
              dimensionKey: dimension.key,
            )),
      );

  /// Adapts the current four-option quiz format to the shared engine.
  /// A question without an explicit option score remains reflective and unscored.
  static AssessmentResult evaluateLegacyChoices({
    required String assessmentId,
    required String title,
    required List<QuizQuestion> questions,
    required List<int> answers,
    Map<String, String> dimensionByQuestionId = const {},
    Map<String, Map<int, double>> optionScoresByQuestionId = const {},
    DateTime? completedAt,
  }) {
    if (questions.length != answers.length || questions.isEmpty) {
      throw ArgumentError('Every legacy question must have exactly one answer.');
    }
    final definition = AssessmentDefinition(
      id: assessmentId,
      title: title,
      questions: questions.map((question) {
        final dimension = dimensionByQuestionId[question.id];
        return AssessmentQuestionDefinition(
          id: question.id,
          type: AssessmentQuestionType.singleChoice,
          prompt: question.prompt,
          options: question.options,
          optionCount: question.options.length,
          dimensionWeights: dimension == null ? const {} : {dimension: 1},
          optionScores: optionScoresByQuestionId[question.id] ?? const {},
        );
      }).toList(growable: false),
      dimensionLabels: {
        for (final entry in dimensionByQuestionId.entries)
          entry.value: entry.value.replaceAll('_', ' '),
      },
    );
    final responses = List<AssessmentAnswer>.generate(
      answers.length,
      (index) => AssessmentAnswer(
        questionId: questions[index].id,
        selectedOptions: [answers[index]],
      ),
      growable: false,
    );
    return evaluate(definition, responses, completedAt: completedAt);
  }

  static AssessmentResult evaluateCompatibility({
    required String assessmentId,
    required String title,
    required List<QuizQuestion> questions,
    required List<int> answers,
    required List<int> otherAnswers,
    DateTime? completedAt,
  }) {
    if (questions.length != answers.length ||
        answers.length != otherAnswers.length ||
        questions.isEmpty ||
        otherAnswers.asMap().entries.any((entry) =>
            entry.value < 0 || entry.value >= questions[entry.key].options.length)) {
      throw ArgumentError('Both players must answer the same question set.');
    }
    final dimensions = {
      for (final question in questions) question.id: 'compatibility',
    };
    final scores = <String, Map<int, double>>{};
    for (var index = 0; index < questions.length; index++) {
      scores[questions[index].id] = {
        for (var option = 0; option < questions[index].options.length; option++)
          option: option == otherAnswers[index] ? 100 : 0,
      };
    }
    return evaluateLegacyChoices(
      assessmentId: assessmentId,
      title: title,
      questions: questions,
      answers: answers,
      dimensionByQuestionId: dimensions,
      optionScoresByQuestionId: scores,
      completedAt: completedAt,
    );
  }

  static double? compatibilityPercent(List<int> first, List<int> second) {
    if (first.isEmpty || first.length != second.length ||
        first.any((value) => value < 0 || value > 3) ||
        second.any((value) => value < 0 || value > 3)) {
      return null;
    }
    final matches = List<int>.generate(first.length, (index) => index)
        .where((index) => first[index] == second[index])
        .length;
    return matches / first.length * 100;
  }
}
