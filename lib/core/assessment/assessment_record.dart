import 'dart:convert';

/// A completed assessment in a stable, versioned format.
///
/// Answers are catalog option indexes. [questionIds] preserve the exact
/// question order used for this attempt. [reportData] contains optional,
/// JSON-safe derived report values; it must not contain UI widgets or files.
class AssessmentRecord {
  const AssessmentRecord({
    required this.id,
    required this.assessmentId,
    required this.completedAt,
    required this.questionIds,
    required this.answers,
    this.reportData = const <String, Object?>{},
  });

  final String id;
  final String assessmentId;
  final DateTime completedAt;
  final List<String> questionIds;
  final List<int> answers;
  final Map<String, Object?> reportData;

  bool get isValid {
    if (id.trim().isEmpty ||
        assessmentId.trim().isEmpty ||
        questionIds.isEmpty ||
        questionIds.length != answers.length) {
      return false;
    }
    if (questionIds.any((id) => id.trim().isEmpty) ||
        questionIds.toSet().length != questionIds.length ||
        answers.any((answer) => answer < 0 || answer > 3)) {
      return false;
    }
    try {
      jsonEncode(reportData);
      return true;
    } on Object {
      return false;
    }
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'assessmentId': assessmentId,
        'completedAt': completedAt.toUtc().toIso8601String(),
        'questionIds': questionIds,
        'answers': answers,
        'reportData': reportData,
      };

  static AssessmentRecord? fromJson(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final rawId = value['id'];
    final rawAssessmentId = value['assessmentId'];
    final rawDate = value['completedAt'];
    final rawQuestionIds = value['questionIds'];
    final rawAnswers = value['answers'];
    final rawReport = value['reportData'];
    if (rawId is! String ||
        rawAssessmentId is! String ||
        rawDate is! String ||
        rawQuestionIds is! List ||
        rawAnswers is! List ||
        (rawReport != null && rawReport is! Map)) {
      return null;
    }
    final completedAt = DateTime.tryParse(rawDate);
    if (completedAt == null) return null;
    final record = AssessmentRecord(
      id: rawId,
      assessmentId: rawAssessmentId,
      completedAt: completedAt.toLocal(),
      questionIds: List<String>.unmodifiable(rawQuestionIds.whereType<String>()),
      answers: List<int>.unmodifiable(rawAnswers.whereType<int>()),
      reportData: rawReport == null
          ? const <String, Object?>{}
          : Map<String, Object?>.unmodifiable(
              Map<String, Object?>.from(rawReport as Map),
            ),
    );
    return record.isValid ? record : null;
  }
}

/// Contract shared by assessment flows, reports and profile history.
abstract interface class AssessmentRepository {
  Future<List<AssessmentRecord>> load();
  Future<void> save(AssessmentRecord record);
  Future<void> delete(String recordId);
  Future<void> clear();
}
