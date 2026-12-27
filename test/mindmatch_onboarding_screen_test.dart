import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/onboarding/presentation/mindmatch_onboarding_screen.dart';

void main() {
  testWidgets('onboarding requires a display name before entering', (tester) async {
    var completed = false;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      home: MindMatchOnboardingScreen(onComplete: () => completed = true),
    ));

    final enter = find.text('ENTER MINDMATCH');
    expect(enter, findsOneWidget);
    var button = tester.widget<FilledButton>(find.ancestor(of: enter, matching: find.byType(FilledButton)));
    expect(button.onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'Mira');
    await tester.pump();
    button = tester.widget<FilledButton>(find.ancestor(of: enter, matching: find.byType(FilledButton)));
    expect(button.onPressed, isNotNull);
    expect(completed, isFalse);
  });
}
