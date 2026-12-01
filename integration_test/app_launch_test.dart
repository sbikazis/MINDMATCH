import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mindmatch/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('cold start reaches the MINDMATCH home screen', (tester) async {
    app.main();

    // Allow the first frame and delayed optional ad initialization to execute.
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 5));

    expect(find.text('MINDMATCH'), findsOneWidget);
    expect(find.text('START YOUR MINDMATCH'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
