import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

enum MindTheme {
  curiosity,
  planning,
  empathy,
  creativity,
  logic,
  socialPerspective,
  riskUncertainty,
  communication,
}

extension MindThemeCopy on MindTheme {
  String get id => switch (this) {
    MindTheme.curiosity => 'curiosity',
    MindTheme.planning => 'planning',
    MindTheme.empathy => 'empathy',
    MindTheme.creativity => 'creativity',
    MindTheme.logic => 'logic',
    MindTheme.socialPerspective => 'social_perspective',
    MindTheme.riskUncertainty => 'risk_uncertainty',
    MindTheme.communication => 'communication',
  };
}

/// Curated metadata only: unlisted questions do not contribute to Passport.
/// The registry is deliberately explicit; answer indexes never imply a theme.
const Map<String, Set<MindTheme>> mindThemeByQuestionId = {
  'hobby_learning': {MindTheme.curiosity, MindTheme.creativity},
  'hobby_collect': {MindTheme.curiosity},
  'read_genre': {MindTheme.curiosity, MindTheme.logic},
  'read_question': {MindTheme.curiosity, MindTheme.logic},
  'read_learn': {MindTheme.curiosity, MindTheme.communication},
  'ambitionprogress': {MindTheme.planning},
  'lifestylemorning': {MindTheme.planning},
  'teamdecision': {MindTheme.planning, MindTheme.logic, MindTheme.communication},
  'deepturningpoint': {MindTheme.riskUncertainty},
  'traveldetour': {MindTheme.riskUncertainty, MindTheme.curiosity},
  'friendshipcheckin': {MindTheme.empathy, MindTheme.communication},
  'connectionlisten': {MindTheme.empathy, MindTheme.communication},
  'df_support': {MindTheme.empathy, MindTheme.communication},
  'df_privacy': {MindTheme.empathy, MindTheme.socialPerspective},
  'socialintro': {MindTheme.socialPerspective, MindTheme.communication},
  'hobby_group': {MindTheme.socialPerspective, MindTheme.communication},
  'creativityremix': {MindTheme.creativity},
  'hobby_create': {MindTheme.creativity},
  'chaosdetour': {MindTheme.riskUncertainty, MindTheme.creativity},
  'df_truth': {MindTheme.communication, MindTheme.empathy},
};

enum MindJourneyActivity { dailyMoment, story, mindDuel, newPassportTheme, alternateStoryEnding }

extension MindJourneyActivityXp on MindJourneyActivity {
  int get xp => switch (this) {
    MindJourneyActivity.dailyMoment => 20,
    MindJourneyActivity.story => 30,
    MindJourneyActivity.mindDuel => 40,
    MindJourneyActivity.newPassportTheme => 20,
    MindJourneyActivity.alternateStoryEnding => 10,
  };
}

class MindJourneySnapshot {
  const MindJourneySnapshot({
    this.totalXp = 0,
    this.completedEventIds = const {},
    this.discoveredQuestionIds = const {},
    this.discoveredThemes = const {},
  });

  final int totalXp;
  final Set<String> completedEventIds;
  final Set<String> discoveredQuestionIds;
  final Set<MindTheme> discoveredThemes;

  int get level => totalXp >= 1200 ? 5 : totalXp >= 650 ? 4 : totalXp >= 300 ? 3 : totalXp >= 100 ? 2 : 1;

  String get levelId => switch (level) {
    1 => 'curious_mind',
    2 => 'mind_explorer',
    3 => 'perspective_seeker',
    4 => 'deep_thinker',
    _ => 'mind_master',
  };

  Map<String, Object> toJson() => {
    'version': 1,
    'totalXp': totalXp,
    'completedEventIds': completedEventIds.toList()..sort(),
    'discoveredQuestionIds': discoveredQuestionIds.toList()..sort(),
    'discoveredThemes': discoveredThemes.map((theme) => theme.id).toList()..sort(),
  };

  static MindJourneySnapshot fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return const MindJourneySnapshot();
    final xp = raw['totalXp'];
    final events = raw['completedEventIds'];
    final questions = raw['discoveredQuestionIds'];
    final themes = raw['discoveredThemes'];
    if (xp is! int || xp < 0 || events is! List || questions is! List || themes is! List) {
      return const MindJourneySnapshot();
    }
    final themeById = {for (final theme in MindTheme.values) theme.id: theme};
    return MindJourneySnapshot(
      totalXp: xp,
      completedEventIds: events.whereType<String>().where((id) => id.isNotEmpty).toSet(),
      discoveredQuestionIds: questions.whereType<String>().where((id) => id.isNotEmpty).toSet(),
      discoveredThemes: themes.whereType<String>().map((id) => themeById[id]).whereType<MindTheme>().toSet(),
    );
  }
}

/// Local-first, idempotent progression. This is not a cloud account or leaderboard.
class MindMatchJourney {
  MindMatchJourney._();
  static final instance = MindMatchJourney._();

  static const int questionsPerThemeToDiscover = 2;
  final ValueNotifier<MindJourneySnapshot> snapshot = ValueNotifier(const MindJourneySnapshot());
  bool _loaded = false;
  Future<void> _writeQueue = Future<void>.value();

  @visibleForTesting
  static Future<Directory> Function()? directoryProviderOverride;

  @visibleForTesting
  static bool disablePersistenceForTesting = false;

  Future<File> _file() async {
    final directory = directoryProviderOverride != null
        ? await directoryProviderOverride!()
        : await getApplicationDocumentsDirectory();
    return File('${directory.path}/mindmatch-journey.json');
  }

  Future<void> load() async {
    if (_loaded) return;
    // Widget tests can opt into a fully in-memory store; do not touch
    // path_provider or a platform channel in that mode.
    if (disablePersistenceForTesting) {
      snapshot.value = const MindJourneySnapshot();
      _loaded = true;
      return;
    }
    try {
      final file = await _file();
      if (await file.exists()) {
        snapshot.value = MindJourneySnapshot.fromJson(jsonDecode(await file.readAsString()));
      }
    } catch (_) {
      snapshot.value = const MindJourneySnapshot();
    }
    _loaded = true;
  }

  Future<bool> complete({
    required String eventId,
    required MindJourneyActivity activity,
    Iterable<String> questionIds = const [],
  }) async {
    if (eventId.trim().isEmpty) return false;
    await load();
    final current = snapshot.value;
    if (current.completedEventIds.contains(eventId)) return false;

    final questions = {...current.discoveredQuestionIds, ...questionIds.where((id) => id.trim().isNotEmpty)};
    final themes = <MindTheme>{...current.discoveredThemes};
    for (final questionId in questions) {
      final tagged = mindThemeByQuestionId[questionId];
      if (tagged == null) continue;
      for (final theme in tagged) {
        final count = questions.where((id) => mindThemeByQuestionId[id]?.contains(theme) ?? false).length;
        if (count >= questionsPerThemeToDiscover) themes.add(theme);
      }
    }

    final newlyDiscovered = themes.difference(current.discoveredThemes).length;
    final bonus = newlyDiscovered * MindJourneyActivity.newPassportTheme.xp;
    snapshot.value = MindJourneySnapshot(
      totalXp: current.totalXp + activity.xp + bonus,
      completedEventIds: {...current.completedEventIds, eventId},
      discoveredQuestionIds: questions,
      discoveredThemes: themes,
    );
    await _persist();
    return true;
  }

  Future<void> reset() async {
    await load();
    snapshot.value = const MindJourneySnapshot();
    if (disablePersistenceForTesting) return;
    _writeQueue = _writeQueue.then((_) async {
      try {
        final file = await _file();
        if (await file.exists()) await file.delete();
      } catch (_) {}
    });
    await _writeQueue;
  }

  Future<void> _persist() {
    if (disablePersistenceForTesting) return Future<void>.value();
    _writeQueue = _writeQueue.then((_) async {
      try {
        final file = await _file();
        final temporary = File('${file.path}.tmp');
        await temporary.writeAsString(jsonEncode(snapshot.value.toJson()), flush: true);
        if (await file.exists()) await file.delete();
        await temporary.rename(file.path);
      } catch (_) {
        // Progress remains available in memory if local storage is unavailable.
      }
    });
    return _writeQueue;
  }
}
