import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/mystery/domain/mind_mystery.dart';

void main() {
  test('daily mystery is stable for a calendar day', () {
    final first = mindMysteryFor(DateTime(2026, 12, 27, 8));
    final later = mindMysteryFor(DateTime(2026, 12, 27, 22));
    expect(first.id, later.id);
  });

  test('daily mystery rotates through the authored puzzle library', () {
    final ids = <String>{
      for (var day = 0; day < mindMysteryPuzzles.length; day++)
        mindMysteryFor(DateTime(2025, 1, 1).add(Duration(days: day))).id,
    };
    expect(ids, hasLength(mindMysteryPuzzles.length));
  });

  test('every puzzle has four options and a valid answer', () {
    for (final puzzle in mindMysteryPuzzles) {
      expect(puzzle.options, hasLength(4), reason: puzzle.id);
      expect(puzzle.answerIndex, inInclusiveRange(0, 3), reason: puzzle.id);
      expect(puzzle.title.en, isNotEmpty, reason: puzzle.id);
      expect(puzzle.prompt.ar, isNotEmpty, reason: puzzle.id);
      expect(puzzle.explanation.fr, isNotEmpty, reason: puzzle.id);
    }
  });
}
