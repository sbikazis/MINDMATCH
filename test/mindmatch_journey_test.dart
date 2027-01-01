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

    test('unlocks achievements only from their real progress thresholds', () {
      final empty = MindJourneySnapshot();
      expect(empty.unlockedAchievementIds, isEmpty);

      final first = MindJourneySnapshot(completedEventIds: {'story:one'});
      expect(first.unlockedAchievementIds, contains('first_discovery'));
      expect(first.unlockedAchievementIds, isNot(contains('ten_milestones')));

      final explorer = MindJourneySnapshot(
        completedEventIds: Set<String>.from(List.generate(10, (i) => 'event:$i')),
        discoveredQuestionIds: Set<String>.from(List.generate(10, (i) => 'question_$i')),
        discoveredThemes: {MindTheme.curiosity, MindTheme.logic, MindTheme.empathy},
      );
      expect(explorer.unlockedAchievementIds, containsAll([
        'first_discovery', 'ten_milestones', 'curious_explorer', 'three_horizons',
      ]));
      expect(explorer.unlockedAchievementIds, isNot(contains('complete_constellation')));

      final complete = MindJourneySnapshot(
        discoveredThemes: MindTheme.values.toSet(),
      );
      expect(complete.unlockedAchievementIds, contains('complete_constellation'));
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
      expect(mindThemeByQuestionId.keys.toSet(), unorderedEquals(catalogIds));
      expect(
        mindThemeByQuestionId.values.expand((themes) => themes).toSet(),
        unorderedEquals(MindTheme.values.toSet()),
      );
      expect(
        mindThemeByQuestionId.values.every((themes) => themes.isNotEmpty),
        isTrue,
      );
    });

    test('does not infer themes from untagged questions', () {
      expect(mindThemeByQuestionId['unknown_question'], isNull);
    });
  });

  group('MindMatchJourney completion', () {
    test('discovers a theme from two distinct questions and prevents replay XP', () async {
      MindMatchJourney.disablePersistenceForTesting = true;
      addTearDown(() => MindMatchJourney.disablePersistenceForTesting = false);
      await MindMatchJourney.instance.reset();

      final first = await MindMatchJourney.instance.complete(
        eventId: 'passport-test:first',
        activity: MindJourneyActivity.dailyMoment,
        questionIds: const ['hobby_learning', 'hobby_collect'],
      );
      expect(first, isTrue);
      expect(MindMatchJourney.instance.snapshot.value.discoveredThemes,
          contains(MindTheme.curiosity));
      expect(MindMatchJourney.instance.snapshot.value.totalXp, 40);

      final replay = await MindMatchJourney.instance.complete(
        eventId: 'passport-test:first',
        activity: MindJourneyActivity.dailyMoment,
        questionIds: const ['read_genre', 'read_question'],
      );
      expect(replay, isFalse);
      expect(MindMatchJourney.instance.snapshot.value.totalXp, 40);
    });
  });

  group('MindJourneyActivityXp', () {
    test('uses the blueprint activity values', () {
      expect(MindJourneyActivity.dailyMoment.xp, 20);
      expect(MindJourneyActivity.story.xp, 30);
      expect(MindJourneyActivity.mindDuel.xp, 40);
      expect(MindJourneyActivity.newPassportTheme.xp, 20);
      expect(MindJourneyActivity.alternateStoryEnding.xp, 10);
      expect(MindJourneyActivity.questionExploration.xp, 0);
    });
  });
}
