import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/app/app_locale.dart';
import 'package:mindmatch/features/profile/data/mindmatch_profile.dart';

void main() {
  test('Arabic is the default app and profile language', () {
    expect(mindLocale.value.languageCode, 'ar');
    expect(MindMatchProfileSnapshot().localeCode, 'ar');
  });

  test('a profile without a saved language falls back to Arabic', () {
    expect(
      MindMatchProfileSnapshot.fromJson(<String, dynamic>{
        'displayName': 'Guest',
      }).localeCode,
      'ar',
    );
  });
}
