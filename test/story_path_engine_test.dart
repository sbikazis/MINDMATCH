import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/stories/domain/story_path_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every story cover and its opening and ending artwork are bundled', () async {
    for (final story in storyPaths) {
      await rootBundle.load(story.coverAsset);
      await rootBundle.load(story.sceneAsset(1));
      await rootBundle.load(story.sceneAsset(21));
    }
  });

  test('the story library contains fifteen complete twenty-decision paths', () {
    expect(storyPaths, hasLength(15));
    for (final story in storyPaths) {
      expect(story.decisionCount, 20, reason: story.id);
      expect(story.coverAsset, contains('/cover.webp'));
      expect(story.sceneAsset(21), contains('scene_'));
      for (var index = 0; index < story.decisionCount; index++) {
        final scene = story.sceneAt(index, language: 'en');
        expect(scene.choices, hasLength(3), reason: '${story.id} scene ${index}');
        expect(scene.imageAsset, contains('scene_'));
        expect(scene.narrative, isNotEmpty);
      }
    }
  });

  test('a decision changes the next scene narrative and its ending evidence', () {
    final story = storyPaths.first;
    final firstScene = story.sceneAt(0, language: 'en');
    final curiosityChoice = firstScene.choices.firstWhere((choice) => choice.signal == StorySignal.curiosity);
    final careChoice = firstScene.choices.firstWhere((choice) => choice.signal == StorySignal.care);

    final curiousProgress = const StoryPathProgress(inProgress: true).choose(firstScene, curiosityChoice);
    final caringProgress = const StoryPathProgress(inProgress: true).choose(firstScene, careChoice);
    final curiousNext = story.sceneAt(1, language: 'en', previousSignal: curiousProgress.lastSignal);
    final caringNext = story.sceneAt(1, language: 'en', previousSignal: caringProgress.lastSignal);

    expect(curiousNext.narrative, isNot(caringNext.narrative));
    expect(curiousNext.narrative, contains('Because you followed the evidence'));
    expect(caringNext.narrative, contains('The trust you protected'));
  });

  test('twenty actual choices produce a grounded report and three-way evidence', () {
    final story = storyPaths.first;
    var progress = const StoryPathProgress(inProgress: true);
    for (var index = 0; index < story.decisionCount; index++) {
      final scene = story.sceneAt(
        progress.sceneIndex,
        language: 'en',
        previousSignal: progress.lastSignal,
      );
      final signal = index < 12
          ? StorySignal.curiosity
          : index < 17
              ? StorySignal.courage
              : StorySignal.care;
      final choice = scene.choices.firstWhere((item) => item.signal == signal);
      progress = progress.choose(scene, choice);
    }

    expect(progress.inProgress, isFalse);
    expect(progress.sceneIndex, 20);
    expect(progress.decisions, hasLength(20));
    final report = story.report(progress, language: 'en');
    expect(report.dominantSignal, StorySignal.curiosity);
    expect(report.scores[StorySignal.curiosity], 12);
    expect(report.endingId, 'curiosity');
    expect(report.endingNarrative, contains('the train with no listed destination'));
    expect(report.evidence, hasLength(4));
    expect(report.totalDecisions, 20);
  });

  test('progress survives JSON round trips and preserves discovered endings on replay', () {
    final story = storyPaths.first;
    var progress = const StoryPathProgress(inProgress: true);
    for (var index = 0; index < 4; index++) {
      final scene = story.sceneAt(progress.sceneIndex, language: 'en', previousSignal: progress.lastSignal);
      progress = progress.choose(scene, scene.choices[index % scene.choices.length]);
    }
    final completed = progress.discoverEnding('curiosity');
    final decoded = decodeStoryProgress(encodeStoryProgress({story.id: completed}));
    final restored = decoded[story.id]!;

    expect(restored.sceneIndex, 4);
    expect(restored.decisions, hasLength(4));
    expect(restored.inProgress, isFalse);
    expect(restored.discoveredEndingIds, contains('curiosity'));
    expect(restored.startAgain().sceneIndex, 0);
    expect(restored.startAgain().inProgress, isTrue);
    expect(restored.startAgain().discoveredEndingIds, contains('curiosity'));
  });
}
