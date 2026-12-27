import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/onboarding/presentation/mindmatch_onboarding_screen.dart';

void main() {
  testWidgets('onboarding requires a display name before entering', (tester) async {
    // Keep the complete onboarding form in the initial viewport. ListView
    // lazily builds children, so a short default test viewport can omit the
    // submit button from the widget tree until it is scrolled into view.
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    var completed = false;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      home: MindMatchOnboardingScreen(onComplete: () => completed = true),
    ));
    await tester.pump();

    final enter = find.text('ENTER MINDMATCH');
    final buttonFinder = find.ancestor(
      of: enter,
      matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
    );
    expect(enter, findsOneWidget);
    expect(tester.widget<ButtonStyleButton>(buttonFinder).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'Mira');
    await tester.pump();
    expect(tester.widget<ButtonStyleButton>(buttonFinder).onPressed, isNotNull);
    expect(completed, isFalse);
  });
}
