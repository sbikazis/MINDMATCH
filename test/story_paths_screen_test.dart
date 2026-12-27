import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/stories/data/story_progress_store.dart';
import 'package:mindmatch/features/stories/presentation/story_paths_screen.dart';

void main() {
  testWidgets('story library opens a path and resumes the saved decision', (tester) async {
    StoryProgressStore.disablePersistenceForTesting = true;
    MindMatchJourney.disablePersistenceForTesting = true;
    addTearDown(() {
      StoryProgressStore.disablePersistenceForTesting = false;
      StoryProgressStore.directoryProviderOverride = null;
      MindMatchJourney.disablePersistenceForTesting = false;
      MindMatchJourney.directoryProviderOverride = null;
    });
    await StoryProgressStore.instance.reset();
    await MindMatchJourney.instance.reset();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      home: StoryPathsScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('The Last Train'), findsOneWidget);
    expect(find.text('The Mapmaker’s Promise'), findsOneWidget);
    await tester.tap(find.text('The Last Train'));
    await tester.pumpAndSettle();
    expect(find.text('DECISION 1 OF 20'), findsOneWidget);

    await tester.tap(find.text('Investigate the clue'));
    await tester.pumpAndSettle();
    expect(find.text('A detail out of place'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to stories'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('The Last Train'));
    await tester.pumpAndSettle();
    expect(find.text('DECISION 2 OF 20'), findsOneWidget);
    expect(find.textContaining('Because you followed the evidence'), findsOneWidget);
  });
}
