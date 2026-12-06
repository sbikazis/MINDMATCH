import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/challenges/data/challenge_codec.dart';
import 'package:mindmatch/features/groups/data/group_challenge_store.dart';

void main() {
  group('LocalGroupChallenge', () {
    final ids = List<String>.generate(7, (index) => 'question-$index');
    final hostAnswers = [0, 1, 2, 3, 0, 1, 2];

    test('round trips a group and its participant scores locally', () {
      final group = LocalGroupChallenge(
        id: 'group-1',
        title: 'Friday friends',
        createdAt: DateTime.utc(2026, 12, 6, 12),
        questionIds: ids,
        hostAnswers: hostAnswers,
        participants: [
          GroupChallengeParticipant(
            name: 'Alex',
            answers: const [0, 1, 2, 0, 0, 1, 2],
            joinedAt: DateTime.utc(2026, 12, 6, 13),
          ),
        ],
      );

      final restored = LocalGroupChallenge.fromJson(group.toJson());

      expect(restored, isNotNull);
      expect(restored!.id, 'group-1');
      expect(restored.questionIds, ids);
      expect(restored.hostAnswers, hostAnswers);
      expect(restored.participants, hasLength(1));
      expect(restored.participants.single.name, 'Alex');
      expect(restored.participants.single.matchPercent(hostAnswers), 86);
    });

    test('creates an MM1 invite with the exact question order', () {
      final group = LocalGroupChallenge(
        id: 'group-2',
        title: 'Friends',
        createdAt: DateTime.utc(2026, 12, 6),
        questionIds: ids,
        hostAnswers: hostAnswers,
      );

      final decoded = ChallengeCodec.decode(group.inviteCode);

      expect(decoded.answers, hostAnswers);
      expect(decoded.questionIds, ids);
    });

    test('accepts a friend response only for the exact same question order', () {
      final group = LocalGroupChallenge(
        id: 'group-4',
        title: 'Friends',
        createdAt: DateTime.utc(2026, 12, 6),
        questionIds: ids,
        hostAnswers: hostAnswers,
      );
      final response = ChallengeCodec.encode(
        [3, 2, 1, 0, 3, 2, 1],
        questionIds: ids,
      );

      expect(
        GroupChallengeStore.decodeParticipantResponse(group, response).answers,
        [3, 2, 1, 0, 3, 2, 1],
      );
    });

    test('rejects legacy response codes without question IDs for group imports', () {
      final group = LocalGroupChallenge(
        id: 'group-5',
        title: 'Friends',
        createdAt: DateTime.utc(2026, 12, 6),
        questionIds: ids,
        hostAnswers: hostAnswers,
      );
      final response = ChallengeCodec.encode([3, 2, 1, 0, 3, 2, 1]);

      expect(
        () => GroupChallengeStore.decodeParticipantResponse(group, response),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects a response with a different question order', () {
      final group = LocalGroupChallenge(
        id: 'group-6',
        title: 'Friends',
        createdAt: DateTime.utc(2026, 12, 6),
        questionIds: ids,
        hostAnswers: hostAnswers,
      );
      final response = ChallengeCodec.encode(
        [3, 2, 1, 0, 3, 2, 1],
        questionIds: [...ids.reversed],
      );

      expect(
        () => GroupChallengeStore.decodeParticipantResponse(group, response),
        throwsA(isA<FormatException>()),
      );
    });

    test('ignores malformed participant data safely', () {
      final restored = LocalGroupChallenge.fromJson({
        'id': 'group-3',
        'title': 'Friends',
        'createdAt': '2026-12-06T12:00:00Z',
        'questionIds': ids,
        'hostAnswers': hostAnswers,
        'participants': [
          {'name': '', 'answers': hostAnswers, 'joinedAt': '2026-12-06T12:00:00Z'},
          {'name': 'Valid', 'answers': hostAnswers, 'joinedAt': '2026-12-06T12:00:00Z'},
        ],
      });

      expect(restored, isNotNull);
      expect(restored!.participants, hasLength(1));
      expect(restored.participants.single.name, 'Valid');
    });

    test('rejects a group with invalid answer or question lengths', () {
      expect(
        LocalGroupChallenge.fromJson({
          'id': 'bad',
          'title': 'Bad group',
          'createdAt': '2026-12-06T12:00:00Z',
          'questionIds': ['only-one'],
          'hostAnswers': [0],
        }),
        isNull,
      );
    });
  });
}
