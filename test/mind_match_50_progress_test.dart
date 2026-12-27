import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/data/mind_match_50_progress.dart';

void main() {
  test('progress JSON restores answer order and timestamp', () {
    final now = DateTime.utc(2026, 12, 27);
    final value = MindMatch50Progress(answers: [0, 2, 1], updatedAt: now);
    final restored = MindMatch50Progress.fromJson(value.toJson());
    expect(restored?.answers, [0, 2, 1]);
    expect(restored?.updatedAt, now);
  });

  test('friend challenge progress preserves the incoming answer set and mode', () {
    final value = MindMatch50Progress(
      answers: [1, 2],
      updatedAt: DateTime.utc(2026, 12, 27),
      mode: 'join',
      otherAnswers: List<int>.filled(50, 3),
    );
    final restored = MindMatch50Progress.fromJson(value.toJson());
    expect(restored?.mode, 'join');
    expect(restored?.otherAnswers, List<int>.filled(50, 3));
  });

  test('progress rejects invalid versions, answer values and oversized drafts', () {
    expect(MindMatch50Progress.fromJson({'version': 2, 'answers': [], 'updatedAt': '2026-12-27'}), isNull);
    expect(MindMatch50Progress.fromJson({'version': 1, 'answers': [4], 'updatedAt': '2026-12-27'}), isNull);
    expect(MindMatch50Progress.fromJson({'version': 1, 'answers': List<int>.filled(51, 0), 'updatedAt': '2026-12-27'}), isNull);
  });
}
