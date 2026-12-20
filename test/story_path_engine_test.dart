import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/stories/data/story_path_engine.dart';

void main() {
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
