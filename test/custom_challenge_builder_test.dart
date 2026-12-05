import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/challenges/domain/custom_challenge_builder.dart';

void main() {
  group('CustomChallengeBuilder', () {
    test('builds a seven-question challenge from one theme', () {
      final questions = CustomChallengeBuilder.buildQuestions({'friendship'});
      expect(questions, isNotNull);
      expect(questions, hasLength(7));
      expect(questions!.map((question) => question.id).toSet(), hasLength(7));
    });

    test('builds a fourteen-question challenge from two themes', () {
      final questions = CustomChallengeBuilder.buildQuestions({'friendship', 'deep'});
      expect(questions, isNotNull);
      expect(questions, hasLength(14));
      expect(questions!.map((question) => question.id).toSet(), hasLength(14));
    });

    test('builds a twenty-eight-question challenge from four themes', () {
      final questions = CustomChallengeBuilder.buildQuestions({
        'friendship',
        'deep',
        'chaos',
        'social',
      });
      expect(questions, isNotNull);
      expect(questions, hasLength(28));
    });

    test('rejects unsupported pack counts and unknown themes', () {
      expect(CustomChallengeBuilder.buildQuestions({}), isNull);
      expect(CustomChallengeBuilder.buildQuestions({'friendship', 'deep', 'chaos'}), isNull);
      expect(CustomChallengeBuilder.buildQuestions({'unknown'}), isNull);
      expect(CustomChallengeBuilder.buildQuestions({'friendship', 'deep', 'chaos', 'social', 'lifestyle'}), isNull);
    });
  });
}
