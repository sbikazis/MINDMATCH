import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/realtime/data/live_room_client.dart';

void main() {
  test('keeps live rooms disabled until a verified server URL is configured', () {
    // The Worker README explicitly says deployment has not been verified.
    // CI supplies no MINDMATCH_ROOMS_BASE_URL, so live rooms must stay off.
    expect(LiveRoomClient.isConfigured, isFalse);
  });

  test('uses bounded exponential reconnect delays', () {
    expect(LiveRoomReconnectPolicy.delayForAttempt(1), const Duration(seconds: 1));
    expect(LiveRoomReconnectPolicy.delayForAttempt(2), const Duration(seconds: 2));
    expect(LiveRoomReconnectPolicy.delayForAttempt(3), const Duration(seconds: 4));
    expect(LiveRoomReconnectPolicy.delayForAttempt(4), const Duration(seconds: 8));
    expect(LiveRoomReconnectPolicy.delayForAttempt(5), const Duration(seconds: 15));
    expect(LiveRoomReconnectPolicy.delayForAttempt(6), isNull);
  });

  test('parses a safe room snapshot without answer data', () {
    final snapshot = LiveRoomSnapshot.fromJson({
      'roomCode': '23456789AB',
      'status': 'waiting',
      'expiresAt': 1796660000000,
      'questionIds': ['q1', 'q2'],
      'participants': [
        {'id': 'host', 'name': 'Host', 'role': 'host', 'hasSubmitted': true, 'score': 100},
        {'id': 'friend', 'name': 'Alex', 'role': 'participant', 'hasSubmitted': false},
      ],
    });
    expect(snapshot.roomCode, '23456789AB');
    expect(snapshot.questionIds, ['q1', 'q2']);
    expect(snapshot.participants, hasLength(2));
    expect(snapshot.participants.last.hasSubmitted, isFalse);
    expect(snapshot.participants.last.score, isNull);
  });

  test('ignores malformed participant rows and unknown question ID values', () {
    final snapshot = LiveRoomSnapshot.fromJson({
      'roomCode': '23456789AB',
      'status': 'active',
      'expiresAt': 1796660000000,
      'questionIds': ['q1', 4, null],
      'participants': ['bad', {'id': 'p', 'name': 'Sam', 'role': 'participant'}],
    });
    expect(snapshot.questionIds, ['q1']);
    expect(snapshot.participants, hasLength(1));
    expect(snapshot.participants.single.hasSubmitted, isFalse);
  });

  test('round-trips reconnect credentials with participant identity and safe snapshot', () {
    final snapshot = LiveRoomSnapshot.fromJson({
      'roomCode': '23456789AB',
      'status': 'active',
      'expiresAt': 1796660000000,
      'questionIds': ['q1', 'q2'],
      'participants': [
        {'id': 'friend-123', 'name': 'Alex', 'role': 'participant', 'hasSubmitted': false},
      ],
    });
    final credentials = LiveRoomCredentials(
      roomCode: snapshot.roomCode,
      token: 'private-reconnect-token',
      expiresAt: snapshot.expiresAt,
      snapshot: snapshot,
      isHost: false,
      participantId: 'friend-123',
    );
    final restored = LiveRoomCredentials.fromJson(credentials.toJson());
    expect(restored.participantId, 'friend-123');
    expect(restored.token, 'private-reconnect-token');
    expect(restored.snapshot.participants.single.hasSubmitted, isFalse);
    expect(restored.withSnapshot(snapshot).participantId, 'friend-123');
  });
}
