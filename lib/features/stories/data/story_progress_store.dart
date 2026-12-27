import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mindmatch/features/stories/domain/story_path_engine.dart';

/// Device-local story progress. It stores only choices and discovered endings;
/// no story answer or profile data is uploaded.
class StoryProgressStore {
  StoryProgressStore._();

  static final instance = StoryProgressStore._();

  @visibleForTesting
  static bool disablePersistenceForTesting = false;

  @visibleForTesting
  static Future<Directory> Function()? directoryProviderOverride;

  final Map<String, StoryPathProgress> _progress = {};
  bool _loaded = false;
  Future<void> _writeQueue = Future<void>.value();

  StoryPathProgress forStory(String storyId) =>
      _progress[storyId] ?? const StoryPathProgress();

  Future<File> _file() async {
    final directory = directoryProviderOverride != null
        ? await directoryProviderOverride!()
        : await getApplicationDocumentsDirectory();
    return File('\${directory.path}/mindmatch-story-progress.json');
  }

  Future<void> load() async {
    if (_loaded) return;
    if (disablePersistenceForTesting) {
      _progress.clear();
      _loaded = true;
      return;
    }
    try {
      final file = await _file();
      if (await file.exists()) {
        _progress
          ..clear()
          ..addAll(decodeStoryProgress(await file.readAsString()));
      }
    } catch (_) {
      _progress.clear();
    }
    _loaded = true;
  }

  Future<StoryPathProgress> startOrResume(String storyId) async {
    await load();
    final existing = forStory(storyId);
    if (existing.inProgress) return existing;
    final restarted = existing.startAgain();
    await save(storyId, restarted);
    return restarted;
  }

  Future<void> save(String storyId, StoryPathProgress progress) async {
    if (storyPathById(storyId) == null) return;
    await load();
    _progress[storyId] = progress;
    await _persist();
  }

  Future<void> reset() async {
    await load();
    _progress.clear();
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
        final temporary = File('\${file.path}.tmp');
        await temporary.writeAsString(encodeStoryProgress(_progress), flush: true);
        if (await file.exists()) await file.delete();
        await temporary.rename(file.path);
      } catch (_) {
        // Keep the in-memory progress if the device storage is unavailable.
      }
    });
    return _writeQueue;
  }
}
