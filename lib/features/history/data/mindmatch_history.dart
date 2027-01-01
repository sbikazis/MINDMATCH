import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mindmatch/features/assessment/domain/assessment_engine.dart';
import 'package:path_provider/path_provider.dart';

class QuizHistoryEntry {
  const QuizHistoryEntry({
    required this.id,
    required this.completedAt,
    required this.answers,
    required this.questionIds,
    this.friendAnswers,
    this.assessmentId,
    this.assessmentTitle,
    this.overallScore,
    this.dimensionScores = const {},
    this.assessmentReport,
  });

  final String id;
  final DateTime completedAt;
  final List<int> answers;
  final List<String> questionIds;
  final List<int>? friendAnswers;
  final String? assessmentId;
  final String? assessmentTitle;
  final double? overallScore;
  final Map<String, double> dimensionScores;
  final Map<String, Object?>? assessmentReport;

  int? get matchPercent {
    final other = friendAnswers;
    if (other == null || other.isEmpty || other.length != answers.length) return null;
    final matches = List<int>.generate(answers.length, (index) => index)
        .where((index) => answers[index] == other[index])
        .length;
    return ((matches / answers.length) * 100).round();
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'completedAt': completedAt.toUtc().toIso8601String(),
        'answers': answers,
        'questionIds': questionIds,
        if (friendAnswers != null) 'friendAnswers': friendAnswers,
        if (assessmentId != null) 'assessmentId': assessmentId,
        if (assessmentTitle != null) 'assessmentTitle': assessmentTitle,
        if (overallScore != null) 'overallScore': overallScore,
        if (dimensionScores.isNotEmpty) 'dimensionScores': dimensionScores,
        if (assessmentReport != null) 'assessmentReport': assessmentReport,
      };

  static QuizHistoryEntry? fromJson(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final rawAnswers = value['answers'];
    final rawIds = value['questionIds'];
    final rawFriend = value['friendAnswers'];
    final rawDate = value['completedAt'];
    final rawDimensions = value['dimensionScores'];
    final rawReport = value['assessmentReport'];
    if (value['id'] is! String ||
        rawDate is! String ||
        rawAnswers is! List ||
        rawIds is! List ||
        rawIds.isEmpty ||
        (rawAnswers.isEmpty && rawReport == null) ||
        (rawAnswers.isNotEmpty && rawAnswers.length != rawIds.length) ||
        (rawAnswers.isNotEmpty && !rawAnswers.every((item) => item is int && item >= 0 && item <= 3)) ||
        !rawIds.every((item) => item is String && item.isNotEmpty) ||
        (rawFriend != null &&
            (rawAnswers.isEmpty || rawFriend is! List ||
                rawFriend.length != rawAnswers.length ||
                !rawFriend.every((item) => item is int && item >= 0 && item <= 3))) ||
        (value['assessmentId'] != null && value['assessmentId'] is! String) ||
        (value['assessmentTitle'] != null && value['assessmentTitle'] is! String) ||
        (value['overallScore'] != null &&
            (value['overallScore'] is! num || (value['overallScore'] as num) < 0 || (value['overallScore'] as num) > 100)) ||
        (rawDimensions != null &&
            (rawDimensions is! Map || rawDimensions.entries.any((entry) =>
                entry.key is! String || entry.value is! num ||
                (entry.value as num) < 0 || (entry.value as num) > 100))) ||
        (rawReport != null && rawReport is! Map<String, dynamic>)) {
      return null;
    }
    if (rawAnswers.isEmpty && rawReport is Map<String, dynamic>) {
      final reportAnswers = rawReport['answers'];
      final definitions = rawReport['questionDefinitions'];
      if (reportAnswers is! List || definitions is! List ||
          definitions.length != rawIds.length ||
          !definitions.every((item) => item is Map && item['id'] is String) ||
          definitions.map((item) => (item as Map)['id']).join('|') != rawIds.join('|') ||
          !reportAnswers.every((item) => item is Map && item['questionId'] is String) ||
          reportAnswers.map((item) => (item as Map)['questionId']).toSet().length != reportAnswers.length ||
          reportAnswers.any((item) => !rawIds.contains((item as Map)['questionId']))) {
        return null;
      }
    }
    final date = DateTime.tryParse(rawDate);
    if (date == null) return null;
    return QuizHistoryEntry(
      id: value['id'] as String,
      completedAt: date.toLocal(),
      answers: List<int>.unmodifiable(rawAnswers.cast<int>()),
      questionIds: List<String>.unmodifiable(rawIds.cast<String>()),
      friendAnswers: rawFriend == null
          ? null
          : List<int>.unmodifiable((rawFriend as List).cast<int>()),
      assessmentId: value['assessmentId'] as String?,
      assessmentTitle: value['assessmentTitle'] as String?,
      overallScore: (value['overallScore'] as num?)?.toDouble(),
      dimensionScores: rawDimensions is Map
          ? Map<String, double>.unmodifiable(rawDimensions.map(
              (key, score) => MapEntry(key as String, (score as num).toDouble()),
            ))
          : const {},
      assessmentReport: rawReport is Map<String, dynamic>
          ? Map<String, Object?>.unmodifiable(rawReport)
          : null,
    );
  }
}

class MindMatchHistory {
  MindMatchHistory._();
  static final instance = MindMatchHistory._();

  final ValueNotifier<List<QuizHistoryEntry>> entries =
      ValueNotifier<List<QuizHistoryEntry>>(<QuizHistoryEntry>[]);
  bool _loaded = false;
  Future<void> _writeQueue = Future<void>.value();

  Future<File> _file() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/mindmatch-quiz-history.json');
  }

  Future<void> load() async {
    if (_loaded) return;
    try {
      final file = await _file();
      if (await file.exists()) {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is Map<String, dynamic> && decoded['entries'] is List) {
          entries.value = List<QuizHistoryEntry>.unmodifiable(
            (decoded['entries'] as List)
                .map(QuizHistoryEntry.fromJson)
                .whereType<QuizHistoryEntry>()
                .take(50),
          );
        }
      }
    } catch (_) {
      // A damaged history file must never prevent the user from playing.
      entries.value = <QuizHistoryEntry>[];
    }
    _loaded = true;
  }

  Future<void> record({
    required List<int> answers,
    required List<String> questionIds,
    List<int>? friendAnswers,
    String? assessmentId,
    String? assessmentTitle,
    double? overallScore,
    Map<String, double> dimensionScores = const {},
    Map<String, Object?>? assessmentReport,
  }) async {
    final hasTypedReport = assessmentReport != null &&
        assessmentReport['answers'] is List &&
        assessmentReport['questionDefinitions'] is List &&
        (assessmentReport['questionDefinitions'] as List).length == questionIds.length &&
        (assessmentReport['questionDefinitions'] as List)
                .map((item) => item is Map ? item['id'] : null)
                .join('|') == questionIds.join('|');
    final typedOnly = answers.isEmpty && hasTypedReport && questionIds.isNotEmpty;
    if ((!typedOnly && (answers.isEmpty || answers.length != questionIds.length)) ||
        questionIds.isEmpty ||
        questionIds.toSet().length != questionIds.length ||
        answers.any((answer) => answer < 0 || answer > 3) ||
        (friendAnswers != null &&
            (typedOnly || friendAnswers.length != answers.length ||
                friendAnswers.any((answer) => answer < 0 || answer > 3))) ||
        (overallScore != null &&
            (!overallScore.isFinite || overallScore < 0 || overallScore > 100)) ||
        dimensionScores.values.any((score) =>
            !score.isFinite || score < 0 || score > 100) ||
        (assessmentReport != null && assessmentReport['version'] != 1)) {
      return;
    }
    await load();
    final now = DateTime.now();
    final entry = QuizHistoryEntry(
      id: '${now.microsecondsSinceEpoch}',
      completedAt: now,
      answers: List<int>.unmodifiable(answers),
      questionIds: List<String>.unmodifiable(questionIds),
      friendAnswers: friendAnswers == null
          ? null
          : List<int>.unmodifiable(friendAnswers),
      assessmentId: assessmentId,
      assessmentTitle: assessmentTitle,
      overallScore: overallScore,
      dimensionScores: Map<String, double>.unmodifiable(dimensionScores),
      assessmentReport: assessmentReport == null
          ? null
          : Map<String, Object?>.unmodifiable(assessmentReport),
    );
    entries.value = List<QuizHistoryEntry>.unmodifiable(
      <QuizHistoryEntry>[entry, ...entries.value].take(50),
    );
    _writeQueue = _writeQueue.then((_) => _persist());
    await _writeQueue;
  }

  Future<void> recordReport(AssessmentResult report) async {
    final canUseLegacyAnswers = report.answers.length == report.questionDefinitions.length &&
        report.questionDefinitions.every((question) => question.type == AssessmentQuestionType.singleChoice) &&
        report.answers.every((answer) =>
            answer.selectedOptions.length == 1 &&
            answer.scaleValue == null &&
            answer.text == null);
    final legacyAnswers = canUseLegacyAnswers
        ? report.answers.map((answer) => answer.selectedOptions.single).toList(growable: false)
        : const <int>[];
    await record(
      answers: legacyAnswers,
      questionIds: report.questionDefinitions.map((question) => question.id).toList(growable: false),
      assessmentId: report.assessmentId,
      assessmentTitle: report.assessmentTitle,
      overallScore: report.overallScore,
      dimensionScores: {
        for (final dimension in report.dimensions)
          dimension.key: dimension.score,
      },
      assessmentReport: report.toJson(),
    );
  }

  Future<void> clear() async {
    await load();
    entries.value = <QuizHistoryEntry>[];
    _writeQueue = _writeQueue.then((_) async {
      try {
        final file = await _file();
        if (await file.exists()) await file.delete();
      } catch (_) {
        // A failed deletion must not affect the current quiz session.
      }
    });
    await _writeQueue;
  }

  Future<void> _persist() async {
    try {
      final file = await _file();
      final temporary = File('${file.path}.tmp');
      await temporary.writeAsString(
        jsonEncode(<String, Object>{
          'version': 2,
          'entries': entries.value.map((entry) => entry.toJson()).toList(),
        }),
        flush: true,
      );
      // Rename the fully-written temporary file over the previous snapshot.
      // Deleting the old file first could leave history empty if the rename fails.
      await temporary.rename(file.path);
    } catch (_) {
      // History is a convenience; a storage failure must not block results.
    }
  }
}
