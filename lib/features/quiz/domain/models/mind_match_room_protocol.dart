import 'mind_match_50_catalog.dart';

enum MindMatchRoomPhase { waitingForFriend, ready, answering, revealing, completed }

/// A transport-neutral room state machine. The backend must enforce the same
/// transitions transactionally and authorize only the two room participants.
class MindMatchRoomSnapshot {
  const MindMatchRoomSnapshot({
    required this.roomCode,
    required this.hostId,
    this.guestId,
    this.questionIndex = 0,
    this.phase = MindMatchRoomPhase.waitingForFriend,
    this.answers = const {},
    this.revealAcknowledgements = const {},
  });

  final String roomCode;
  final String hostId;
  final String? guestId;
  final int questionIndex;
  final MindMatchRoomPhase phase;

  /// questionId -> participantId -> answer. Never send this map to either
  /// client until both participants have answered the current question.
  final Map<String, Map<String, int>> answers;
  final Set<String> revealAcknowledgements;

  List<String> get participantIds => [hostId, if (guestId != null) guestId!];
  bool get bothPlayersJoined => guestId != null;
  String get currentQuestionId => mindMatch50Questions[questionIndex].id;

  MindMatchRoomSnapshot join(String participantId) {
    if (participantId.isEmpty || participantId == hostId) {
      throw StateError('A distinct friend identity is required.');
    }
    if (guestId != null && guestId != participantId) {
      throw StateError('This room already has two participants.');
    }
    if (phase != MindMatchRoomPhase.waitingForFriend && guestId != participantId) {
      throw StateError('The match has already started.');
    }
    return MindMatchRoomSnapshot(
      roomCode: roomCode, hostId: hostId, guestId: participantId,
      questionIndex: questionIndex,
      phase: phase == MindMatchRoomPhase.waitingForFriend ? MindMatchRoomPhase.ready : phase,
      answers: answers, revealAcknowledgements: revealAcknowledgements,
    );
  }

  MindMatchRoomSnapshot start(String participantId) {
    if (participantId != hostId || !bothPlayersJoined || phase != MindMatchRoomPhase.ready) {
      throw StateError('Only the host can start a room with both players present.');
    }
    return _copy(phase: MindMatchRoomPhase.answering);
  }

  MindMatchRoomSnapshot submitAnswer(String participantId, int optionIndex) {
    if (!participantIds.contains(participantId) || phase != MindMatchRoomPhase.answering) {
      throw StateError('This participant cannot answer in the current room phase.');
    }
    if (optionIndex < 0 || optionIndex >= mindMatch50Questions[questionIndex].options.length) {
      throw RangeError.index(optionIndex, mindMatch50Questions[questionIndex].options);
    }
    final current = Map<String, int>.from(answers[currentQuestionId] ?? const {});
    if (current.containsKey(participantId)) {
      throw StateError('An answer has already been submitted for this question.');
    }
    current[participantId] = optionIndex;
    final nextAnswers = Map<String, Map<String, int>>.from(answers)
      ..[currentQuestionId] = current;
    final readyToReveal = participantIds.every(current.containsKey);
    return _copy(
      phase: readyToReveal ? MindMatchRoomPhase.revealing : MindMatchRoomPhase.answering,
      answers: nextAnswers,
      revealAcknowledgements: const {},
    );
  }

  /// The current question's answers are withheld until both players answer.
  Map<String, int>? answersVisibleTo(String participantId) {
    if (!participantIds.contains(participantId) || phase != MindMatchRoomPhase.revealing) {
      return null;
    }
    return Map.unmodifiable(answers[currentQuestionId] ?? const {});
  }

  MindMatchRoomSnapshot acknowledgeReveal(String participantId) {
    if (!participantIds.contains(participantId) || phase != MindMatchRoomPhase.revealing) {
      throw StateError('There is no shared reveal to acknowledge.');
    }
    return _copy(revealAcknowledgements: {...revealAcknowledgements, participantId});
  }

  MindMatchRoomSnapshot advance(String participantId) {
    if (participantId != hostId || phase != MindMatchRoomPhase.revealing ||
        !participantIds.every(revealAcknowledgements.contains)) {
      throw StateError('Both players must view the reveal before the host advances.');
    }
    if (questionIndex == mindMatch50Questions.length - 1) {
      return _copy(phase: MindMatchRoomPhase.completed);
    }
    return MindMatchRoomSnapshot(
      roomCode: roomCode, hostId: hostId, guestId: guestId,
      questionIndex: questionIndex + 1,
      phase: MindMatchRoomPhase.answering,
      answers: answers,
    );
  }

  MindMatchRoomSnapshot _copy({
    MindMatchRoomPhase? phase,
    Map<String, Map<String, int>>? answers,
    Set<String>? revealAcknowledgements,
  }) => MindMatchRoomSnapshot(
    roomCode: roomCode, hostId: hostId, guestId: guestId,
    questionIndex: questionIndex, phase: phase ?? this.phase,
    answers: answers ?? this.answers,
    revealAcknowledgements: revealAcknowledgements ?? this.revealAcknowledgements,
  );
}
