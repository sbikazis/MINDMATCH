import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/home/presentation/pages/home_screen.dart';

void main() {
  testWidgets('home presents only the six major experiences', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      home: HomeScreen(),
    ));

    expect(find.text('Mind Compatibility'), findsOneWidget);
    expect(find.text('Mind Paths'), findsOneWidget);
    expect(find.text('Personality Lab'), findsOneWidget);
    expect(find.text('Emotional Intelligence'), findsOneWidget);
    expect(find.text('Career Inclinations'), findsOneWidget);
    expect(find.text('Philosophical Type'), findsOneWidget);

    expect(find.text('Quick Mix'), findsNothing);
    expect(find.text('MIND JOURNEY'), findsNothing);
    expect(find.text('Daily Discovery'), findsNothing);
  });
}
