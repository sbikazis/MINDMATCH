import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/home/presentation/pages/home_screen.dart';

void main() {
  testWidgets('home hero starts the full fourteen-question friendship match', (tester) async {
    await tester.pumpWidget(const MaterialApp(locale: Locale('en'), home: HomeScreen()));

    expect(find.text('MINDMATCH'), findsOneWidget);
    expect(find.text('START YOUR MINDMATCH'), findsOneWidget);
    
    await tester.tap(find.text('START YOUR MINDMATCH'));
    await tester.pumpAndSettle();

    expect(find.text('1 / 14'), findsOneWidget);
  });
  testWidgets('home daily moment opens the story introduction', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(locale: Locale('en'), home: HomeScreen()));

    await tester.scrollUntilVisible(
      find.text('ENTER TODAY’S MOMENT'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ENTER TODAY’S MOMENT'));
    await tester.pumpAndSettle();

    expect(find.text('TODAY’S STORY'), findsOneWidget);
    expect(find.text('ENTER THE MOMENT'), findsOneWidget);
  });

}
