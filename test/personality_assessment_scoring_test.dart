import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_catalog.dart';

void main() {
  group('personality pattern scoring', () {
    test('all first-side preferences produce ESTJ with clear dimension scores', () {
      final result = assessPersonalityLab('personality', List.filled(16, 0));

      expect(result.typeCode, 'ESTJ');
      expect(result.dimensions, hasLength(4));
      expect(result.dimensions.map((dimension) => dimension.preferredPercent),
          everyElement(100));
      expect(result.dimensions.map((dimension) => dimension.preferredCode),
          ['E', 'S', 'T', 'J']);
    });

    test('all second-side preferences produce INFP', () {
      final result = assessPersonalityLab('personality', List.filled(16, 3));

      expect(result.typeCode, 'INFP');
      expect(result.dimensions.map((dimension) => dimension.preferredPercent),
          everyElement(100));
    });

    test('one answer cannot decide a dimension by itself', () {
      final result = assessPersonalityLab(
        'personality',
        [0, 3, 0, 3, 0, 3, 0, 3, 0, 3, 0, 3, 0, 3, 0, 3],
      );

      expect(result.typeCode, 'ESTJ');
      expect(result.dimensions.map((dimension) => dimension.preferredPercent),
          everyElement(50));
    });

    test('rejects incomplete or out-of-range answers', () {
      expect(
        () => assessPersonalityLab('personality', List.filled(15, 0)),
        throwsArgumentError,
      );
      expect(
        () => assessPersonalityLab('personality', [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4]),
        throwsArgumentError,
      );
    });
  });
}
