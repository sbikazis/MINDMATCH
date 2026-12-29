import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/domain/models/career_interest_30.dart';

void main() {
  group('Career Interest 30', () {
    test('contains 30 unique questions balanced across six RIASEC areas', () {
      expect(careerInterest30Questions, hasLength(30));
      expect(careerInterest30Questions.map((q) => q.id).toSet(), hasLength(30));
      expect(careerInterestDimensions, hasLength(6));
      for (final dimension in careerInterestDimensions) {
        expect(careerInterest30Questions.where((q) => q.dimension == dimension.id), hasLength(5));
        expect(dimension.fields, isNotEmpty);
        expect(dimension.roles, isNotEmpty);
        expect(dimension.learning, isNotEmpty);
      }
    });

    test('scores all six interest areas independently', () {
      final result = assessCareerInterests30(List<int>.filled(30, 2));
      expect(result.dimensionPercentages.keys, hasLength(6));
      expect(result.dimensionPercentages.values, everyElement(67));
      expect(result.topThree, hasLength(3));
    });

    test('ranks the dimensions by response strength', () {
      final answers = <int>[];
      for (final question in careerInterest30Questions) {
        answers.add(question.dimension == 'artistic' ? 3 : question.dimension == 'social' ? 2 : 0);
      }
      final result = assessCareerInterests30(answers);
      expect(result.topThree.first, 'artistic');
      expect(result.topThree[1], 'social');
    });

    test('rejects incomplete and out-of-range responses', () {
      expect(() => assessCareerInterests30(List<int>.filled(29, 1)), throwsArgumentError);
      expect(() => assessCareerInterests30([...List<int>.filled(29, 1), 4]), throwsArgumentError);
    });
  });
}
