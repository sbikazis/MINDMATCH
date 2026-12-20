import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/stories/presentation/story_paths_screen.dart';

void main() {
  testWidgets('a library story can reach its ending after 21 decisions', (tester) async {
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
    await tester.tap(find.textContaining('The City That Forgot Tomorrow'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin this story'));
    await tester.pumpAndSettle();

    for (var i = 0; i < 20; i++) {
      await tester.tap(find.text('Listen and gather perspectives'));
      await tester.pumpAndSettle();
    }
    expect(find.text('21/21'), findsOneWidget);
    await tester.tap(find.text('Protect what matters most'));
    await tester.pumpAndSettle();

    expect(find.text('YOUR ENDING'), findsOneWidget);
    expect(find.text('STORY-SPECIFIC REPORT'), findsOneWidget);
    expect(MindMatchJourney.instance.snapshot.value.completedEventIds,
      contains('story:story_01:ending_reflect'));
  });
}
