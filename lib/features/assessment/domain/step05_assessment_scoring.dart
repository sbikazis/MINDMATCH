import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';

class Step05AssessmentScore {
  const Step05AssessmentScore({
    required this.assessmentId,
    required this.dimensionScores,
    required this.overallScore,
  });

  final String assessmentId;
  final Map<String, double> dimensionScores;
  final double overallScore;
}

/// Scores the three STEP 05 assessments by their authored category dimensions.
/// Each response uses the four-point progression already presented by the
/// assessment: 0, 1, 2 or 3. Dimensions are averaged independently, then
/// equally weighted in the overall result.
Step05AssessmentScore scoreStep05Assessment({
  required String assessmentId,
  required List<QuizQuestion> questions,
  required List<int> answers,
}) {
  const supported = {
    'emotional_intelligence',
    'professional_interests',
    'philosophy',
  };
  if (!supported.contains(assessmentId)) {
    throw ArgumentError.value(assessmentId, 'assessmentId', 'Unsupported STEP 05 assessment.');
  }
  if (questions.isEmpty || questions.length != answers.length) {
    throw ArgumentError('Every STEP 05 question must have exactly one answer.');
  }

  final grouped = <String, List<int>>{};
  for (var index = 0; index < questions.length; index++) {
    final question = questions[index];
    final answer = answers[index];
    if (question.options.length != 4 || answer < 0 || answer >= question.options.length) {
      throw ArgumentError('Invalid four-option answer for ${question.id}.');
    }
    grouped.putIfAbsent(question.category, () => []).add(answer);
  }
  if (grouped.length != 5 || grouped.values.any((values) => values.isEmpty)) {
    throw ArgumentError('Each STEP 05 assessment must contain five scored dimensions.');
  }

  final scores = <String, double>{
    for (final entry in grouped.entries)
      entry.key: entry.value.reduce((a, b) => a + b) /
          (entry.value.length * 3) * 100,
  };
  final overall = scores.values.reduce((a, b) => a + b) / scores.length;
  return Step05AssessmentScore(
    assessmentId: assessmentId,
    dimensionScores: Map<String, double>.unmodifiable(scores),
    overallScore: overall,
  );
}
