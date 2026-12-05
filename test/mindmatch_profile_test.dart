import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/profile/data/mindmatch_profile.dart';

void main() {
  group('MindMatchProfileSnapshot', () {
    test('round trips the local profile fields', () {
      const original = MindMatchProfileSnapshot(
        displayName: 'Mina',
        bio: 'Curious mind',
        region: 'Agadir',
        localeCode: 'fr',
      );

      expect(
        MindMatchProfileSnapshot.fromJson(original.toJson()).toJson(),
        original.toJson(),
      );
    });

    test('rejects unsupported locales and safely defaults malformed data', () {
      final profile = MindMatchProfileSnapshot.fromJson({
        'displayName': 42,
        'bio': null,
        'region': ['not', 'text'],
        'localeCode': 'es',
      });

      expect(profile.displayName, isEmpty);
      expect(profile.bio, isEmpty);
      expect(profile.region, isEmpty);
      expect(profile.localeCode, 'en');
    });

    test('limits profile fields without splitting Unicode code points', () {
      final profile = MindMatchProfileSnapshot.fromJson({
        'displayName': '😀' * 35,
        'bio': 'é' * 140,
        'region': '界' * 60,
        'localeCode': 'ar',
      });

      expect(profile.displayName.runes.length, 28);
      expect(profile.bio.runes.length, 120);
      expect(profile.region.runes.length, 48);
      expect(profile.localeCode, 'ar');
    });
  });
}
