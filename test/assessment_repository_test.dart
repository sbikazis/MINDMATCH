import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/core/assessment/assessment_record.dart';
import 'package:mindmatch/core/assessment/local_assessment_repository.dart';

void main() {
  AssessmentRecord record({
    String id = 'attempt-1',
    DateTime? completedAt,
    List<int> answers = const [0, 2, 1],
  }) =>
      AssessmentRecord(
        id: id,
        assessmentId: 'personality',
        completedAt: completedAt ?? DateTime.utc(2026, 12, 27),
        questionIds: const ['q1', 'q2', 'q3'],
        answers: answers,
        reportData: const {'topDimension': 'curiosity', 'score': 0.75},
      );

  group('AssessmentRecord', () {
    test('round trips a completed assessment and report data', () {
      final original = record();
      final restored = AssessmentRecord.fromJson(original.toJson());

      expect(restored, isNotNull);
      expect(restored!.id, original.id);
      expect(restored.assessmentId, 'personality');
      expect(restored.answers, [0, 2, 1]);
      expect(restored.questionIds, ['q1', 'q2', 'q3']);
      expect(restored.reportData['topDimension'], 'curiosity');
    });

    test('rejects mismatched, duplicate or out-of-range answers', () {
      expect(
        AssessmentRecord(
          id: 'bad',
          assessmentId: 'test',
          completedAt: DateTime.utc(2026),
          questionIds: const ['q1', 'q2'],
          answers: const [0],
        ).isValid,
        isFalse,
      );
      expect(
        AssessmentRecord(
          id: 'bad',
          assessmentId: 'test',
          completedAt: DateTime.utc(2026),
          questionIds: const ['q1', 'q1'],
          answers: const [0, 1],
        ).isValid,
        isFalse,
      );
      expect(
        AssessmentRecord(
          id: 'bad',
          assessmentId: 'test',
          completedAt: DateTime.utc(2026),
          questionIds: const ['q1'],
          answers: const [4],
        ).isValid,
        isFalse,
      );
    });

    test('ignores malformed persisted records', () {
      expect(AssessmentRecord.fromJson({'id': 'bad'}), isNull);
    });
  });

  group('LocalAssessmentRepository', () {
    late Directory directory;
    late LocalAssessmentRepository repository;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('mindmatch-assessments-');
      repository = LocalAssessmentRepository(
        directoryProvider: () async => directory,
      );
    });

    tearDown(() async {
      await directory.delete(recursive: true);
    });

    test('persists records and restores them in a new repository', () async {
      await repository.save(record());
      final restored = LocalAssessmentRepository(
        directoryProvider: () async => directory,
      );

      final entries = await restored.load();
      expect(entries, hasLength(1));
      expect(entries.single.answers, [0, 2, 1]);
    });

    test('updates by id instead of creating duplicate attempts', () async {
      await repository.save(record());
      await repository.save(record(answers: const [1, 1, 1]));

      final entries = await repository.load();
      expect(entries, hasLength(1));
      expect(entries.single.answers, [1, 1, 1]);
    });

    test('keeps newest records within configured limit', () async {
      final limited = LocalAssessmentRepository(
        directoryProvider: () async => directory,
        maxRecords: 2,
      );
      await limited.save(record(id: 'old', completedAt: DateTime.utc(2026, 1)));
      await limited.save(record(id: 'new', completedAt: DateTime.utc(2026, 3)));
      await limited.save(record(id: 'middle', completedAt: DateTime.utc(2026, 2)));

      expect((await limited.load()).map((item) => item.id), ['new', 'middle']);
    });

    test('deletes one record and clears the local history', () async {
      await repository.save(record());
      await repository.save(record(id: 'attempt-2'));
      await repository.delete('attempt-1');
      expect((await repository.load()).map((item) => item.id), ['attempt-2']);

      await repository.clear();
      expect(await repository.load(), isEmpty);
    });
  });
}
