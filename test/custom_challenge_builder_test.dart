import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/challenges/domain/custom_challenge_builder.dart';

void main() {
  group('CustomChallengeBuilder', () {
    test('builds a seven-question challenge from one standard theme', () {
      final questions = CustomChallengeBuilder.buildQuestions({'deep'});
      expect(questions, isNotNull);
      expect(questions, hasLength(7));
      expect(questions!.map((question) => question.id).toSet(), hasLength(7));
    });

    test('builds a fourteen-question challenge from the dedicated friendship pack', () {
      final questions = CustomChallengeBuilder.buildQuestions({'friendship'});
      expect(questions, isNotNull);
      expect(questions, hasLength(14));
      expect(questions!.first.id, 'df_meaning');
    });

    test('builds a fourteen-question challenge from two standard themes', () {
      final questions = CustomChallengeBuilder.buildQuestions({'deep', 'chaos'});
      expect(questions, isNotNull);
      expect(questions, hasLength(14));
      expect(questions!.map((question) => question.id).toSet(), hasLength(14));
    });

    test('builds a twenty-eight-question challenge from four standard themes', () {
      final questions = CustomChallengeBuilder.buildQuestions({
        'deep',
        'chaos',
        'social',
        'lifestyle',
      });
      expect(questions, isNotNull);
      expect(questions, hasLength(28));
    });

    test('every two-theme and four-theme combination is a valid MM1 size', () {
      const ids = [
        'deep', 'chaos', 'social', 'lifestyle',
        'ambition', 'imagination', 'connection', 'teamwork',
      ];
      for (var a = 0; a < ids.length; a++) {
        for (var b = a + 1; b < ids.length; b++) {
          expect(
            CustomChallengeBuilder.buildQuestions({ids[a], ids[b]}),
            hasLength(14),
            reason: 'pair $a/$b',
          );
        }
      }
      for (var a = 0; a < ids.length; a++) {
        for (var b = a + 1; b < ids.length; b++) {
          for (var c = b + 1; c < ids.length; c++) {
            for (var d = c + 1; d < ids.length; d++) {
              expect(
                CustomChallengeBuilder.buildQuestions({ids[a], ids[b], ids[c], ids[d]}),
                hasLength(28),
                reason: 'combination $a/$b/$c/$d',
              );
            }
          }
        }
      }
    });

    test('rejects unsupported pack counts and unknown themes', () {
      expect(CustomChallengeBuilder.buildQuestions({}), isNull);
      expect(CustomChallengeBuilder.buildQuestions({'deep', 'chaos', 'social'}), isNull);
      expect(CustomChallengeBuilder.buildQuestions({'friendship', 'deep', 'chaos'}), isNull);
      expect(CustomChallengeBuilder.buildQuestions({'unknown'}), isNull);
      expect(CustomChallengeBuilder.buildQuestions({'friendship', 'deep', 'chaos', 'social', 'lifestyle'}), isNull);
    });
  });
}
