import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';

void main() {
  group('MindJourneySnapshot', () {
    test('maps XP to the documented progression names', () {
      expect(MindJourneySnapshot().levelId, 'curious_mind');
      expect(MindJourneySnapshot(totalXp: 100).levelId, 'mind_explorer');
      expect(MindJourneySnapshot(totalXp: 300).levelId, 'perspective_seeker');
      expect(MindJourneySnapshot(totalXp: 650).levelId, 'deep_thinker');
      expect(MindJourneySnapshot(totalXp: 1200).levelId, 'mind_master');
    });

    test('round trips local progress and ignores unknown themes', () {
      final original = MindJourneySnapshot(
        totalXp: 80,
        completedEventIds: {'daily:2026-12-16'},
        discoveredQuestionIds: {'hobby_learning'},
        discoveredThemes: {MindTheme.curiosity},
      );
      final restored = MindJourneySnapshot.fromJson(original.toJson());
      expect(restored.totalXp, 80);
      expect(restored.completedEventIds, original.completedEventIds);
      expect(restored.discoveredQuestionIds, original.discoveredQuestionIds);
      expect(restored.discoveredThemes, original.discoveredThemes);
    });

    test('covers every current quiz and personality-lab question ID', () {
      final catalogIds = {
        ...mindMatchQuestions.map((question) => question.id),
        ...personalityLabQuestions.map((question) => question.id),
      };
      expect(mindThemeByQuestionId.keys, containsAll(catalogIds));
      expect(catalogIds, hasLength(168));
    });

    test('does not infer themes from untagged questions', () {
      expect(mindThemeByQuestionId['unknown_question'], isNull);
    });
  });

  group('MindJourneyActivityXp', () {
    test('uses the blueprint activity values', () {
      expect(MindJourneyActivity.dailyMoment.xp, 20);
      expect(MindJourneyActivity.story.xp, 30);
      expect(MindJourneyActivity.mindDuel.xp, 40);
      expect(MindJourneyActivity.newPassportTheme.xp, 20);
      expect(MindJourneyActivity.alternateStoryEnding.xp, 10);
    });
  });
}
