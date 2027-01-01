import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_80.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_80_localizations.dart';

void main() {
  group('Personality Lab 80', () {
    test('contains exactly 80 unique questions across eight balanced dimensions', () {
      expect(personalityLab80Questions, hasLength(80));
      expect(personalityLab80Questions.map((q) => q.id).toSet(), hasLength(80));
      expect(personalityLabDimensions, hasLength(8));
      for (final dimension in personalityLabDimensions) {
        expect(personalityLab80Questions.where((q) => q.dimension == dimension.id), hasLength(10));
      }
      expect(personalityArchetypes, hasLength(20));
      expect(personalityArchetypes.map((p) => p.id).toSet(), hasLength(20));
    });

    test('has complete Arabic and French copy for every question and archetype', () {
      for (final dimension in personalityLabDimensions) {
        expect(personalityLabPromptTranslations[dimension.id], hasLength(10));
        expect(personalityLabDimensionTranslations[dimension.id], hasLength(2));
      }
      for (final profile in personalityArchetypes) {
        expect(personalityLabArchetypeTranslations[profile.id], hasLength(8));
      }
      expect(personalityLabArchetypeTranslations.keys.toSet(),
          containsAll(personalityArchetypes.map((profile) => profile.id)));
      expect(personalityLabBigFiveNotes.keys.toSet(),
          containsAll(personalityLabDimensions.map((dimension) => dimension.id)));
    });

    test('returns eight percentage dimensions and a named profile', () {
      final result = assessPersonalityLab80(List.filled(80, 2));
      expect(result.dimensionPercentages.keys, hasLength(8));
      expect(result.dimensionPercentages.values, everyElement(63));
      expect(result.archetype.name, isNotEmpty);
      expect(result.secondaryArchetype.id, isNot(result.archetype.id));
    });

    test('reverse-scored items are included in the dimension calculation', () {
      final balanced = List<int>.filled(80, 1);
      final result = assessPersonalityLab80(balanced);
      expect(result.dimensionPercentages.values, everyElement(37));
    });

    test('reverse-keyed items contribute in the opposite direction', () {
      final allAgree = assessPersonalityLab80(List<int>.filled(80, 3));
      expect(allAgree.dimensionPercentages.values, everyElement(90));
      final reverseDisagree = List<int>.filled(80, 3);
      for (var dimensionIndex = 0; dimensionIndex < 8; dimensionIndex++) {
        reverseDisagree[dimensionIndex * 10 + 8] = 0;
      }
      final corrected = assessPersonalityLab80(reverseDisagree);
      expect(corrected.dimensionPercentages.values, everyElement(100));
    });

    test('rejects incomplete and out-of-range answer sets', () {
      expect(() => assessPersonalityLab80(List.filled(79, 1)), throwsArgumentError);
      expect(() => assessPersonalityLab80([...List<int>.filled(79, 1), 4]), throwsArgumentError);
    });
  });
}
