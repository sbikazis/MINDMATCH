import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mindmatch/features/challenges/data/challenge_codec.dart';

class GroupChallengeParticipant {
  const GroupChallengeParticipant({
    required this.name,
    required this.answers,
    required this.joinedAt,
  });

  final String name;
  final List<int> answers;
  final DateTime joinedAt;

  int matchPercent(List<int> hostAnswers) =>
      calculateMatchPercent(hostAnswers, answers);

  Map<String, Object?> toJson() => {
        'name': name,
        'answers': answers,
        'joinedAt': joinedAt.toUtc().toIso8601String(),
      };

  static GroupChallengeParticipant? fromJson(Object? value, int answerCount) {
    if (value is! Map<String, dynamic>) return null;
    final name = value['name'];
    final answers = value['answers'];
    final joinedAt = value['joinedAt'];
    if (name is! String ||
        name.trim().isEmpty ||
        answers is! List ||
        answers.length != answerCount ||
        !answers.every((item) => item is int && item >= 0 && item <= 3) ||
        joinedAt is! String) {
      return null;
    }
    final date = DateTime.tryParse(joinedAt);
    if (date == null) return null;
    return GroupChallengeParticipant(
      name: name.trim(),
      answers: List<int>.unmodifiable(answers.cast<int>()),
      joinedAt: date.toLocal(),
    );
  }
}

class LocalGroupChallenge {
  const LocalGroupChallenge({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.questionIds,
    required this.hostAnswers,
    this.participants = const [],
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final List<String> questionIds;
  final List<int> hostAnswers;
  final List<GroupChallengeParticipant> participants;

  String get inviteCode => ChallengeCodec.encode(
        hostAnswers,
        questionIds: questionIds,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'questionIds': questionIds,
        'hostAnswers': hostAnswers,
        'participants': participants.map((item) => item.toJson()).toList(),
      };

  static LocalGroupChallenge? fromJson(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final id = value['id'];
    final title = value['title'];
    final createdAt = value['createdAt'];
    final ids = value['questionIds'];
    final answers = value['hostAnswers'];
    final rawParticipants = value['participants'];
    if (id is! String ||
        title is! String ||
        title.trim().isEmpty ||
        createdAt is! String ||
        ids is! List ||
        answers is! List ||
        !const [7, 14, 28].contains(answers.length) ||
        ids.length != answers.length ||
        !ids.every((item) => item is String && item.isNotEmpty) ||
        ids.toSet().length != ids.length ||
        !answers.every((item) => item is int && item >= 0 && item <= 3) ||
        (rawParticipants != null && rawParticipants is! List)) {
      return null;
    }
    final date = DateTime.tryParse(createdAt);
    if (date == null) return null;
    final participants = (rawParticipants as List? ?? const [])
        .map((item) => GroupChallengeParticipant.fromJson(item, answers.length))
        .whereType<GroupChallengeParticipant>()
        .toList(growable: false);
    return LocalGroupChallenge(
      id: id,
      title: title.trim(),
      createdAt: date.toLocal(),
      questionIds: List<String>.unmodifiable(ids.cast<String>()),
      hostAnswers: List<int>.unmodifiable(answers.cast<int>()),
      participants: List<GroupChallengeParticipant>.unmodifiable(participants),
    );
  }
}

class GroupChallengeStore {
  GroupChallengeStore._();
  static final instance = GroupChallengeStore._();

  final ValueNotifier<List<LocalGroupChallenge>> groups =
      ValueNotifier<List<LocalGroupChallenge>>(<LocalGroupChallenge>[]);
  bool _loaded = false;
  Future<void> _writeQueue = Future<void>.value();

  Future<File> _file() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/mindmatch-group-challenges.json');
  }

  Future<void> load() async {
    if (_loaded) return;
    try {
      final file = await _file();
      if (await file.exists()) {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is Map<String, dynamic> && decoded['groups'] is List) {
          groups.value = List<LocalGroupChallenge>.unmodifiable(
            (decoded['groups'] as List)
                .map(LocalGroupChallenge.fromJson)
                .whereType<LocalGroupChallenge>()
                .take(50),
          );
        }
      }
    } catch (_) {
      groups.value = <LocalGroupChallenge>[];
    }
    _loaded = true;
  }

  Future<LocalGroupChallenge> create({
    required String title,
    required List<String> questionIds,
    required List<int> hostAnswers,
  }) async {
    if (!const [7, 14, 28].contains(hostAnswers.length) ||
        questionIds.length != hostAnswers.length ||
        questionIds.toSet().length != questionIds.length ||
        questionIds.any((id) => id.trim().isEmpty) ||
        hostAnswers.any((answer) => answer < 0 || answer > 3) ||
        title.trim().isEmpty) {
      throw ArgumentError('Invalid group challenge data.');
    }
    await load();
    final now = DateTime.now();
    final group = LocalGroupChallenge(
      id: now.microsecondsSinceEpoch.toString(),
      title: title.trim(),
      createdAt: now,
      questionIds: List<String>.unmodifiable(questionIds),
      hostAnswers: List<int>.unmodifiable(hostAnswers),
    );
    final next = List<LocalGroupChallenge>.unmodifiable(
      [group, ...groups.value].take(50),
    );
    await _persistQueued(next);
    groups.value = next;
    return group;
  }

  static ChallengeData decodeParticipantResponse(
    LocalGroupChallenge group,
    String responseCode,
  ) {
    final decoded = ChallengeCodec.decode(
      responseCode,
      expectedQuestions: group.hostAnswers.length,
    );
    if (decoded.questionIds.isEmpty ||
        !listEquals(decoded.questionIds, group.questionIds)) {
      throw const FormatException(
        'This response belongs to a different question set.',
      );
    }
    return decoded;
  }

  Future<LocalGroupChallenge> addParticipant({
    required String groupId,
    required String name,
    required String responseCode,
  }) async {
    await load();
    final groupIndex = groups.value.indexWhere((item) => item.id == groupId);
    if (groupIndex < 0) throw StateError('Group challenge not found.');
    final cleanName = name.trim();
    if (cleanName.isEmpty || cleanName.length > 32) {
      throw ArgumentError('Enter a name of 1 to 32 characters.');
    }
    final group = groups.value[groupIndex];
    if (group.participants.length >= 100) {
      throw StateError('This group has reached its participant limit.');
    }
    if (group.participants.any(
      (item) => item.name.toLowerCase() == cleanName.toLowerCase(),
    )) {
      throw ArgumentError('This participant name is already in the group.');
    }
    final decoded = decodeParticipantResponse(group, responseCode);
    final updated = LocalGroupChallenge(
      id: group.id,
      title: group.title,
      createdAt: group.createdAt,
      questionIds: group.questionIds,
      hostAnswers: group.hostAnswers,
      participants: List<GroupChallengeParticipant>.unmodifiable([
        ...group.participants,
        GroupChallengeParticipant(
          name: cleanName,
          answers: decoded.answers,
          joinedAt: DateTime.now(),
        ),
      ]),
    );
    final next = List<LocalGroupChallenge>.unmodifiable([
      ...groups.value.take(groupIndex),
      updated,
      ...groups.value.skip(groupIndex + 1),
    ]);
    await _persistQueued(next);
    groups.value = next;
    return updated;
  }

  Future<void> delete(String groupId) async {
    await load();
    final next = List<LocalGroupChallenge>.unmodifiable(
      groups.value.where((item) => item.id != groupId),
    );
    await _persistQueued(next);
    groups.value = next;
  }

  Future<void> _persistQueued(List<LocalGroupChallenge> snapshot) {
    // Recover the queue after a failed write so later operations can still run.
    final operation = _writeQueue.catchError((Object _) {}).then((_) async {
      final file = await _file();
      final temporary = File('${file.path}.tmp');
      await temporary.writeAsString(
        jsonEncode({
          'version': 1,
          'groups': snapshot.map((item) => item.toJson()).toList(),
        }),
        flush: true,
      );
      // Do not delete the last good file before the replacement is ready.
      await temporary.rename(file.path);
    });
    _writeQueue = operation;
    return operation;
  }
}
