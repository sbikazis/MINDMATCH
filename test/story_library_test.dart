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

  test('branched story graphs contain reachable alternate endings', () {
    for (final story in StoryLibrary.all) {
      final start = story.nodes[story.startNodeId];
      expect(start, isNotNull, reason: story.id);
      expect(start!.choices, hasLength(2), reason: story.id);
      final visited = <String>{};
      final pending = <String>[story.startNodeId];
      while (pending.isNotEmpty) {
        final id = pending.removeLast();
        if (!visited.add(id)) continue;
        final node = story.nodes[id];
        if (node == null) continue;
        for (final choice in node.choices) {
          if (story.endings.containsKey(choice.nextNodeId) ||
              story.nodes.containsKey(choice.nextNodeId)) {
            pending.add(choice.nextNodeId);
          }
        }
      }
      expect(
        story.endings.keys.where(visited.contains).toSet(),
        hasLength(2),
        reason: story.id,
      );
    }
  });
}
