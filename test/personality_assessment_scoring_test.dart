import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_catalog.dart';

void main() {
  group('personality pattern scoring', () {
    test('all first-side preferences produce ESTJ with clear dimension scores', () {
      final result = assessPersonalityLab('personality', List.filled(80, 0));

      expect(result.typeCode, 'ESTJ');
      expect(result.dimensions, hasLength(4));
      expect(result.facets, hasLength(8));
      expect(result.facets.map((facet) => facet.key).toSet(), hasLength(8));
      expect(result.dimensions.map((dimension) => dimension.preferredPercent),
          everyElement(100));
      expect(result.dimensions.map((dimension) => dimension.preferredCode),
          ['E', 'S', 'T', 'J']);
    });

    test('all second-side preferences produce INFP', () {
      final result = assessPersonalityLab('personality', List.filled(80, 3));

      expect(result.typeCode, 'INFP');
      expect(result.dimensions.map((dimension) => dimension.preferredPercent),
          everyElement(100));
    });

    test('facet results also retain ten-question group scores', () {\n      final result = assessPersonalityLab('personality', List.filled(80, 0));\n      expect(result.facets, hasLength(8));\n      expect(result.facets.map((facet) => facet.preferredPercent), everyElement(100));\n    });\n\n    test('one answer cannot decide a dimension by itself', () {
      final result = assessPersonalityLab(
        'personality',
        List<int>.generate(80, (index) => index.isEven ? 0 : 3),
      );

      expect(result.typeCode, 'ESTJ');
      expect(result.dimensions.map((dimension) => dimension.preferredPercent),
          everyElement(50));
    });

    test('rejects incomplete or out-of-range answers', () {
      expect(
        () => assessPersonalityLab('personality', List.filled(79, 0)),
        throwsArgumentError,
      );
      expect(
        () => assessPersonalityLab('personality', [...List<int>.filled(79, 0), 4]),
        throwsArgumentError,
      );
    });
  });
}
