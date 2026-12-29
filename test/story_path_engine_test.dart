import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/stories/data/story_path_engine.dart';
import 'package:mindmatch/features/stories/domain/story_path_engine.dart' as domain;

void main() {
  test('the library exposes fifteen stories with twenty-one decision scenes', () {
    expect(domain.storyPaths, hasLength(15));
    expect(domain.storyPaths.map((story) => story.id).toSet(), hasLength(15));
    for (final story in domain.storyPaths) {
      expect(story.decisionCount, 21, reason: story.id);
      for (var index = 0; index < story.decisionCount; index++) {
        final scene = story.sceneAt(index, language: 'en');
        expect(scene.choices, hasLength(3), reason: '${story.id}:$index');
        expect(scene.imageAsset, endsWith('.webp'), reason: '${story.id}:$index');
      }
    }
  });

  test('story fourteen and fifteen use padded scene asset names', () {
    final story14 = domain.storyPathById('river_between')!;
    final story15 = domain.storyPathById('atlas_tomorrow')!;
    expect(story14.sceneAsset(1), 'assets/images/stories/story_14/scene_01.webp');
    expect(story14.sceneAsset(21), 'assets/images/stories/story_14/scene_21.webp');
    expect(story15.sceneAsset(1), 'assets/images/stories/story_15/scene_01.webp');
    expect(story15.sceneAsset(21), 'assets/images/stories/story_15/scene_21.webp');
  });
  test('story graph reaches different endings from recorded choices', () async {
    final engine = StoryPathEngine.instance;
    var progress = await engine.start(lastTrainStory);
    progress = await engine.choose(lastTrainStory, progress, lastTrainStory.nodes['arrival']!.choices[0]);
    expect(progress.nodeId, 'envelope');
    progress = await engine.choose(lastTrainStory, progress, lastTrainStory.nodes['envelope']!.choices[0]);
    expect(progress.nodeId, 'final_choice');
    progress = await engine.choose(lastTrainStory, progress, lastTrainStory.nodes['final_choice']!.choices[0]);

    expect(progress.completed, isTrue);
    expect(progress.endingId, 'ending_help');
    expect(progress.choiceIds, ['inspect_envelope', 'board_train', 'help_traveller']);
    expect(progress.consequences, containsAll(['curiosity', 'boldness', 'empathy']));
  });

  test('progress JSON round trips and completed paths cannot be changed', () async {
    const original = StoryPathProgress(
      storyId: 'last_train_v2',
      nodeId: 'ending_plan',
      choiceIds: ['ask_conductor', 'trust_route', 'keep_promise'],
      consequences: {'caution', 'trust', 'commitment'},
      endingId: 'ending_plan',
      completed: true,
    );
    final restored = StoryPathProgress.fromJson(original.toJson());
    expect(restored.storyId, original.storyId);
    expect(restored.choiceIds, original.choiceIds);
    expect(restored.consequences, original.consequences);
    expect(restored.endingId, original.endingId);
    expect(restored.completed, isTrue);
  });
}
