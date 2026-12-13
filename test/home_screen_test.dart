import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/home/presentation/pages/home_screen.dart';

void main() {
  testWidgets('home hero starts the full fourteen-question friendship match', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.text('MINDMATCH'), findsOneWidget);
    expect(find.text('START YOUR MINDMATCH'), findsOneWidget);
    expect(find.text('TODAY’S MIND QUEST'), findsOneWidget);

    await tester.tap(find.text('START YOUR MINDMATCH'));
    await tester.pumpAndSettle();

    expect(find.text('1 / 14'), findsOneWidget);
  });
}
