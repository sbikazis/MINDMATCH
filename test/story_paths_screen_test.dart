import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/stories/presentation/story_paths_screen.dart';

void main() {
  testWidgets('three real choices determine an ending and journey progress', (tester) async {
    MindMatchJourney.disablePersistenceForTesting = true;
    addTearDown(() {
      MindMatchJourney.disablePersistenceForTesting = false;
      MindMatchJourney.directoryProviderOverride = null;
    });
    await MindMatchJourney.instance.reset();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(locale: Locale('en'), home: StoryPathsScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin the story'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inspect the envelope'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Board the train'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Help the traveller'));
    await tester.pumpAndSettle();

    expect(find.text('YOUR STORY ENDING'), findsOneWidget);
    expect(find.text('DECISION REFLECTION'), findsOneWidget);
    expect(find.text('Empathy'), findsOneWidget);
    expect(MindMatchJourney.instance.snapshot.value.totalXp, 30);
    expect(MindMatchJourney.instance.snapshot.value.completedEventIds,
      contains('story:last_train_v2:ending_help'));
  });
}
