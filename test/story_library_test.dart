import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/stories/data/story_library.dart';

void main() {
  test('library contains fifteen distinct stories with at least 21 moments each', () {
    expect(StoryLibrary.all, hasLength(15));
    expect(StoryLibrary.all.map((story) => story.id).toSet(), hasLength(15));
    for (final story in StoryLibrary.all) {
      expect(story.nodes.length, greaterThanOrEqualTo(21), reason: story.id);
      expect(story.characters, hasLength(2), reason: story.id);
      expect(story.illustrationPrompts, hasLength(21), reason: story.id);
      expect(story.endings, hasLength(2), reason: story.id);
      expect(story.nodes.values.every((node) => node.dialogue.en.isNotEmpty), isTrue, reason: story.id);
      expect(story.reportFocus, isNotEmpty, reason: story.id);
      expect(story.nodes.values.every((node) => node.choices.length == 2), isTrue);
      expect(story.nodes.values.every((node) => node.body.en.isNotEmpty), isTrue);
    }
  });
}
