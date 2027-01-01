import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class MindMatchProfileSnapshot {
  const MindMatchProfileSnapshot({
    this.displayName = '',
    this.bio = '',
    this.region = '',
    this.localeCode = 'ar',
    this.avatarPath = '',
    this.hasCompletedOnboarding = false,
  });

  final String displayName;
  final String bio;
  final String region;
  final String localeCode;
  final String avatarPath;
  final bool hasCompletedOnboarding;

  Map<String, Object> toJson() => {
        'schemaVersion': 1,
        'displayName': displayName,
        'bio': bio,
        'region': region,
        'localeCode': localeCode,
        'avatarPath': avatarPath,
        'hasCompletedOnboarding': hasCompletedOnboarding,
      };

  static MindMatchProfileSnapshot fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      return const MindMatchProfileSnapshot();
    }
    String read(String key, int maxLength, String fallback) {
      final candidate = value[key];
      if (candidate is! String) return fallback;
      final trimmed = candidate.trim();
      return String.fromCharCodes(trimmed.runes.take(maxLength));
    }

    final locale = read('localeCode', 2, 'ar');
    return MindMatchProfileSnapshot(
      displayName: read('displayName', 28, ''),
      bio: read('bio', 120, ''),
      region: read('region', 48, ''),
      localeCode: const {'en', 'ar', 'fr'}.contains(locale) ? locale : 'ar',
      avatarPath: read('avatarPath', 512, ''),
      hasCompletedOnboarding: value.containsKey('hasCompletedOnboarding')
          ? value['hasCompletedOnboarding'] == true
          : true, // Existing installations already completed their first launch.
    );
  }

  MindMatchProfileSnapshot copyWith({
    String? displayName,
    String? bio,
    String? region,
    String? localeCode,
    String? avatarPath,
    bool? hasCompletedOnboarding,
  }) =>
      MindMatchProfileSnapshot(
        displayName: displayName ?? this.displayName,
        bio: bio ?? this.bio,
        region: region ?? this.region,
        localeCode: localeCode ?? this.localeCode,
        avatarPath: avatarPath ?? this.avatarPath,
        hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      );
}

/// Stores optional profile details and app preferences on this device only.
class MindMatchProfile {
  MindMatchProfile._();

  static final instance = MindMatchProfile._();

  final ValueNotifier<MindMatchProfileSnapshot> snapshot =
      ValueNotifier(const MindMatchProfileSnapshot());

  bool _loaded = false;
  Future<void> _writeQueue = Future<void>.value();

  Future<File> _file() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/mindmatch-profile.json');
  }

  Future<void> load() async {
    if (_loaded) return;
    try {
      final file = await _file();
      if (await file.exists()) {
        snapshot.value = MindMatchProfileSnapshot.fromJson(
          jsonDecode(await file.readAsString()),
        );
      }
    } catch (_) {
      snapshot.value = const MindMatchProfileSnapshot();
    }
    _loaded = true;
  }

  Future<void> update({
    required String displayName,
    required String bio,
    required String region,
  }) async {
    await load();
    snapshot.value = snapshot.value.copyWith(
      displayName: String.fromCharCodes(displayName.trim().runes.take(28)),
      bio: String.fromCharCodes(bio.trim().runes.take(120)),
      region: String.fromCharCodes(region.trim().runes.take(48)),
    );
    await _persist();
  }

  Future<void> updateAvatar(String path) async {
    await load();
    snapshot.value = snapshot.value.copyWith(avatarPath: path);
    await _persist();
  }

  Future<void> reset() async {
    await load();
    final avatarPath = snapshot.value.avatarPath;
    snapshot.value = const MindMatchProfileSnapshot();
    await _persist();
    if (avatarPath.isNotEmpty) {
      try {
        final avatar = File(avatarPath);
        if (await avatar.exists()) await avatar.delete();
      } on Object {
        // Profile metadata is cleared even if an old avatar cannot be removed.
      }
    }
  }

  Future<void> updateLocale(String localeCode) async {
    if (!const {'en', 'ar', 'fr'}.contains(localeCode)) return;
    await load();
    snapshot.value = snapshot.value.copyWith(localeCode: localeCode);
    try {
      await _persist();
    } catch (_) {
      // Locale changes must remain usable in memory even if device storage fails.
    }
  }

  /// Removes the optional profile fields and the locally stored avatar.
  Future<void> clearPersonalDetails() async {
    await load();
    final avatar = snapshot.value.avatarPath;
    snapshot.value = const MindMatchProfileSnapshot(hasCompletedOnboarding: true);
    await _persist();
    if (avatar.isNotEmpty) {
      try {
        final file = File(avatar);
        if (await file.exists()) await file.delete();
      } catch (_) {
        // Profile data removal must not crash the settings screen.
      }
    }
  }

  Future<void> markOnboardingComplete() async {
    await load();
    snapshot.value = snapshot.value.copyWith(hasCompletedOnboarding: true);
    await _persist();
  }

  Future<void> _persist() {
    _writeQueue = _writeQueue.then((_) async {
      final file = await _file();
      final temporary = File('${file.path}.tmp');
      await temporary.writeAsString(
        jsonEncode(snapshot.value.toJson()),
        flush: true,
      );
      // Replace the previous snapshot only after the new file is fully written.
      await temporary.rename(file.path);
    });
    return _writeQueue;
  }
}
