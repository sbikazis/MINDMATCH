import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/assessment/domain/assessment_engine.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/quiz/presentation/pages/quiz_screen.dart';
import 'package:mindmatch/features/realtime/data/live_room_client.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

class LiveRoomScreen extends StatefulWidget {
  const LiveRoomScreen({
    super.key,
    this.hostQuestionIds,
    this.hostAnswers,
  });

  final List<String>? hostQuestionIds;
  final List<int>? hostAnswers;

  @override
  State<LiveRoomScreen> createState() => _LiveRoomScreenState();
}

class _LiveRoomScreenState extends State<LiveRoomScreen> {
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  LiveRoomCredentials? _credentials;
  LiveRoomSession? _session;
  LiveRoomSnapshot? _snapshot;
  StreamSubscription<Map<String, dynamic>>? _subscription;
  bool _busy = false;
  bool _openingQuiz = false;
  bool _completionRecording = false;
  bool _autoReconnectRunning = false;
  int _autoReconnectAttempt = 0;
  Timer? _autoReconnectTimer;
  String? _error;
  String? _notice;

  bool get _canHost => widget.hostQuestionIds != null && widget.hostQuestionIds!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    unawaited(_restoreSession());
  }

  Future<void> _restoreSession() async {
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      final credentials = await LiveRoomCredentialStore.load();
      if (credentials == null || !mounted) return;
      final session = await LiveRoomClient.connect(credentials);
      if (!mounted) {
        await session.dispose();
        return;
      }
      _attach(credentials, session);
    } catch (error) {
      if (error is LiveRoomException && const [401, 404, 410].contains(error.statusCode)) {
        unawaited(LiveRoomCredentialStore.clear());
      }
      if (mounted) setState(() => _error = AppStrings.of(context).t('liveRoomRestoreFailed'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _autoReconnectTimer?.cancel();
    _subscription?.cancel();
    final session = _session;
    if (session != null) unawaited(session.dispose());
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<bool> _confirmAnswerSharing() async {
    final strings = AppStrings.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: mindSurfaceRaised,
            title: Text(strings.t('liveRoomConsentTitle')),
            content: Text(strings.t('liveRoomConsentBody')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(strings.t('back'))),
              FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(strings.t('liveRoomConsentAccept'))),
            ],
          ),
        ) ?? false;
  }

  Future<void> _createRoom() async {
    if (_busy || !_canHost) return;
    if (!await _confirmAnswerSharing() || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final credentials = await LiveRoomClient.create(
        questionIds: widget.hostQuestionIds!,
      );
      final session = await LiveRoomClient.connect(credentials);
      if (!mounted) {
        await session.dispose();
        return;
      }
      _attach(credentials, session);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _joinRoom() async {
    if (_busy) return;
    if (!await _confirmAnswerSharing() || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final credentials = await LiveRoomClient.join(
        roomCode: _codeController.text,
        name: _nameController.text,
      );
      final session = await LiveRoomClient.connect(credentials);
      if (!mounted) {
        await session.dispose();
        return;
      }
      _attach(credentials, session);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _attach(LiveRoomCredentials credentials, LiveRoomSession session) {
    _autoReconnectTimer?.cancel();
    _autoReconnectTimer = null;
    _autoReconnectAttempt = 0;
    _autoReconnectRunning = false;
    _subscription?.cancel();
    _session = session;
    final latestSnapshot = session.latestSnapshot;
    _credentials = latestSnapshot == null
        ? credentials
        : credentials.withSnapshot(latestSnapshot);
    _snapshot = latestSnapshot ?? credentials.snapshot;
    _error = null;
    _notice = null;
    unawaited(LiveRoomCredentialStore.save(_credentials!));
    final attachedSnapshot = _snapshot;
    if (attachedSnapshot?.finalReport != null) {
      unawaited(_recordCompletedRoom(attachedSnapshot!));
    }
    _subscription = session.events.listen(
      _handleEvent,
      onError: (Object error) {
        if (mounted) {
          setState(() => _error = AppStrings.of(context).t('liveRoomConnectionInterrupted'));
          _scheduleAutoReconnect();
        }
      },
      onDone: () {
        if (mounted && _snapshot?.status != 'closed') {
          setState(() => _notice = AppStrings.of(context).t('liveRoomConnectionClosed'));
          _scheduleAutoReconnect();
        }
      },
    );
    setState(() {});
  }

  void _handleEvent(Map<String, dynamic> json) {
    if (!mounted) return;
    final strings = AppStrings.of(context);
    final event = LiveRoomEvent.fromJson(json);
    if (event.snapshot != null) {
      final next = event.snapshot!;
      setState(() {
        _snapshot = next;
        final credentials = _credentials;
        if (credentials != null) _credentials = credentials.withSnapshot(next);
      });
      final credentials = _credentials;
      if (credentials != null) unawaited(LiveRoomCredentialStore.save(credentials));
      if (next.finalReport != null) unawaited(_recordCompletedRoom(next));
    }
    switch (event.type) {
      case 'room_started':
      case 'room_snapshot':
        if (_shouldCurrentPlayerAnswer()) unawaited(_openQuiz());
        break;
      case 'room_closed':
      case 'room_expired':
        unawaited(_resetClosedRoom());
        break;
      case 'protocol_error':
        setState(() => _error = event.code ?? 'Room command rejected.');
        break;
      case 'question_waiting':
        setState(() => _notice = strings.languageCode == 'ar'
            ? 'تم حفظ إجابة واحدة. ننتظر إجابة اللاعب الآخر.'
            : strings.languageCode == 'fr'
                ? 'Une réponse est enregistrée. En attente de l’autre joueur.'
                : 'One answer is saved. Waiting for the other player.');
        break;
      case 'results_updated':
        setState(() => _notice = AppStrings.of(context).t('liveRoomResultsNotice'));
        break;
    }
  }

  Future<void> _resetClosedRoom() async {
    _autoReconnectTimer?.cancel();
    _autoReconnectTimer = null;
    _autoReconnectAttempt = 0;
    await LiveRoomCredentialStore.clear();
    await LiveRoomCredentialStore.clearProgress();
    final session = _session;
    _session = null;
    _subscription?.cancel();
    _subscription = null;
    if (session != null) await session.dispose();
    if (!mounted) return;
    setState(() {
      _credentials = null;
      _snapshot = null;
      _notice = AppStrings.of(context).t('liveRoomClosedNotice');
    });
  }

  bool _shouldCurrentPlayerAnswer() {
    final credentials = _credentials;
    if (credentials == null || _snapshot?.status != 'active') return false;
    if (credentials.isHost) return true;
    final participantId = credentials.participantId;
    if (participantId == null) return false;
    final participant = _snapshot!.participants.where((item) => item.id == participantId);
    return participant.isNotEmpty;
  }

  Future<void> _recordCompletedRoom(LiveRoomSnapshot snapshot) async {
    final credentials = _credentials;
    if (_completionRecording || credentials == null ||
        snapshot.finalReport == null ||
        snapshot.revealedQuestions.length != snapshot.questionIds.length) {
      return;
    }
    _completionRecording = true;
    try {
      if (await LiveRoomCredentialStore.wasCompletionRecorded(credentials.roomCode)) {
        await LiveRoomCredentialStore.clearProgress();
        return;
      }
      final hostAnswers = snapshot.revealedQuestions
          .map((item) => item['hostAnswer'] as int)
          .toList(growable: false);
      final participantAnswers = snapshot.revealedQuestions
          .map((item) => item['participantAnswer'] as int)
          .toList(growable: false);
      final ownAnswers = credentials.isHost ? hostAnswers : participantAnswers;
      final otherAnswers = credentials.isHost ? participantAnswers : hostAnswers;
      final questions = snapshot.questionIds.map((id) =>
          mindMatchQuestions.firstWhere((question) => question.id == id)).toList(growable: false);
      final report = AssessmentEngine.evaluateCompatibility(
        assessmentId: 'mind_duel_live',
        title: 'Mind Duel · Live match',
        questions: questions,
        answers: ownAnswers,
        otherAnswers: otherAnswers,
      );
      await MindMatchHistory.instance.record(
        answers: ownAnswers,
        questionIds: snapshot.questionIds,
        friendAnswers: otherAnswers,
        assessmentId: report.assessmentId,
        assessmentTitle: report.assessmentTitle,
        overallScore: report.overallScore,
        dimensionScores: {
          for (final dimension in report.dimensions)
            dimension.key: dimension.score,
        },
        assessmentReport: report.toJson(),
      );
      await MindMatchJourney.instance.complete(
        eventId: 'mind-duel-live:${credentials.roomCode}',
        activity: MindJourneyActivity.mindDuel,
        questionIds: snapshot.questionIds,
      );
      await LiveRoomCredentialStore.markCompletionRecorded(credentials.roomCode);
      await LiveRoomCredentialStore.clearProgress();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      _completionRecording = false;
    }
  }

  Future<void> _openQuiz() async {
    if (_openingQuiz || !mounted) return;
    final credentials = _credentials;
    if (credentials == null) return;
    _openingQuiz = true;
    try {
      final snapshot = _session?.latestSnapshot ?? _snapshot ?? credentials.snapshot;
      final ids = snapshot.questionIds;
      final byId = {for (final question in mindMatchQuestions) question.id: question};
      final questions = ids.map((id) => byId[id]).whereType<QuizQuestion>().toList();
      if (questions.length != ids.length || !const [7, 14, 28, 50].contains(questions.length)) {
        if (mounted) {
          setState(() => _error = 'This app version does not have the questions in this room. Update MINDMATCH first.');
        }
        return;
      }
      final draft = await LiveRoomCredentialStore.loadProgress(
        roomCode: credentials.roomCode,
        questionIds: ids,
      );
      if (!mounted) return;

      final currentIndex = snapshot.currentQuestionIndex
          .clamp(0, questions.length - 1)
          .toInt();
      final revealedAnswers = snapshot.revealedQuestions
          .map((item) => credentials.isHost
              ? item['hostAnswer'] as int
              : item['participantAnswer'] as int)
          .toList(growable: false);
      final restoredAnswers = List<int>.filled(currentIndex, -1);
      for (var index = 0; index < currentIndex && index < revealedAnswers.length; index++) {
        restoredAnswers[index] = revealedAnswers[index];
      }
      final draftAnswers = (draft?['answers'] as List<int>?) ?? const <int>[];
      if (draftAnswers.length > currentIndex) {
        restoredAnswers.add(draftAnswers[currentIndex]);
      } else if (_session?.ownCurrentQuestionIndex == currentIndex &&
          _session?.ownCurrentAnswer != null) {
        restoredAnswers.add(_session!.ownCurrentAnswer!);
      }

      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          questions: questions,
          initialAnswers: List<int>.unmodifiable(restoredAnswers),
          initialQuestionIndex: currentIndex,
          onLiveProgressChanged: (index, answers) =>
              LiveRoomCredentialStore.saveProgress(
            roomCode: credentials.roomCode,
            questionIds: ids,
            currentIndex: index,
            answers: answers,
          ),
          onLiveQuestionSubmitted: (questionIndex, answer) async {
            final session = _session;
            if (session == null) {
              throw const LiveRoomException('Reconnect before submitting this answer.');
            }
            return session.submitQuestionAnswer(
              questionIndex: questionIndex,
              answer: answer,
            );
          },
          onLiveRevealConfirmed: (questionIndex) async {
            final session = _session;
            if (session == null) {
              throw const LiveRoomException('Reconnect before confirming the reveal.');
            }
            await session.confirmReveal(questionIndex: questionIndex);
          },
          onLiveRoundCompleted: (ownAnswers) async {
            if (ownAnswers.length != ids.length) {
              throw const LiveRoomException('The local answer set is incomplete.');
            }
            final latest = _session?.latestSnapshot ?? _snapshot;
            if (latest == null || latest.finalReport == null) {
              throw const LiveRoomException('The final shared report has not arrived yet. Reconnect and resume the round.');
            }
            await _recordCompletedRoom(latest);
          },
        ),
      ));
    } finally {
      _openingQuiz = false;
    }
  }

  void _scheduleAutoReconnect() {
    final credentials = _credentials;
    if (!mounted || credentials == null ||
        _snapshot?.status == 'closed' ||
        _snapshot?.status == 'expired' ||
        _autoReconnectTimer != null || _autoReconnectRunning) {
      return;
    }
    final delay = LiveRoomReconnectPolicy.delayForAttempt(_autoReconnectAttempt + 1);
    if (delay == null) {
      setState(() => _notice = AppStrings.of(context).t('liveRoomConnectionClosed'));
      return;
    }
    _autoReconnectTimer = Timer(delay, () {
      _autoReconnectTimer = null;
      unawaited(_attemptAutoReconnect(credentials));
    });
  }

  Future<void> _attemptAutoReconnect(LiveRoomCredentials credentials) async {
    if (!mounted ||
        _autoReconnectRunning ||
        _credentials?.token != credentials.token ||
        _credentials?.roomCode != credentials.roomCode) {
      return;
    }
    _autoReconnectRunning = true;
    _autoReconnectAttempt++;
    try {
      final currentCredentials = _credentials!;
      final session = await LiveRoomClient.connect(currentCredentials);
      if (!mounted ||
          _credentials?.token != credentials.token ||
          _credentials?.roomCode != credentials.roomCode ||
          _snapshot?.status == 'closed' ||
          _snapshot?.status == 'expired') {
        await session.dispose();
        return;
      }
      final old = _session;
      _attach(_credentials ?? currentCredentials, session);
      if (old != null) await old.dispose();
      if (mounted) setState(() => _notice = AppStrings.of(context).t('liveRoomConnectionRestored'));
    } catch (error) {
      if (!mounted ||
          _credentials?.token != credentials.token ||
          _credentials?.roomCode != credentials.roomCode) {
        return;
      }
      if (error is LiveRoomException && const [401, 404, 410].contains(error.statusCode)) {
        _autoReconnectTimer?.cancel();
        await LiveRoomCredentialStore.clear();
        if (!mounted) return;
        setState(() {
          _credentials = null;
          _snapshot = null;
          _notice = AppStrings.of(context).t('liveRoomClosedNotice');
        });
        return;
      }
      _autoReconnectRunning = false;
      _scheduleAutoReconnect();
    } finally {
      _autoReconnectRunning = false;
    }
  }

  Future<void> _reconnect() async {
    _autoReconnectTimer?.cancel();
    _autoReconnectTimer = null;
    _autoReconnectAttempt = 0;
    final credentials = _credentials;
    if (credentials == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = await LiveRoomClient.connect(credentials);
      if (!mounted) {
        await session.dispose();
        return;
      }
      final old = _session;
      _attach(credentials, session);
      if (old != null) await old.dispose();
    } catch (error) {
      if (error is LiveRoomException && const [401, 404, 410].contains(error.statusCode)) {
        unawaited(LiveRoomCredentialStore.clear());
      }
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _leaveRoom() async {
    _autoReconnectTimer?.cancel();
    _autoReconnectTimer = null;
    _autoReconnectAttempt = 0;
    final session = _session;
    try {
      if (session?.isConnected == true) session!.leaveRoom();
    } catch (_) {
      // Local credentials must still be cleared if the connection has dropped.
    }
    await LiveRoomCredentialStore.clear();
    await LiveRoomCredentialStore.clearProgress();
    _session = null;
    _subscription?.cancel();
    _subscription = null;
    if (session != null) await session.dispose();
    if (mounted) {
      setState(() {
        _credentials = null;
        _snapshot = null;
        _notice = AppStrings.of(context).t('liveRoomLeftNotice');
        _error = null;
      });
    }
  }

  Future<void> _copyCode() async {
    final code = _credentials?.roomCode;
    if (code == null) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    setState(() => _notice = AppStrings.of(context).t('liveRoomCopiedNotice'));
  }

  Future<void> _shareCode() async {
    final code = _credentials?.roomCode;
    if (code == null) return;
    final language = AppStrings.of(context).languageCode;
    final message = language == 'ar'
        ? 'انضم إلى غرفتي المباشرة في MINDMATCH. أدخل هذا الرمز داخل التطبيق:\n\n$code'
        : language == 'fr'
            ? 'Rejoins mon salon MINDMATCH en direct. Saisis ce code dans l’application :\n\n$code'
            : 'Join my MINDMATCH live room. Enter this code in the app:\n\n$code';
    await Share.share(message);
  }

  Future<void> _startRoom() async {
    try {
      _session?.startRoom();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  Future<void> _closeRoom() async {
    try {
      _session?.closeRoom();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  Widget _panel({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: mindSurface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0xFF493B60)),
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final isArabic = strings.languageCode == 'ar';
    final credentials = _credentials;
    final snapshot = _snapshot;
    final isHost = credentials?.isHost == true;
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.t('liveRoomTitle'),
            style: TextStyle(fontSize: 12, letterSpacing: isArabic ? 0 : 1, fontWeight: FontWeight.w900)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            if (credentials == null) ...[
              _panel(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.t('liveRoomIntro'), style: const TextStyle(color: mindMuted, fontSize: 13, height: 1.55)),
                  if (_canHost) ...[
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _busy ? null : _createRoom,
                        icon: const Icon(Icons.add_link_rounded),
                        label: Text(strings.t('liveRoomCreate')),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(strings.t('liveRoomJoin'), style: TextStyle(color: mindLilac, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: isArabic ? 0 : .8)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _codeController,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 10,
                    decoration: InputDecoration(labelText: strings.t('liveRoomCodeHint'), counterText: ''),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _nameController,
                    maxLength: 32,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(labelText: strings.t('liveRoomNameHint'), counterText: ''),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _joinRoom,
                      icon: const Icon(Icons.login_rounded),
                      label: Text(strings.t('liveRoomJoinButton')),
                    ),
                  ),
                ],
              )),
            ] else ...[
              _panel(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isHost ? strings.t('liveRoomHostLabel') : strings.t('liveRoomFriendLabel'),
                      style: TextStyle(color: mindLilac, fontSize: 10, letterSpacing: isArabic ? 0 : 1, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  Center(child: SelectableText(
                    credentials.roomCode,
                    style: const TextStyle(fontSize: 29, letterSpacing: 4, fontWeight: FontWeight.w900, color: Colors.white),
                  )),
                  const SizedBox(height: 13),
                  Row(children: [
                    Expanded(child: OutlinedButton.icon(onPressed: _copyCode, icon: const Icon(Icons.copy_rounded), label: Text(strings.t('copyCode')))),
                    const SizedBox(width: 8),
                    Expanded(child: OutlinedButton.icon(onPressed: _shareCode, icon: const Icon(Icons.ios_share_rounded), label: Text(strings.t('shareChallenge')))),
                  ]),
                  const SizedBox(height: 12),
                  Text(strings.t('liveRoomPrivacy'), style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.5)),
                ],
              )),
              const SizedBox(height: 14),
              _panel(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text(strings.t('liveRoomParticipants'), style: TextStyle(color: mindLilac, fontSize: 11, letterSpacing: isArabic ? 0 : .8, fontWeight: FontWeight.w900))),
                    Text('${snapshot?.participants.length ?? 0}', style: const TextStyle(color: mindGold, fontWeight: FontWeight.w900)),
                  ]),
                  const SizedBox(height: 12),
                  for (final person in snapshot?.participants ?? const <LiveRoomParticipant>[])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(children: [
                        Icon(person.role == 'host' ? Icons.workspace_premium_rounded : Icons.person_rounded, color: person.role == 'host' ? mindGold : mindLilac, size: 18),
                        const SizedBox(width: 9),
                        Expanded(child: Text(person.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                        if (person.hasSubmitted && person.score != null)
                          Text('${person.score}%', style: const TextStyle(color: mindGold, fontWeight: FontWeight.w900))
                        else
                          Text(person.role == 'host' ? strings.t('liveRoomHost') : strings.t('liveRoomWaiting'),
                              style: const TextStyle(color: mindMuted, fontSize: 10)),
                      ]),
                    ),
                  if (snapshot?.status == 'waiting' && isHost) ...[
                    const SizedBox(height: 8),
                    if ((snapshot?.participants.length ?? 0) < 2)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          strings.languageCode == 'ar'
                              ? 'بانتظار انضمام صديقك قبل بدء المواجهة.'
                              : strings.languageCode == 'fr'
                                  ? 'En attente de ton ami avant de commencer.'
                                  : 'Waiting for your friend to join before starting.',
                          style: const TextStyle(color: mindMuted, fontSize: 11),
                        ),
                      ),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _busy || (snapshot?.participants.length ?? 0) < 2 ? null : _startRoom,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(strings.t('liveRoomStart')),
                      ),
                    ),
                  ],
                  if (snapshot?.status == 'active' && _shouldCurrentPlayerAnswer()) ...[
                    Text(strings.t('liveRoomActive'), style: const TextStyle(color: mindGold, fontSize: 11)),
                    if (_shouldCurrentPlayerAnswer()) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: _busy || _openingQuiz ? null : _openQuiz,
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(
                            strings.languageCode == 'ar'
                                ? 'استئناف الجولة'
                                : strings.languageCode == 'fr'
                                    ? 'Reprendre la partie'
                                    : 'Resume round',
                          ),
                        ),
                      ),
                    ],
                  ],
                  if (snapshot != null && snapshot.finalReport != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      '${strings.languageCode == 'ar' ? 'نتيجة المواجهة' : strings.languageCode == 'fr' ? 'Résultat du duel' : 'Duel result'}: ${snapshot.finalReport?['score'] ?? '—'}%',
                      style: const TextStyle(color: mindGold, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 12),
                    for (final reveal in snapshot.revealedQuestions) ...[
                      Builder(builder: (context) {
                        final index = reveal['questionIndex'] as int? ?? 0;
                        final questionId = index < snapshot.questionIds.length
                            ? snapshot.questionIds[index]
                            : '';
                        final matches = mindMatchQuestions.where((item) => item.id == questionId);
                        final question = matches.isEmpty ? null : matches.first;
                        final localized = question == null
                            ? null
                            : localizedQuestion(question, strings.languageCode);
                        final hostAnswer = reveal['hostAnswer'] as int? ?? -1;
                        final playerAnswer = reveal['participantAnswer'] as int? ?? -1;
                        final matched = hostAnswer == playerAnswer;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: mindSurfaceRaised,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(color: const Color(0xFF493B60)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${index + 1}. ${localized?.prompt ?? questionId}',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 6),
                                Text(
                                  '${strings.languageCode == 'ar' ? 'المضيف' : strings.languageCode == 'fr' ? 'Hôte' : 'Host'}: ${hostAnswer >= 0 && localized != null && hostAnswer < localized.options.length ? localized.options[hostAnswer] : hostAnswer + 1}',
                                  style: const TextStyle(color: mindMuted, fontSize: 10),
                                ),
                                Text(
                                  '${strings.languageCode == 'ar' ? 'اللاعب' : strings.languageCode == 'fr' ? 'Joueur' : 'Player'}: ${playerAnswer >= 0 && localized != null && playerAnswer < localized.options.length ? localized.options[playerAnswer] : playerAnswer + 1}',
                                  style: const TextStyle(color: mindMuted, fontSize: 10),
                                ),
                                Text(
                                  matched
                                      ? (strings.languageCode == 'ar' ? 'تطابق' : strings.languageCode == 'fr' ? 'Correspondance' : 'Match')
                                      : (strings.languageCode == 'ar' ? 'اختلاف' : strings.languageCode == 'fr' ? 'Différence' : 'Different'),
                                  style: TextStyle(
                                    color: matched ? mindGold : mindLilac,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                  if (isHost && snapshot?.status != 'closed') ...[
                    const SizedBox(height: 8),
                    TextButton.icon(onPressed: _closeRoom, icon: const Icon(Icons.close_rounded), label: Text(strings.t('liveRoomClose'))),
                  ],
                  if (!isHost && (snapshot?.status == 'waiting' || snapshot?.status == 'completed')) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(onPressed: _busy ? null : _leaveRoom, icon: const Icon(Icons.logout_rounded), label: Text(strings.t('liveRoomLeave'))),
                  ],
                ],
              )),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _busy ? null : _reconnect,
                icon: const Icon(Icons.sync_rounded),
                label: Text(strings.t('liveRoomReconnect')),
              ),
            ],
            if (_busy) ...[
              const SizedBox(height: 14),
              const Center(child: CircularProgressIndicator()),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: mindGold, fontSize: 11)),
            ],
            if (_notice != null) ...[
              const SizedBox(height: 12),
              Text(_notice!, style: const TextStyle(color: mindMuted, fontSize: 11)),
            ],
          ],
        ),
      ),
    );
  }
}
