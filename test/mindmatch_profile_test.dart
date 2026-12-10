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
      expect(profile.localeCode, 'ar');
    });

    test('limits profile fields without splitting Unicode code points', () {
      final profile = MindMatchProfileSnapshot.fromJson({
        'displayName': List.filled(35, '😀').join(),
        'bio': List.filled(140, 'é').join(),
        'region': List.filled(60, '界').join(),
        'localeCode': 'ar',
      });

      expect(profile.displayName.runes.length, 28);
      expect(profile.bio.runes.length, 120);
      expect(profile.region.runes.length, 48);
      expect(profile.localeCode, 'ar');
    });
  });
}
