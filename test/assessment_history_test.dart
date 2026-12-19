import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';

void main() {
  test('history entries round-trip assessment metadata and dimension scores', () {
    final original = QuizHistoryEntry(
      id: 'entry-1',
      completedAt: DateTime.utc(2026, 12, 19, 12),
      answers: const [0, 1, 2],
      questionIds: const ['q1', 'q2', 'q3'],
      friendAnswers: const [0, 2, 2],
      assessmentId: 'friendship_match',
      assessmentTitle: 'Friendship match',
      overallScore: 66.6667,
      dimensionScores: const {'compatibility': 66.6667, 'communication': 75},
    );

    final restored = QuizHistoryEntry.fromJson(original.toJson());

    expect(restored, isNotNull);
    expect(restored!.assessmentId, original.assessmentId);
    expect(restored.assessmentTitle, original.assessmentTitle);
    expect(restored.overallScore, closeTo(original.overallScore!, 0.0001));
    expect(restored.dimensionScores['communication'], 75);
    expect(restored.matchPercent, 67);
  });

  test('legacy history entries remain readable without report metadata', () {
    final restored = QuizHistoryEntry.fromJson({
      'id': 'legacy-1',
      'completedAt': '2026-12-01T10:00:00.000Z',
      'answers': [1, 2],
      'questionIds': ['old-q1', 'old-q2'],
    });

    expect(restored, isNotNull);
    expect(restored!.assessmentId, isNull);
    expect(restored.overallScore, isNull);
    expect(restored.dimensionScores, isEmpty);
  });

  test('typed-only assessment entries persist without lossy integer answer conversion', () {
    final entry = QuizHistoryEntry(
      id: 'typed-1',
      completedAt: DateTime.utc(2026, 12, 19),
      answers: const [],
      questionIds: const ['multi', 'reflection'],
      assessmentId: 'mixed-format',
      assessmentTitle: 'Mixed format',
      assessmentReport: {
        'version': 1,
        'assessmentId': 'mixed-format',
        'assessmentTitle': 'Mixed format',
        'questionDefinitions': [
          {'id': 'multi', 'type': 'multipleChoice', 'prompt': 'Choose', 'options': ['A', 'B']},
          {'id': 'reflection', 'type': 'freeText', 'prompt': 'Explain', 'options': []},
        ],
        'answers': [
          {'questionId': 'multi', 'selectedOptions': [0, 1]},
          {'questionId': 'reflection', 'text': 'A written answer'},
        ],
      },
    );

    final restored = QuizHistoryEntry.fromJson(entry.toJson());

    expect(restored, isNotNull);
    expect(restored!.answers, isEmpty);
    expect(restored.questionIds, ['multi', 'reflection']);
    expect(restored.assessmentReport?['assessmentId'], 'mixed-format');
  });

  test('rejects corrupted report metadata instead of loading invalid scores', () {
    final restored = QuizHistoryEntry.fromJson({
      'id': 'bad-report',
      'completedAt': '2026-12-01T10:00:00.000Z',
      'answers': [1],
      'questionIds': ['q1'],
      'overallScore': 120,
      'dimensionScores': {'reasoning': -2},
    });

    expect(restored, isNull);
  });
}
