import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'assessment_record.dart';

/// Device-local assessment history.
///
/// The repository is intentionally account-free and works offline. A
/// directory provider can be injected so persistence can be tested without
/// platform channels.
class LocalAssessmentRepository implements AssessmentRepository {
  LocalAssessmentRepository({
    Future<Directory> Function()? directoryProvider,
    this.maxRecords = 100,
  }) : _directoryProvider =
            directoryProvider ?? getApplicationDocumentsDirectory;

  static final LocalAssessmentRepository instance = LocalAssessmentRepository();

  static const _fileName = 'mindmatch-assessments.json';
  static const _schemaVersion = 1;

  final Future<Directory> Function() _directoryProvider;
  final int maxRecords;
  Future<void> _writeQueue = Future<void>.value();
  List<AssessmentRecord>? _cache;

  Future<File> get _file async {
    final directory = await _directoryProvider();
    return File('${directory.path}/$_fileName');
  }

  @override
  Future<List<AssessmentRecord>> load() async {
    final cached = _cache;
    if (cached != null) return List<AssessmentRecord>.unmodifiable(cached);
    try {
      final file = await _file;
      if (await file.exists()) {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is Map<String, dynamic> &&
            decoded['version'] == _schemaVersion &&
            decoded['records'] is List) {
          _cache = (decoded['records'] as List)
              .map(AssessmentRecord.fromJson)
              .whereType<AssessmentRecord>()
              .toList(growable: false);
        }
      }
    } on Object {
      // Corrupt local history must never block the assessment experience.
    }
    _cache ??= <AssessmentRecord>[];
    return List<AssessmentRecord>.unmodifiable(_cache!);
  }

  @override
  Future<void> save(AssessmentRecord record) async {
    if (!record.isValid) {
      throw ArgumentError.value(record, 'record', 'Invalid assessment record');
    }
    await load();
    final records = <AssessmentRecord>[
      record,
      ..._cache!.where((item) => item.id != record.id),
    ]..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    _cache = List<AssessmentRecord>.unmodifiable(records.take(maxRecords));
    await _persist();
  }

  @override
  Future<void> delete(String recordId) async {
    await load();
    _cache = List<AssessmentRecord>.unmodifiable(
      _cache!.where((record) => record.id != recordId),
    );
    await _persist();
  }

  @override
  Future<void> clear() async {
    _cache = <AssessmentRecord>[];
    _writeQueue = _writeQueue.then((_) async {
      try {
        final file = await _file;
        if (await file.exists()) await file.delete();
      } on Object {
        // Keep the in-memory state usable if the filesystem is unavailable.
      }
    });
    await _writeQueue;
  }

  Future<void> _persist() {
    final snapshot = _cache ?? const <AssessmentRecord>[];
    _writeQueue = _writeQueue.then((_) async {
      try {
        final file = await _file;
        final temporary = File('${file.path}.tmp');
        await temporary.writeAsString(
          jsonEncode(<String, Object?>{
            'version': _schemaVersion,
            'records': snapshot.map((record) => record.toJson()).toList(),
          }),
          flush: true,
        );
        if (await file.exists()) await file.delete();
        await temporary.rename(file.path);
      } on Object {
        // Assessment results remain available in memory during storage errors.
      }
    });
    return _writeQueue;
  }
}
