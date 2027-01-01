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

/// Explicit question metadata mapped from each authored catalog category.
/// The mapping is keyed by stable question ID; answer positions never infer themes.
/// All current quiz and personality-lab catalog questions are covered.
const Map<String, Set<MindTheme>> mindThemeByQuestionId = {
  'friendshipcheckin': {MindTheme.empathy, MindTheme.communication},
  'deepturningpoint': {MindTheme.riskUncertainty, MindTheme.socialPerspective},
  'chaosdetour': {MindTheme.riskUncertainty, MindTheme.creativity},
  'socialintro': {MindTheme.socialPerspective, MindTheme.communication},
  'lifestylemorning': {MindTheme.planning, MindTheme.curiosity},
  'ambitionprogress': {MindTheme.planning, MindTheme.creativity},
  'imaginationworld': {MindTheme.creativity, MindTheme.curiosity},
  'connectionlisten': {MindTheme.empathy, MindTheme.communication},
  'teamdecision': {MindTheme.planning, MindTheme.communication},
  'creativityremix': {MindTheme.creativity, MindTheme.curiosity},
  'traveldetour': {MindTheme.curiosity, MindTheme.riskUncertainty},
  'digitalbalance': {MindTheme.planning, MindTheme.logic},
  'hobby_outdoors': {MindTheme.curiosity, MindTheme.riskUncertainty},
  'hobby_learning': {MindTheme.curiosity, MindTheme.creativity},
  'hobby_collect': {MindTheme.curiosity, MindTheme.logic},
  'hobby_weekend': {MindTheme.socialPerspective, MindTheme.curiosity},
  'hobby_create': {MindTheme.creativity, MindTheme.logic},
  'hobby_group': {MindTheme.socialPerspective, MindTheme.communication},
  'hobby_motivation': {MindTheme.planning, MindTheme.curiosity},
  'read_genre': {MindTheme.curiosity, MindTheme.logic},
  'read_format': {MindTheme.curiosity, MindTheme.communication},
  'read_question': {MindTheme.logic, MindTheme.curiosity},
  'read_character': {MindTheme.creativity, MindTheme.empathy},
  'read_learn': {MindTheme.curiosity, MindTheme.logic},
  'read_reflect': {MindTheme.socialPerspective, MindTheme.empathy},
  'read_habit': {MindTheme.planning, MindTheme.curiosity},
  'df_meaning': {MindTheme.empathy, MindTheme.communication},
  'df_identity': {MindTheme.empathy, MindTheme.communication},
  'df_truth': {MindTheme.empathy, MindTheme.communication},
  'df_privacy': {MindTheme.empathy, MindTheme.communication},
  'df_loyalty': {MindTheme.empathy, MindTheme.communication},
  'df_conflict': {MindTheme.empathy, MindTheme.communication},
  'df_apology': {MindTheme.empathy, MindTheme.communication},
  'df_boundary': {MindTheme.empathy, MindTheme.communication},
  'df_support': {MindTheme.empathy, MindTheme.communication},
  'df_moral': {MindTheme.logic, MindTheme.socialPerspective},
  'df_success': {MindTheme.logic, MindTheme.socialPerspective},
  'df_difference': {MindTheme.socialPerspective, MindTheme.curiosity},
  'df_future': {MindTheme.socialPerspective, MindTheme.curiosity},
  'df_legacy': {MindTheme.socialPerspective, MindTheme.curiosity},
  'midnight': {MindTheme.riskUncertainty, MindTheme.planning},
  'mystery': {MindTheme.curiosity, MindTheme.logic},
  'power': {MindTheme.creativity, MindTheme.curiosity},
  'weekend': {MindTheme.socialPerspective, MindTheme.communication},
  'truth': {MindTheme.riskUncertainty, MindTheme.planning},
  'time': {MindTheme.creativity, MindTheme.curiosity},
  'choice': {MindTheme.socialPerspective, MindTheme.communication},
  'betrayal': {MindTheme.empathy, MindTheme.communication},
  'plot': {MindTheme.riskUncertainty, MindTheme.creativity},
  'secret': {MindTheme.empathy, MindTheme.communication},
  'island': {MindTheme.curiosity, MindTheme.riskUncertainty},
  'thoughts': {MindTheme.curiosity, MindTheme.logic},
  'rewind': {MindTheme.socialPerspective, MindTheme.empathy},
  'risk': {MindTheme.riskUncertainty, MindTheme.creativity},
  'firstmove': {MindTheme.empathy, MindTheme.communication},
  'mirror': {MindTheme.socialPerspective, MindTheme.empathy},
  'jealousy': {MindTheme.empathy, MindTheme.socialPerspective},
  'lead': {MindTheme.planning, MindTheme.communication},
  'future': {MindTheme.planning, MindTheme.curiosity},
  'argument': {MindTheme.empathy, MindTheme.communication},
  'creative': {MindTheme.creativity, MindTheme.curiosity},
  'loyalty': {MindTheme.empathy, MindTheme.socialPerspective},
  'socialbattery': {MindTheme.socialPerspective, MindTheme.communication},
  'fear': {MindTheme.riskUncertainty, MindTheme.creativity},
  'memory2': {MindTheme.socialPerspective, MindTheme.empathy},
  'romance': {MindTheme.empathy, MindTheme.communication},
  'risk2': {MindTheme.logic, MindTheme.planning},
  'secretwish': {MindTheme.creativity, MindTheme.planning},
  'roadtrip': {MindTheme.curiosity, MindTheme.riskUncertainty},
  'foodmood': {MindTheme.planning, MindTheme.curiosity},
  'playlist': {MindTheme.creativity, MindTheme.curiosity},
  'gift': {MindTheme.empathy, MindTheme.communication},
  'grouptrip': {MindTheme.socialPerspective, MindTheme.communication},
  'textstyle': {MindTheme.communication, MindTheme.empathy},
  'weekendplan': {MindTheme.planning, MindTheme.curiosity},
  'dreamjob': {MindTheme.planning, MindTheme.creativity},
  'secretproject': {MindTheme.creativity, MindTheme.curiosity},
  'challenge': {MindTheme.planning, MindTheme.curiosity},
  'reset': {MindTheme.socialPerspective, MindTheme.empathy},
  'inspiration': {MindTheme.creativity, MindTheme.planning},
  'proudmoment': {MindTheme.socialPerspective, MindTheme.empathy},
  'learning': {MindTheme.curiosity, MindTheme.logic},
  'timeportal': {MindTheme.creativity, MindTheme.curiosity},
  'alien': {MindTheme.curiosity, MindTheme.logic},
  'detective': {MindTheme.curiosity, MindTheme.logic},
  'impossible': {MindTheme.riskUncertainty, MindTheme.creativity},
  'gameworld': {MindTheme.creativity, MindTheme.logic},
  'treasure': {MindTheme.curiosity, MindTheme.riskUncertainty},
  'conflictrepair': {MindTheme.empathy, MindTheme.communication},
  'boundaries': {MindTheme.socialPerspective, MindTheme.empathy},
  'supportstyle': {MindTheme.empathy, MindTheme.communication},
  'appreciation': {MindTheme.empathy, MindTheme.communication},
  'trustbuild': {MindTheme.empathy, MindTheme.communication},
  'forgiveness': {MindTheme.empathy, MindTheme.socialPerspective},
  'celebration': {MindTheme.empathy, MindTheme.communication},
  'firstimpression': {MindTheme.empathy, MindTheme.communication},
  'teamrole': {MindTheme.planning, MindTheme.communication},
  'teamcredit': {MindTheme.planning, MindTheme.communication},
  'teamconflict': {MindTheme.planning, MindTheme.communication},
  'teamdeadline': {MindTheme.planning, MindTheme.communication},
  'teamtrust': {MindTheme.planning, MindTheme.communication},
  'teamidea': {MindTheme.planning, MindTheme.communication},
  'teamwin': {MindTheme.planning, MindTheme.communication},
  'createblank': {MindTheme.creativity, MindTheme.curiosity},
  'createblock': {MindTheme.creativity, MindTheme.curiosity},
  'createinspire': {MindTheme.creativity, MindTheme.curiosity},
  'createcollab': {MindTheme.creativity, MindTheme.curiosity},
  'createfailure': {MindTheme.creativity, MindTheme.curiosity},
  'createformat': {MindTheme.creativity, MindTheme.curiosity},
  'createlegacy': {MindTheme.creativity, MindTheme.curiosity},
  'travelpace': {MindTheme.curiosity, MindTheme.riskUncertainty},
  'travelbag': {MindTheme.curiosity, MindTheme.riskUncertainty},
  'travelplan': {MindTheme.curiosity, MindTheme.riskUncertainty},
  'travelcompanion': {MindTheme.curiosity, MindTheme.riskUncertainty},
  'travelmemory': {MindTheme.curiosity, MindTheme.riskUncertainty},
  'travelculture': {MindTheme.curiosity, MindTheme.riskUncertainty},
  'travelreturn': {MindTheme.curiosity, MindTheme.riskUncertainty},
  'digitalbreak': {MindTheme.planning, MindTheme.logic},
  'digitalshare': {MindTheme.planning, MindTheme.logic},
  'digitalprivacy': {MindTheme.planning, MindTheme.logic},
  'digitalcreate': {MindTheme.planning, MindTheme.logic},
  'digitalnoise': {MindTheme.planning, MindTheme.logic},
  'digitallearn': {MindTheme.planning, MindTheme.logic},
  'digitalfuture': {MindTheme.planning, MindTheme.logic},
  'p_social1': {MindTheme.socialPerspective, MindTheme.communication},
  'p_social2': {MindTheme.socialPerspective, MindTheme.communication},
  'p_focus1': {MindTheme.curiosity, MindTheme.logic},
  'p_focus2': {MindTheme.curiosity, MindTheme.logic},
  'p_decide1': {MindTheme.logic, MindTheme.planning},
  'p_decide2': {MindTheme.logic, MindTheme.planning},
  'p_plan1': {MindTheme.planning, MindTheme.logic},
  'p_plan2': {MindTheme.planning, MindTheme.logic},
  'p_social3': {MindTheme.socialPerspective, MindTheme.communication},
  'p_social4': {MindTheme.socialPerspective, MindTheme.communication},
  'p_focus3': {MindTheme.curiosity, MindTheme.logic},
  'p_focus4': {MindTheme.curiosity, MindTheme.logic},
  'p_decide3': {MindTheme.logic, MindTheme.planning},
  'p_decide4': {MindTheme.logic, MindTheme.planning},
  'p_plan3': {MindTheme.planning, MindTheme.logic},
  'p_plan4': {MindTheme.planning, MindTheme.logic},
  't_problem': {MindTheme.logic, MindTheme.curiosity},
  't_evidence': {MindTheme.logic, MindTheme.curiosity},
  't_pattern': {MindTheme.logic, MindTheme.curiosity},
  't_idea': {MindTheme.logic, MindTheme.curiosity},
  't_decision': {MindTheme.logic, MindTheme.curiosity},
  't_learning': {MindTheme.logic, MindTheme.curiosity},
  't_unknown': {MindTheme.logic, MindTheme.curiosity},
  'e_friend': {MindTheme.empathy, MindTheme.socialPerspective},
  'e_conflict': {MindTheme.empathy, MindTheme.communication},
  'e_stress': {MindTheme.empathy, MindTheme.planning},
  'e_boundary': {MindTheme.empathy, MindTheme.socialPerspective},
  'e_feedback': {MindTheme.empathy, MindTheme.socialPerspective},
  'e_support': {MindTheme.empathy, MindTheme.communication},
  'e_apology': {MindTheme.empathy, MindTheme.communication},
  'l_sequence': {MindTheme.logic, MindTheme.curiosity},
  'l_deduction': {MindTheme.logic, MindTheme.curiosity},
  'l_math': {MindTheme.logic, MindTheme.curiosity},
  'l_order': {MindTheme.logic, MindTheme.curiosity},
  'l_letters': {MindTheme.logic, MindTheme.curiosity},
  'l_probability': {MindTheme.logic, MindTheme.riskUncertainty},
  'l_machines': {MindTheme.logic, MindTheme.curiosity},
  'c_blank': {MindTheme.creativity, MindTheme.curiosity},
  'c_constraint': {MindTheme.creativity, MindTheme.riskUncertainty},
  'c_block': {MindTheme.creativity, MindTheme.curiosity},
  'c_collab': {MindTheme.creativity, MindTheme.communication},
  'c_object': {MindTheme.creativity, MindTheme.curiosity},
  'c_inspire': {MindTheme.creativity, MindTheme.curiosity},
  'c_finish': {MindTheme.creativity, MindTheme.planning},
};

enum MindJourneyActivity { dailyMoment, mindMystery, story, mindDuel, newPassportTheme, alternateStoryEnding, questionExploration }

extension MindJourneyActivityXp on MindJourneyActivity {
  int get xp => switch (this) {
    MindJourneyActivity.dailyMoment => 20,
    MindJourneyActivity.mindMystery => 15,
    MindJourneyActivity.story => 30,
    MindJourneyActivity.mindDuel => 40,
    MindJourneyActivity.newPassportTheme => 20,
    MindJourneyActivity.alternateStoryEnding => 10,
    MindJourneyActivity.questionExploration => 0,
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

  /// Achievement IDs are derived only from persisted, real journey progress.
  Set<String> get unlockedAchievementIds => {
    if (completedEventIds.isNotEmpty) 'first_discovery',
    if (completedEventIds.length >= 10) 'ten_milestones',
    if (discoveredQuestionIds.length >= 10) 'curious_explorer',
    if (discoveredThemes.length >= 3) 'three_horizons',
    if (discoveredThemes.length == MindTheme.values.length) 'complete_constellation',
  };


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
        // Keep the previous snapshot intact until the replacement is complete.
        // Deleting first creates a data-loss window if rename fails or the app stops.
        await temporary.rename(file.path);
      } catch (_) {
        // Progress remains available in memory if local storage is unavailable.
      }
    });
    return _writeQueue;
  }
}
