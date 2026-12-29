import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/presentation/pages/mind_match_50_screen.dart';

void main() {
  testWidgets('Mind Compatibility opens a 50-question solo and invitation hub', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      home: MindMatch50Screen(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('MIND COMPATIBILITY'), findsOneWidget);
    expect(find.text('Play solo'), findsOneWidget);
    expect(find.text('Create an invitation'), findsOneWidget);
    expect(find.text('Join with a code'), findsOneWidget);
    expect(find.textContaining('Live two-device synchronization'), findsOneWidget);

    await tester.tap(find.text('Play solo'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 50'), findsOneWidget);
    expect(find.text('A friend has had a difficult week. What feels most natural?'), findsOneWidget);
  });
}
