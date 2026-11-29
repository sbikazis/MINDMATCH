import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mindmatch/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android cold start renders the MINDMATCH home screen', (tester) async {
    app.main();

    // Allow the native Flutter view and the first application frame to render.
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('MINDMATCH'), findsOneWidget);
    expect(find.textContaining('How well'), findsWidgets);
  });
}
