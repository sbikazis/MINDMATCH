import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/app/app_locale.dart';
import 'package:mindmatch/features/profile/presentation/pages/privacy_settings_screen.dart';

void main() {
  testWidgets('privacy screen explains local storage and offers data deletion', (tester) async {
    final previousLocale = mindLocale.value;
    mindLocale.value = const Locale('en');
    addTearDown(() => mindLocale.value = previousLocale);
    await tester.binding.setSurfaceSize(const Size(420, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: PrivacySettingsScreen()));
    await tester.pump();

    expect(find.text('Privacy & data'), findsOneWidget);
    expect(find.text('Your profile stays on this device'), findsOneWidget);

    final deleteButton = find.text('Delete all local data', skipOffstage: false);
    await tester.scrollUntilVisible(deleteButton, 300);
    await tester.pumpAndSettle();
    expect(deleteButton, findsOneWidget);
  });
}
