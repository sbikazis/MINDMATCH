import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/stories/presentation/story_paths_screen.dart';

void main() {
  testWidgets('story choices lead to distinct endings and award progress once', (tester) async {
    const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProvider, (call) async => Directory.systemTemp.path);
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProvider, null));
    await MindMatchJourney.instance.reset();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      home: StoryPathsScreen(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inspect the envelope'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Board the train'));
    await tester.pumpAndSettle();
    expect(find.text('A NEW BEGINNING'), findsOneWidget);
    await tester.tap(find.text('SAVE THIS ENDING'));
    await tester.pumpAndSettle();

    expect(MindMatchJourney.instance.snapshot.value.totalXp, 30);
    await tester.tap(find.text('EXPLORE ANOTHER PATH'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speak to the conductor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stay and help'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SAVE THIS ENDING'));
    await tester.pumpAndSettle();

    expect(find.text('THE MOMENT THAT MATTERED'), findsOneWidget);
    expect(MindMatchJourney.instance.snapshot.value.totalXp, 40);
    expect(MindMatchJourney.instance.snapshot.value.completedEventIds
        .where((id) => id.startsWith('story:last-train:')).length, 2);
  });
}
