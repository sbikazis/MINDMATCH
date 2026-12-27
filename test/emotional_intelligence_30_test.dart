import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/domain/models/emotional_intelligence_30.dart';

void main() {
  group('Emotional Intelligence 30', () {
    test('contains 30 unique questions across four balanced dimensions', () {
      expect(emotionalIntelligence30Questions, hasLength(30));
      expect(emotionalIntelligence30Questions.map((q) => q.id).toSet(), hasLength(30));
      expect(emotionalDimensions, hasLength(4));
      expect(emotionalIntelligence30Questions.where((q) => q.dimension == 'awareness'), hasLength(8));
      expect(emotionalIntelligence30Questions.where((q) => q.dimension == 'regulation'), hasLength(8));
      expect(emotionalIntelligence30Questions.where((q) => q.dimension == 'empathy'), hasLength(7));
      expect(emotionalIntelligence30Questions.where((q) => q.dimension == 'communication'), hasLength(7));
    });

    test('scores each dimension independently and returns an overall summary', () {
      final result = assessEmotionalIntelligence30(List<int>.filled(30, 2));
      expect(result.dimensionPercentages, {
        'awareness': 58,
        'regulation': 58,
        'empathy': 57,
        'communication': 62,
      });
      expect(result.overall, 59);
    });

    test('reverse-scored items move in the opposite direction', () {
      final allOften = assessEmotionalIntelligence30(List<int>.filled(30, 2));
      final reversed = List<int>.filled(30, 2);
      for (var i = 0; i < emotionalIntelligence30Questions.length; i++) {
        if (emotionalIntelligence30Questions[i].reverseScored) reversed[i] = 3;
      }
      final adjusted = assessEmotionalIntelligence30(reversed);
      expect(adjusted.dimensionPercentages['awareness'], lessThan(allOften.dimensionPercentages['awareness']!));
      expect(adjusted.dimensionPercentages['regulation'], lessThan(allOften.dimensionPercentages['regulation']!));
      expect(adjusted.dimensionPercentages['empathy'], lessThan(allOften.dimensionPercentages['empathy']!));
      expect(adjusted.dimensionPercentages['communication'], lessThan(allOften.dimensionPercentages['communication']!));
    });

    test('rejects incomplete and out-of-range responses', () {
      expect(() => assessEmotionalIntelligence30(List<int>.filled(29, 1)), throwsArgumentError);
      expect(() => assessEmotionalIntelligence30([...List<int>.filled(29, 1), 4]), throwsArgumentError);
    });
  });
}
