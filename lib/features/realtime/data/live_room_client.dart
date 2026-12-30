import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LiveRoomException implements Exception {
  const LiveRoomException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class LiveRoomParticipant {
  const LiveRoomParticipant({
    required this.id,
    required this.name,
    required this.role,
    required this.hasSubmitted,
    this.score,
  });
  final String id;
  final String name;
  final String role;
  final bool hasSubmitted;
  final int? score;

  factory LiveRoomParticipant.fromJson(Map<String, dynamic> json) =>
      LiveRoomParticipant(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        role: json['role'] as String? ?? 'participant',
        hasSubmitted: json['hasSubmitted'] == true,
        score: json['score'] is int ? json['score'] as int : null,
      );
}

class LiveRoomSnapshot {
  const LiveRoomSnapshot({
    required this.roomCode,
    required this.status,
    required this.expiresAt,
    required this.questionIds,
    required this.participants,
    this.currentQuestionIndex = 0,
    this.revealedQuestions = const [],
    this.pendingRevealQuestionIndex,
    this.finalReport,
  });
  final String roomCode;
  final String status;
  final DateTime expiresAt;
  final List<String> questionIds;
  final List<LiveRoomParticipant> participants;
  final int currentQuestionIndex;
  final List<Map<String, dynamic>> revealedQuestions;
  final int? pendingRevealQuestionIndex;
  final Map<String, dynamic>? finalReport;

  Map<String, dynamic> toJson() => {
        'roomCode': roomCode,
        'status': status,
        'expiresAt': expiresAt.millisecondsSinceEpoch,
        'questionIds': questionIds,
        'currentQuestionIndex': currentQuestionIndex,
        'revealedQuestions': revealedQuestions,
        'pendingRevealQuestionIndex': pendingRevealQuestionIndex,
        'finalReport': finalReport,
        'participants': participants.map((person) => {
              'id': person.id,
              'name': person.name,
              'role': person.role,
              'hasSubmitted': person.hasSubmitted,
              'score': person.score,
            }).toList(),
      };

  factory LiveRoomSnapshot.fromJson(Map<String, dynamic> json) {
    final rawIds = json['questionIds'];
    final rawParticipants = json['participants'];
    return LiveRoomSnapshot(
      roomCode: json['roomCode'] as String? ?? '',
      status: json['status'] as String? ?? 'waiting',
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        (json['expiresAt'] as num?)?.toInt() ?? 0,
        isUtc: true,
      ),
      questionIds: rawIds is List
          ? List<String>.unmodifiable(rawIds.whereType<String>())
          : const [],
      participants: rawParticipants is List
          ? List<LiveRoomParticipant>.unmodifiable(
              rawParticipants
                  .whereType<Map>()
                  .map((item) => LiveRoomParticipant.fromJson(
                        Map<String, dynamic>.from(item),
                      )),
            )
          : const [],
      currentQuestionIndex: (json['currentQuestionIndex'] as num?)?.toInt() ?? 0,
      revealedQuestions: json['revealedQuestions'] is List
          ? List<Map<String, dynamic>>.unmodifiable(
              (json['revealedQuestions'] as List).whereType<Map>().map(
                (item) => Map<String, dynamic>.from(item),
              ),
            )
          : const [],
      pendingRevealQuestionIndex:
          (json['pendingRevealQuestionIndex'] as num?)?.toInt(),
      finalReport: json['finalReport'] is Map
          ? Map<String, dynamic>.from(json['finalReport'] as Map)
          : null,
    );
  }
}

class LiveRoomCredentials {
  const LiveRoomCredentials({
    required this.roomCode,
    required this.token,
    required this.expiresAt,
    required this.snapshot,
    required this.isHost,
    this.participantId,
  });
  final String roomCode;
  final String token;
  final DateTime expiresAt;
  final LiveRoomSnapshot snapshot;
  final bool isHost;
  final String? participantId;

  LiveRoomCredentials withSnapshot(LiveRoomSnapshot next) => LiveRoomCredentials(
        roomCode: roomCode,
        token: token,
        expiresAt: expiresAt,
        snapshot: next,
        isHost: isHost,
        participantId: participantId,
      );

  Map<String, dynamic> toJson() => {
        'roomCode': roomCode,
        'token': token,
        'expiresAt': expiresAt.millisecondsSinceEpoch,
        'snapshot': snapshot.toJson(),
        'isHost': isHost,
        'participantId': participantId,
      };

  factory LiveRoomCredentials.fromJson(Map<String, dynamic> json) =>
      LiveRoomCredentials(
        roomCode: json['roomCode'] as String,
        token: json['token'] as String,
        expiresAt: DateTime.fromMillisecondsSinceEpoch(
          (json['expiresAt'] as num).toInt(),
          isUtc: true,
        ),
        snapshot: LiveRoomSnapshot.fromJson(
          Map<String, dynamic>.from(json['snapshot'] as Map),
        ),
        isHost: json['isHost'] == true,
        participantId: json['participantId'] as String?,
      );
}

class LiveRoomCredentialStore {
  static const _key = 'mindmatch.live_room_credentials.v1';
  static const _draftKey = 'mindmatch.live_room_draft.v1';
  static const _completedKey = 'mindmatch.live_room_completed.v1';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<void> save(LiveRoomCredentials credentials) =>
      _storage.write(key: _key, value: jsonEncode(credentials.toJson()));

  static Future<LiveRoomCredentials?> load() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) throw const FormatException('Invalid credentials');
      final credentials = LiveRoomCredentials.fromJson(
        Map<String, dynamic>.from(decoded),
      );
      if (credentials.token.isEmpty ||
          credentials.expiresAt.isBefore(DateTime.now().toUtc())) {
        await clear();
        return null;
      }
      return credentials;
    } catch (_) {
      await clear();
      return null;
    }
  }

  static Future<void> clear() => _storage.delete(key: _key);

  static Future<bool> wasCompletionRecorded(String roomCode) async =>
      await _storage.read(key: _completedKey) == roomCode;

  static Future<void> markCompletionRecorded(String roomCode) =>
      _storage.write(key: _completedKey, value: roomCode);

  static Future<void> saveProgress({
    required String roomCode,
    required List<String> questionIds,
    required int currentIndex,
    required List<int> answers,
  }) => _storage.write(key: _draftKey, value: jsonEncode({
        'roomCode': roomCode,
        'questionIds': questionIds,
        'currentIndex': currentIndex,
        'answers': answers,
      }));

  static Future<Map<String, dynamic>?> loadProgress({
    required String roomCode,
    required List<String> questionIds,
  }) async {
    final raw = await _storage.read(key: _draftKey);
    if (raw == null) return null;
    try {
      final value = jsonDecode(raw);
      if (value is! Map<String, dynamic> ||
          value['roomCode'] != roomCode ||
          value['questionIds'] is! List ||
          value['answers'] is! List ||
          !(value['questionIds'] as List).every((id) => id is String) ||
          !(value['answers'] as List).every((answer) => answer is int && answer >= 0 && answer <= 3)) {
        return null;
      }
      final ids = (value['questionIds'] as List).cast<String>();
      final answers = (value['answers'] as List).cast<int>();
      if (ids.length != questionIds.length ||
          !List.generate(ids.length, (index) => ids[index] == questionIds[index]).every((same) => same) ||
          answers.length > ids.length) return null;
      final currentIndex = (value['currentIndex'] as num?)?.toInt() ?? answers.length;
      return {
        'currentIndex': currentIndex.clamp(0, ids.length - 1),
        'answers': List<int>.unmodifiable(answers),
      };
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearProgress() => _storage.delete(key: _draftKey);
}

class LiveRoomEvent {
  const LiveRoomEvent(this.type, {this.snapshot, this.code, this.answeredCount});
  final String type;
  final LiveRoomSnapshot? snapshot;
  final String? code;
  final int? answeredCount;

  factory LiveRoomEvent.fromJson(Map<String, dynamic> json) {
    final rawSnapshot = json['snapshot'];
    return LiveRoomEvent(
      json['type'] as String? ?? 'unknown',
      snapshot: rawSnapshot is Map
          ? LiveRoomSnapshot.fromJson(Map<String, dynamic>.from(rawSnapshot))
          : null,
      code: json['code'] as String?,
      answeredCount: (json['answeredCount'] as num?)?.toInt(),
    );
  }
}

class LiveRoomReconnectPolicy {
  static const _delays = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 4),
    Duration(seconds: 8),
    Duration(seconds: 15),
  ];

  /// Returns null after five attempts so reconnecting never loops forever.
  static Duration? delayForAttempt(int attempt) =>
      attempt < 1 || attempt > _delays.length ? null : _delays[attempt - 1];
}

class LiveRoomClient {
  LiveRoomClient._();

  static const _configuredUrl = String.fromEnvironment(
    'MINDMATCH_ROOMS_BASE_URL',
    defaultValue: '',
  );

  static Uri? get _baseUri {
    if (_configuredUrl.trim().isEmpty) return null;
    final uri = Uri.tryParse(_configuredUrl.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return uri;
  }

  static bool get isConfigured => _baseUri != null;

  static Uri _endpoint(String path) {
    final base = _baseUri;
    if (base == null) {
      throw const LiveRoomException('Live rooms are not configured.');
    }
    return base.replace(
      path: '${base.path.replaceFirst(RegExp(r'/+$'), '')}$path',
      query: null,
      fragment: null,
    );
  }

  static Future<Map<String, dynamic>> _post(
    String path,
    Map<String, Object?> body,
  ) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.postUrl(_endpoint(path)).timeout(
            const Duration(seconds: 12),
          );
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.write(jsonEncode(body));
      final response = await request.close().timeout(
            const Duration(seconds: 12),
          );
      final text = await response.transform(utf8.decoder).join();
      final decoded = jsonDecode(text);
      if (decoded is! Map<String, dynamic>) {
        throw const LiveRoomException('The room server returned an invalid response.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw LiveRoomException(
          decoded['error'] as String? ?? 'room_request_failed',
          statusCode: response.statusCode,
        );
      }
      return decoded;
    } on TimeoutException {
      throw const LiveRoomException('The room server timed out. Try again.');
    } on SocketException {
      throw const LiveRoomException('Could not reach the room server.');
    } on FormatException {
      throw const LiveRoomException('The room server returned invalid data.');
    } finally {
      client.close(force: true);
    }
  }

  static Future<LiveRoomCredentials> create({
    required List<String> questionIds,
  }) async {
    if (!const [7, 14, 28, 50].contains(questionIds.length)) {
      throw const LiveRoomException('This round cannot be used for a live room.');
    }
    final json = await _post('/v1/rooms', {
      'questionIds': questionIds,
    });
    return LiveRoomCredentials(
      roomCode: json['roomCode'] as String,
      token: json['hostToken'] as String,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        (json['expiresAt'] as num).toInt(),
        isUtc: true,
      ),
      snapshot: LiveRoomSnapshot.fromJson(
        Map<String, dynamic>.from(json['snapshot'] as Map),
      ),
      isHost: true,
    );
  }

  static Future<LiveRoomCredentials> join({
    required String roomCode,
    required String name,
  }) async {
    final code = roomCode.trim().toUpperCase();
    if (!RegExp(r'^[23456789ABCDEFGHJKLMNPQRSTUVWXYZ]{10}$').hasMatch(code)) {
      throw const LiveRoomException('Enter a valid 10-character room code.');
    }
    final json = await _post('/v1/rooms/$code/join', {'name': name.trim()});
    return LiveRoomCredentials(
      roomCode: json['roomCode'] as String,
      token: json['participantToken'] as String,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        (json['expiresAt'] as num).toInt(),
        isUtc: true,
      ),
      snapshot: LiveRoomSnapshot.fromJson(
        Map<String, dynamic>.from(json['snapshot'] as Map),
      ),
      isHost: false,
      participantId: json['participantId'] as String?,
    );
  }

  static Future<LiveRoomSession> connect(LiveRoomCredentials credentials) async {
    final uri = _endpoint('/v1/rooms/${credentials.roomCode}/socket')
        .replace(scheme: 'wss');
    try {
      final socket = await WebSocket.connect(
        uri.toString(),
        headers: {'authorization': 'Bearer ${credentials.token}'},
      ).timeout(const Duration(seconds: 12));
      return LiveRoomSession(credentials, socket);
    } on TimeoutException {
      throw const LiveRoomException('The live connection timed out.');
    } on SocketException {
      throw const LiveRoomException('Could not connect to the live room.');
    } on WebSocketException {
      throw const LiveRoomException('The live room connection was rejected.');
    }
  }
}

class LiveRoomSession {
  LiveRoomSession(this.credentials, this._socket)
      : events = _socketStream(_socket) {
    _ackSubscription = events.listen(
      _handleProtocolEvent,
      onError: (Object error) => _failPendingSubmissions(
        const LiveRoomException('The live connection failed before your answers were confirmed.'),
      ),
      onDone: () => _failPendingSubmissions(
        const LiveRoomException('The live connection closed before your answers were confirmed.'),
      ),
    );
  }

  final LiveRoomCredentials credentials;
  WebSocket _socket;
  Stream<Map<String, dynamic>> events;
  late final StreamSubscription<Map<String, dynamic>> _ackSubscription;
  final Map<String, Completer<void>> _pendingSubmissions = {};
  final Map<String, Completer<Map<String, dynamic>>> _pendingQuestionAnswers = {};
  final Map<int, Completer<Map<String, dynamic>>> _pendingReveals = {};
  LiveRoomSnapshot? latestSnapshot;
  int? ownCurrentQuestionIndex;
  int? ownCurrentAnswer;
  int _requestSequence = 0;

  void _failPendingSubmissions(Object error) {
    for (final completer in _pendingSubmissions.values) {
      if (!completer.isCompleted) completer.completeError(error);
    }
    for (final completer in _pendingQuestionAnswers.values) {
      if (!completer.isCompleted) completer.completeError(error);
    }
    _pendingReveals.clear();
  }

  void _completeReveal(Map<String, dynamic> reveal) {
    final index = reveal['questionIndex'];
    if (index is! int) return;
    final completer = _pendingReveals.remove(index);
    if (completer != null && !completer.isCompleted) completer.complete(reveal);
  }

  void _handleProtocolEvent(Map<String, dynamic> message) {
    if (message['myCurrentQuestionIndex'] is int) {
      ownCurrentQuestionIndex = message['myCurrentQuestionIndex'] as int;
      ownCurrentAnswer = message['myCurrentAnswer'] is int
          ? message['myCurrentAnswer'] as int
          : null;
    }
    final rawSnapshot = message['snapshot'];
    if (rawSnapshot is Map) {
      final snapshot = LiveRoomSnapshot.fromJson(Map<String, dynamic>.from(rawSnapshot));
      latestSnapshot = snapshot;
      for (final reveal in snapshot.revealedQuestions) {
        _completeReveal(reveal);
      }
    }
    if (message['type'] == 'question_revealed') {
      _completeReveal(message);
      return;
    }
    final requestId = message['requestId'];
    if (requestId is! String) return;
    final completer = _pendingSubmissions[requestId];
    if (completer != null && !completer.isCompleted) {
      if (message['type'] == 'answers_ack' ||
          message['type'] == 'reveal_confirmation_ack') {
        completer.complete();
      } else if (message['type'] == 'protocol_error') {
        completer.completeError(
          LiveRoomException(message['code'] as String? ?? 'answer_submission_rejected'),
        );
      }
    }
    final questionCompleter = _pendingQuestionAnswers[requestId];
    if (questionCompleter != null && !questionCompleter.isCompleted &&
        message['type'] == 'protocol_error') {
      questionCompleter.completeError(
        LiveRoomException(message['code'] as String? ?? 'question_submission_rejected'),
      );
    }
  }

  static Stream<Map<String, dynamic>> _socketStream(WebSocket socket) =>
      socket
          .where((message) => message is String)
          .map((message) => jsonDecode(message as String))
          .where((message) => message is Map)
          .map((message) => Map<String, dynamic>.from(message as Map))
          .asBroadcastStream();

  bool get isConnected => _socket.readyState == WebSocket.open;

  void startRoom() => _send({'type': 'start_room'});

  Future<void> submitAnswers(List<int> answers) async {
    final requestId =
        '${DateTime.now().microsecondsSinceEpoch}-${++_requestSequence}';
    final completer = Completer<void>();
    _pendingSubmissions[requestId] = completer;
    try {
      _send({
        'type': 'submit_answers',
        'requestId': requestId,
        'questionIds': credentials.snapshot.questionIds,
        'answers': answers,
      });
      await completer.future.timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const LiveRoomException(
        'The server did not confirm that your answers were saved. Reconnect and check the room before submitting again.',
      );
    } finally {
      _pendingSubmissions.remove(requestId);
    }
  }

  Future<Map<String, dynamic>> submitQuestionAnswer({
    required int questionIndex,
    required int answer,
  }) async {
    final requestId = '${DateTime.now().microsecondsSinceEpoch}-${++_requestSequence}';
    final completer = Completer<Map<String, dynamic>>();
    _pendingQuestionAnswers[requestId] = completer;
    _pendingReveals[questionIndex] = completer;
    try {
      _send({
        'type': 'submit_question',
        'requestId': requestId,
        'questionIndex': questionIndex,
        'answer': answer,
      });
      return await completer.future.timeout(const Duration(minutes: 10));
    } on TimeoutException {
      throw const LiveRoomException(
        'Your answer was saved, but the other player has not answered yet. Reconnect to continue.',
      );
    } finally {
      _pendingQuestionAnswers.remove(requestId);
      _pendingReveals.remove(questionIndex);
    }

    Future<void> confirmReveal({
      required int questionIndex,
    }) async {
      final requestId =
          '${DateTime.now().microsecondsSinceEpoch}-${++_requestSequence}';
      final completer = Completer<void>();
      _pendingSubmissions[requestId] = completer;
      try {
        _send({
          'type': 'confirm_reveal',
          'requestId': requestId,
          'questionIndex': questionIndex,
        });
        await completer.future.timeout(const Duration(seconds: 15));
      } on TimeoutException {
        throw const LiveRoomException(
          'The server did not confirm that both players saw the reveal.',
        );
      } finally {
        _pendingSubmissions.remove(requestId);
      }
    }
  }

  void closeRoom() => _send({'type': 'close_room'});

  void leaveRoom() => _send({'type': 'leave_room'});

  void _send(Map<String, Object?> message) {
    if (!isConnected) {
      throw const LiveRoomException('You are disconnected. Reconnect first.');
    }
    _socket.add(jsonEncode(message));
  }

  Future<void> dispose() async {
    await _ackSubscription.cancel();
    _failPendingSubmissions(
      const LiveRoomException('The live connection closed before your answers were confirmed.'),
    );
    _pendingSubmissions.clear();
    _pendingQuestionAnswers.clear();
    _pendingReveals.clear();
    await _socket.close();
  }
}
