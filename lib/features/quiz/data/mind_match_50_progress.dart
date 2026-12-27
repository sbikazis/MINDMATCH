import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class MindMatch50Progress {
  const MindMatch50Progress({required this.answers, required this.updatedAt});
  final List<int> answers;
  final DateTime updatedAt;

  Map<String, Object> toJson() => {
    'version': 1,
    'answers': answers,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  static MindMatch50Progress? fromJson(Object? value) {
    if (value is! Map<String, dynamic> || value['version'] != 1 ||
        value['answers'] is! List || value['updatedAt'] is! String) return null;
    final raw = value['answers'] as List;
    if (raw.length > 50 || raw.any((v) => v is! int || v < 0 || v > 3)) return null;
    final date = DateTime.tryParse(value['updatedAt'] as String);
    if (date == null) return null;
    return MindMatch50Progress(
      answers: List<int>.unmodifiable(raw.cast<int>()),
      updatedAt: date,
    );
  }
}

class MindMatch50ProgressStore {
  MindMatch50ProgressStore._();
  static final instance = MindMatch50ProgressStore._();

  Future<File> get _file async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/mindmatch-50-progress.json');
  }

  Future<MindMatch50Progress?> load() async {
    try {
      final file = await _file;
      if (!await file.exists()) return null;
      return MindMatch50Progress.fromJson(jsonDecode(await file.readAsString()));
    } on Object {
      return null;
    }
  }

  Future<void> save(List<int> answers) async {
    if (answers.length > 50 || answers.any((v) => v < 0 || v > 3)) {
      throw ArgumentError('Invalid Mind Match progress.');
    }
    final file = await _file;
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(jsonEncode(MindMatch50Progress(
      answers: List<int>.unmodifiable(answers),
      updatedAt: DateTime.now(),
    ).toJson()), flush: true);
    if (await file.exists()) await file.delete();
    await temp.rename(file.path);
  }

  Future<void> clear() async {
    try {
      final file = await _file;
      if (await file.exists()) await file.delete();
    } on Object {
      // A missing progress file is already cleared.
    }
  }
}
