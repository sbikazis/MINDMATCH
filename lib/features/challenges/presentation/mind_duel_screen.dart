import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/assessment/domain/assessment_engine.dart';
import 'package:mindmatch/features/challenges/data/mind_duel_codec.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/features/realtime/data/live_room_client.dart';
import 'package:mindmatch/features/realtime/presentation/pages/live_room_screen.dart';

class MindDuelScreen extends StatefulWidget {
  const MindDuelScreen({super.key});
  @override
  State<MindDuelScreen> createState() => _MindDuelScreenState();
}

class _MindDuelScreenState extends State<MindDuelScreen> {
  static const _draftKey = 'mindmatch.mind_duel_draft.v1';
  static const FlutterSecureStorage _draftStorage = FlutterSecureStorage();
  final _code = TextEditingController();
  List<QuizQuestion> _questions = const [];
  List<int> _answers = [];
  List<int> _predictions = [];
  String? _invite;
  String? _error;
  String _stage = 'choose';
  bool _creator = true;
  bool _soloMode = false;
  bool _restoringDraft = true;

  String _copy(String en, String ar, String fr) {
    switch (Localizations.localeOf(context).languageCode) {
      case 'ar': return ar;
      case 'fr': return fr;
      default: return en;
    }
  }

  @override
  void initState() {
    super.initState();
    unawaited(_restoreDraft());
  }

  Future<void> _saveDraft() async {
    if (!mounted || !{'answer', 'predict', 'invite', 'questionReveal'}.contains(_stage)) {
      await _draftStorage.delete(key: _draftKey);
      return;
    }
    await _draftStorage.write(key: _draftKey, value: jsonEncode({
      'stage': _stage,
      'questionIds': _questions.map((question) => question.id).toList(),
      'answers': _answers,
      'predictions': _predictions,
      'current': _current,
      'creator': _creator,
      'soloMode': _soloMode,
      'code': _code.text,
      'invite': _invite,
    }));
  }

  Future<void> _restoreDraft() async {
    try {
      final raw = await _draftStorage.read(key: _draftKey);
      if (raw == null || !mounted) return;
      final value = jsonDecode(raw);
      if (value is! Map<String, dynamic>) throw const FormatException('Invalid Mind Duel draft');
      final ids = value['questionIds'];
      final answers = value['answers'];
      final predictions = value['predictions'];
      final stage = value['stage'];
      if (ids is! List || ![5, 50].contains(ids.length) ||
          !ids.every((id) => id is String) ||
          answers is! List || predictions is! List ||
          !answers.every((answer) => answer is int && answer >= 0 && answer <= 3) ||
          !predictions.every((answer) => answer is int && answer >= 0 && answer <= 3) ||
          !{'answer', 'predict', 'invite', 'questionReveal'}.contains(stage)) {
        throw const FormatException('Invalid Mind Duel draft');
      }
      final byId = {for (final question in mindMatchQuestions) question.id: question};
      final restoredQuestions = ids.cast<String>().map((id) => byId[id]).whereType<QuizQuestion>().toList();
      final roundLength = ids.length;
      if (restoredQuestions.length != roundLength ||
          answers.length > roundLength || predictions.length > roundLength) {
        throw const FormatException('Mind Duel questions are unavailable');
      }
      final restoredIndex = (value['current'] as num?)?.toInt() ?? 0;
      final isCreator = value['creator'] == true;
      final soloMode = value['soloMode'] == true;
      final invite = value['invite'] as String?;
      if (restoredIndex < 0 || restoredIndex >= roundLength) {
        throw const FormatException('Invalid Mind Duel position');
      }
      final answerCount = answers.length;
      final predictionCount = predictions.length;
      final validState = stage == 'answer'
          ? isCreator && answerCount >= restoredIndex && answerCount <= restoredIndex + 1
          : stage == 'predict'
              ? !isCreator && answerCount == roundLength &&
                  predictionCount >= restoredIndex && predictionCount <= restoredIndex + 1
              : stage == 'questionReveal'
                  ? !isCreator && answerCount == roundLength &&
                      predictionCount == restoredIndex + 1
                  : stage == 'invite' && isCreator && answerCount == roundLength &&
                      invite != null &&
                      (roundLength == 50
                          ? invite.startsWith(MindDuelCodec.prefix)
                          : invite.startsWith(MindDuelCodec.legacyPrefix));
      if (!validState) throw const FormatException('Inconsistent Mind Duel draft state');
      if (!mounted) return;
      setState(() {
        _questions = restoredQuestions;
        _answers = answers.cast<int>();
        _predictions = predictions.cast<int>();
        _current = restoredIndex;
        _creator = isCreator;
        _soloMode = soloMode;
        _invite = invite;
        _code.text = value['code'] as String? ?? '';
        _stage = stage as String;
      });
    } catch (_) {
      await _draftStorage.delete(key: _draftKey);
    } finally {
      if (mounted) setState(() => _restoringDraft = false);
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _beginSolo() {
    _questions = mindDuelQuestions();
    _answers = [];
    _predictions = [];
    _invite = null;
    _current = 0;
    _creator = true;
    _soloMode = true;
    setState(() { _stage = 'answer'; _error = null; });
    unawaited(_saveDraft());
  }

  void _beginCreator() {
    _questions = mindDuelQuestions();
    _answers = [];
    _predictions = [];
    _invite = null;
    _current = 0;
    _creator = true;
    _soloMode = false;
    setState(() { _stage = 'answer'; _error = null; });
    unawaited(_saveDraft());
  }

  void _beginPredictor() {
    try {
      final invitation = MindDuelCodec.decode(_code.text, mindMatchQuestions);
      _questions = invitation.questions;
      _answers = invitation.answers;
      _predictions = [];
      _creator = false;
      _soloMode = false;
      setState(() { _stage = 'predict'; _error = null; });
      unawaited(_saveDraft());
    } on FormatException catch (e) {
      setState(() => _error = e.message);
    }
  }

  void _select(int value) {
    setState(() {
      if (_creator) {
        if (_answers.length == _current) { _answers.add(value); } else { _answers[_current] = value; }
      } else {
        if (_predictions.length == _current) { _predictions.add(value); } else { _predictions[_current] = value; }
      }
    });
    unawaited(_saveDraft());
  }

  int _current = 0;
  void _next() {
    final selected = _creator ? _answers : _predictions;
    if (selected.length <= _current) return;
    if (_current < _questions.length - 1) {
      setState(() => _current++);
      unawaited(_saveDraft());
      return;
    }
    if (_creator && _soloMode) {
      final report = AssessmentEngine.evaluateLegacyChoices(
        assessmentId: 'mind_duel_solo',
        title: 'Mind Duel · Solo',
        questions: _questions,
        answers: _answers,
      );
      unawaited(MindMatchHistory.instance.record(
        answers: _answers,
        questionIds: _questions.map((question) => question.id).toList(growable: false),
        assessmentId: report.assessmentId,
        assessmentTitle: report.assessmentTitle,
        assessmentReport: report.toJson(),
      ));
      unawaited(MindMatchJourney.instance.complete(
        eventId: 'mind-duel-solo:${DateTime.now().microsecondsSinceEpoch}',
        activity: MindJourneyActivity.mindDuel,
        questionIds: _questions.map((question) => question.id),
      ));
      setState(() { _stage = 'soloResult'; _current = 0; });
      unawaited(_draftStorage.delete(key: _draftKey));
    } else if (_creator) {
      final report = AssessmentEngine.evaluateLegacyChoices(
        assessmentId: 'mind_duel_invitation',
        title: 'Mind Duel · Invitation creator',
        questions: _questions,
        answers: _answers,
      );
      unawaited(MindMatchHistory.instance.record(
        answers: _answers,
        questionIds: _questions.map((question) => question.id).toList(growable: false),
        assessmentId: report.assessmentId,
        assessmentTitle: report.assessmentTitle,
        assessmentReport: report.toJson(),
      ));
      unawaited(MindMatchJourney.instance.complete(
        eventId: 'mind-duel-host:${DateTime.now().microsecondsSinceEpoch}',
        activity: MindJourneyActivity.mindDuel,
        questionIds: _questions.map((question) => question.id),
      ));
      setState(() {
        _invite = MindDuelCodec.encode(_questions, _answers);
        _stage = 'invite';
        _current = 0;
      });
      unawaited(_saveDraft());
    } else {
      setState(() { _stage = 'questionReveal'; });
      unawaited(_saveDraft());
    }
  }

  void _continueAfterQuestionReveal() {
    if (_current < _questions.length - 1) {
      setState(() { _current++; _stage = 'predict'; });
      unawaited(_saveDraft());
      return;
    }
    final report = AssessmentEngine.evaluateCompatibility(
      assessmentId: 'mind_duel_invitation',
      title: 'Mind Duel · Invitation match',
      questions: _questions,
      answers: _predictions,
      otherAnswers: _answers,
    );
    unawaited(MindMatchHistory.instance.record(
      answers: _predictions,
      questionIds: _questions.map((question) => question.id).toList(growable: false),
      friendAnswers: _answers,
      assessmentId: report.assessmentId,
      assessmentTitle: report.assessmentTitle,
      overallScore: report.overallScore,
      dimensionScores: {
        for (final dimension in report.dimensions)
          dimension.key: dimension.score,
      },
      assessmentReport: report.toJson(),
    ));
    unawaited(MindMatchJourney.instance.complete(
      eventId: 'mind-duel:${_code.text.trim()}',
      activity: MindJourneyActivity.mindDuel,
      questionIds: _questions.map((question) => question.id),
    ));
    setState(() { _stage = 'reveal'; _current = 0; });
    unawaited(_draftStorage.delete(key: _draftKey));
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final rtl = lang == 'ar';
    final title = _copy('MIND DUEL', 'مواجهة العقول', 'DUEL DES ESPRITS');
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: mindBackground,
        appBar: AppBar(
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.3)),
          backgroundColor: Colors.transparent,
          actions: [IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded))],
        ),
        body: Stack(children: [
          Positioned(top: -110, right: -70, child: Container(width: 270, height: 270,
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [const Color(0xFF7957FF).withOpacity(.30), Colors.transparent])))),
          Positioned(bottom: 10, left: -100, child: Container(width: 230, height: 230,
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [const Color(0xFFF45BCB).withOpacity(.16), Colors.transparent])))),
          SafeArea(child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) => FadeTransition(opacity: animation,
              child: SlideTransition(position: Tween(begin: const Offset(0, .035), end: Offset.zero).animate(animation), child: child)),
            child: SingleChildScrollView(key: ValueKey(_stage), padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
              child: _content(lang),
            ),
          )),
        ]),
      ),
    );
  }

  Widget _content(String lang) {
    if (_restoringDraft) {
      return const Padding(
        padding: EdgeInsets.only(top: 100),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    switch (_stage) {
      case 'choose': return _choose();
      case 'answer': return _questionFlow(lang, creator: true);
      case 'predict': return _questionFlow(lang, creator: false);
      case 'invite': return _inviteView();
      case 'enter': return _enterCode();
      case 'questionReveal': return _questionReveal(lang);
      case 'reveal': return _reveal(lang);
      case 'soloResult': return _soloResult(lang);
      default: return const SizedBox.shrink();
    }
  }

  Widget _choose() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SizedBox(height: 8),
    _orbitalHero(),
    const SizedBox(height: 26),
    Text(_copy('Can you read your friend’s mind?', 'هل تستطيع توقّع اختيارات صديقك؟', 'Sauras-tu deviner les choix de ton ami ?'),
      style: const TextStyle(fontSize: 29, height: 1.12, fontWeight: FontWeight.w900)),
    const SizedBox(height: 10),
    Text(_copy('50 questions. Play solo or challenge a friend with a code.',
      '50 سؤالاً. العب منفرداً أو تحدَّ صديقاً برمز دعوة.',
      '50 questions. Joue seul ou défie un ami avec un code.'),
      style: const TextStyle(color: mindMuted, fontSize: 14, height: 1.55)),
    const SizedBox(height: 28),
    _actionCard(Icons.person_rounded, _copy('Play solo', 'العب منفرداً', 'Jouer seul'),
      _copy('Complete a 50-question personal round.', 'أكمل جولة شخصية من 50 سؤالاً.', 'Termine une session personnelle de 50 questions.'), _beginSolo, mindCyan),
    const SizedBox(height: 14),
    _actionCard(Icons.bolt_rounded, _copy('Create an invite', 'أنشئ دعوة', 'Créer une invitation'),
      _copy('Answer 50 questions, then share your code.', 'أجب عن 50 سؤالاً ثم شارك رمزك.', 'Réponds à 50 questions puis partage ton code.'), _beginCreator, mindPurple),
    const SizedBox(height: 14),
    _actionCard(Icons.auto_awesome_rounded, _copy('I have an offline code', 'لديّ رمز دعوة غير متصل', 'J’ai un code hors ligne'),
      _copy('Answer the same 50 questions and compare on this device.', 'أجب عن الأسئلة الخمسين نفسها وقارن النتائج على هذا الجهاز.', 'Réponds aux mêmes 50 questions et compare sur cet appareil.'), () => setState(() { _stage = 'enter'; }), const Color(0xFFF45BCB)),
    const SizedBox(height: 14),
    _actionCard(Icons.groups_rounded, _copy('Live duel with a friend', 'مواجهة مباشرة مع صديق', 'Duel en direct avec un ami'),
      LiveRoomClient.isConfigured
          ? _copy('Invite by room code. Answer together and reveal each question.', 'ادعُ صديقك برمز غرفة، وأجيبا معاً واكشفا كل سؤال بعد الإجابتين.', 'Invite un ami avec un code. Répondez ensemble et révélez chaque question.')
          : _copy('Live rooms are unavailable until the room server is configured.', 'المواجهات المباشرة غير متاحة حتى إعداد خادم الغرف.', 'Les duels en direct seront disponibles après la configuration du serveur.'),
      () {
        if (!LiveRoomClient.isConfigured) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(_copy(
              'Live rooms are not configured yet.',
              'خادم المواجهات المباشرة غير مُعدّ بعد.',
              'Le serveur des duels en direct n’est pas encore configuré.',
            )),
          ));
          return;
        }
        final questions = mindDuelQuestions();
        Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => LiveRoomScreen(
            hostQuestionIds: questions.map((question) => question.id).toList(growable: false),
          ),
        ));
      }, mindCyan, key: const Key('live-duel-card')),
    if (_stage == 'enter') const SizedBox.shrink(),
  ]);


  Widget _enterCode() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SizedBox(height: 28),
    const Icon(Icons.qr_code_2_rounded, size: 54, color: mindLilac),
    const SizedBox(height: 18),
    Text(_copy('Enter your friend’s code', 'أدخل رمز صديقك', 'Saisis le code de ton ami'),
      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
    const SizedBox(height: 12),
    Text(_copy('You will answer the same 50 questions before the comparison.',
      'ستجيب عن الأسئلة الخمسين نفسها قبل المقارنة.',
      'Tu répondras aux mêmes 50 questions avant la comparaison.'),
      style: const TextStyle(color: mindMuted, height: 1.5)),
    const SizedBox(height: 22),
    TextField(controller: _code, autocorrect: false, textCapitalization: TextCapitalization.characters,
      decoration: InputDecoration(
        hintText: 'MD2-…',
        filled: true, fillColor: mindSurface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: mindBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: mindBorder)),
        errorText: _error,
      )),
    const SizedBox(height: 14),
    SizedBox(width: double.infinity, height: 52, child: FilledButton(
      onPressed: _beginPredictor,
      child: Text(_copy('Continue', 'متابعة', 'Continuer')),
    )),
    TextButton(onPressed: () { setState(() { _stage = 'choose'; _error = null; }); unawaited(_draftStorage.delete(key: _draftKey)); },
      child: Text(_copy('Back', 'رجوع', 'Retour'))),
  ]);

  Widget _orbitalHero() => Center(child: SizedBox(height: 190, child: Stack(alignment: Alignment.center, children: [
    Container(width: 166, height: 166, decoration: BoxDecoration(shape: BoxShape.circle,
      border: Border.all(color: const Color(0xFF8B72FF).withOpacity(.28), width: 1.4))),
    Container(width: 124, height: 124, decoration: BoxDecoration(shape: BoxShape.circle,
      gradient: const RadialGradient(colors: [Color(0xFF47317B), Color(0xFF17132C)]),
      boxShadow: [BoxShadow(color: mindPurple.withOpacity(.32), blurRadius: 38, spreadRadius: 4)]),
      child: const Icon(Icons.psychology_alt_rounded, size: 64, color: Color(0xFFE2D7FF))),
    Positioned(left: 28, top: 34, child: _planet(const Color(0xFFF45BCB), Icons.person_rounded)),
    Positioned(right: 24, bottom: 35, child: _planet(const Color(0xFF53DDF2), Icons.person_outline_rounded)),
    Positioned(right: 43, top: 22, child: const Icon(Icons.auto_awesome, color: mindGold, size: 19)),
    Positioned(left: 46, bottom: 18, child: const Icon(Icons.star_rounded, color: Color(0xFFB8A5FF), size: 17)),
  ])));

  Widget _planet(Color color, IconData icon) => Container(width: 43, height: 43,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(.18),
      border: Border.all(color: color.withOpacity(.8)), boxShadow: [BoxShadow(color: color.withOpacity(.22), blurRadius: 18)]),
    child: Icon(icon, color: color, size: 22));

  Widget _actionCard(IconData icon, String title, String subtitle, VoidCallback onTap, Color accent, {Key? key}) =>
    Material(color: mindSurface, borderRadius: BorderRadius.circular(22), child: InkWell(
      key: key, borderRadius: BorderRadius.circular(22), onTap: onTap,
      child: Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22), border: Border.all(color: accent.withOpacity(.36))),
        child: Row(children: [
          Container(width: 50, height: 50, decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(colors: [accent.withOpacity(.32), accent.withOpacity(.08)])),
            child: Icon(icon, color: accent, size: 26)),
          const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: mindMuted, fontSize: 12)),
          ])), const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: mindMuted),
        ]),
      ),
    ));

  Widget _questionFlow(String lang, {required bool creator}) {
    final question = _questions[_current];
    final localized = localizedQuestion(question, lang);
    final selected = creator ? (_answers.length > _current ? _answers[_current] : -1)
      : (_predictions.length > _current ? _predictions[_current] : -1);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(
      value: (_current + 1) / _questions.length, minHeight: 6,
      backgroundColor: mindBorder, valueColor: const AlwaysStoppedAnimation<Color>(mindPurple))),
      const SizedBox(height: 25),
      Text(creator ? _copy('YOUR ANSWER', 'إجابتك أنت', 'TA RÉPONSE') : _copy('YOUR PREDICTION', 'توقّعك', 'TA PRÉDICTION'),
        style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
      const SizedBox(height: 12),
      Text(localized.prompt, style: const TextStyle(fontSize: 25, height: 1.2, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      Text('${_current + 1} / ${_questions.length}', style: const TextStyle(color: mindMuted, fontWeight: FontWeight.w700)),
      const SizedBox(height: 22),
      ...List.generate(localized.options.length, (i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AnimatedContainer(duration: const Duration(milliseconds: 180), decoration: BoxDecoration(
          color: selected == i ? mindPurple.withOpacity(.18) : mindSurface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: selected == i ? mindLilac : mindBorder, width: selected == i ? 1.5 : 1)),
          child: ListTile(onTap: () => _select(i), minVerticalPadding: 8,
            leading: CircleAvatar(radius: 14, backgroundColor: selected == i ? mindPurple : mindSurfaceRaised,
              child: Text(String.fromCharCode(65 + i), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
            title: Text(localized.options[i], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            trailing: selected == i ? const Icon(Icons.check_circle_rounded, color: mindLilac) : null),
        ),
      )),
      const SizedBox(height: 16),
      SizedBox(width: double.infinity, height: 54, child: FilledButton(
        onPressed: selected < 0 ? null : _next,
        child: Text(_current == _questions.length - 1 ? _copy('Finish', 'إنهاء', 'Terminer') : _copy('Continue', 'متابعة', 'Continuer')),
      )),
    ]);
  }

  Widget _inviteView() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SizedBox(height: 24), const Icon(Icons.mark_email_read_rounded, size: 48, color: mindSuccess),
    const SizedBox(height: 18),
    Text(_copy('Your duel is ready', 'مواجهتك جاهزة', 'Ton duel est prêt'), style: const TextStyle(fontSize: 29, fontWeight: FontWeight.w900)),
    const SizedBox(height: 10),
    Text(_copy('Send this code to your friend. They answer the same 50 questions and see the comparison on their device. This offline code does not sync results back to you.',
      'أرسل الرمز إلى صديقك. سيجيب عن الأسئلة الخمسين ويرى المقارنة على جهازه. هذا الرمز غير المتصل لا يعيد النتائج إليك.',
      'Envoie ce code à ton ami. Il répond aux 50 questions et voit la comparaison sur son appareil. Ce code hors ligne ne synchronise pas les résultats vers toi.'),
      style: const TextStyle(color: mindMuted, height: 1.5)),
    const SizedBox(height: 24),
    Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: BoxDecoration(
      color: mindSurface, borderRadius: BorderRadius.circular(20), border: Border.all(color: mindBorder)),
      child: SelectableText(_invite ?? '', textAlign: TextAlign.center,
        style: const TextStyle(color: mindLilac, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.1))),
    const SizedBox(height: 16),
    SizedBox(width: double.infinity, height: 52, child: FilledButton.icon(
      onPressed: () async { await Clipboard.setData(ClipboardData(text: _invite ?? '')); if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_copy('Code copied', 'تم نسخ الرمز', 'Code copié')))); },
      icon: const Icon(Icons.copy_rounded), label: Text(_copy('Copy invitation code', 'نسخ رمز الدعوة', 'Copier le code')))),
    const SizedBox(height: 12),
    Text(_copy('Important: this offline code is Base64URL transport encoding, not encryption. Anyone with the code can inspect its contents.',
      'ملاحظة: هذا الرمز غير مشفّر؛ أي شخص يملكه قد يتمكن تقنياً من فحص محتواه.',
      'Important : ce code n’est pas chiffré ; toute personne qui le possède peut techniquement inspecter son contenu.'),
      style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45)),
    TextButton(onPressed: () { setState(() { _stage = 'choose'; }); unawaited(_draftStorage.delete(key: _draftKey)); }, child: Text(_copy('Back to Mind Duel', 'العودة', 'Retour'))),
  ]);


  Widget _questionReveal(String lang) {
    final localized = localizedQuestion(_questions[_current], lang);
    final actual = _answers[_current];
    final guess = _predictions[_current];
    final matched = actual == guess;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 24),
      Text(_copy('QUESTION REVEAL', 'كشف الإجابة', 'RÉVÉLATION'),
        style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
      const SizedBox(height: 10),
      Text('${_current + 1} / ${_questions.length}', style: const TextStyle(color: mindMuted, fontWeight: FontWeight.w800)),
      const SizedBox(height: 16),
      Text(localized.prompt, style: const TextStyle(fontSize: 22, height: 1.25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 18),
      Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(
        color: mindSurface, borderRadius: BorderRadius.circular(18), border: Border.all(color: mindBorder)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_copy('THEIR ANSWER', 'إجابة صديقك', 'SA RÉPONSE'), style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7), Text(localized.options[actual], style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Text(_copy('YOUR ANSWER', 'إجابتك', 'TA RÉPONSE'), style: const TextStyle(color: mindCyan, fontSize: 10, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7), Text(localized.options[guess], style: const TextStyle(fontWeight: FontWeight.w800)),
        ])),
      const SizedBox(height: 16),
      Row(children: [Icon(matched ? Icons.check_circle_rounded : Icons.compare_arrows_rounded,
        color: matched ? mindSuccess : mindGold), const SizedBox(width: 9), Expanded(child: Text(
        matched ? _copy('You matched on this question.', 'تطابقتما في هذا السؤال.', 'Vos réponses concordent.')
          : _copy('You chose differently. Keep going!', 'اخترتما إجابتين مختلفتين. تابع!', 'Vos choix diffèrent. Continue !'),
        style: const TextStyle(fontWeight: FontWeight.w800))),]),
      const SizedBox(height: 20),
      SizedBox(width: double.infinity, height: 52, child: FilledButton(
        onPressed: _continueAfterQuestionReveal,
        child: Text(_current == _questions.length - 1
          ? _copy('See final report', 'عرض التقرير النهائي', 'Voir le rapport final')
          : _copy('Next question', 'السؤال التالي', 'Question suivante')),
      )),
    ]);
  }

  Widget _soloResult(String lang) {
    final counts = <String, int>{};
    for (var i = 0; i < _questions.length; i++) {
      counts.update(_questions[i].category, (value) => value + 1, ifAbsent: () => 1);
    }
    final categories = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 22),
      Center(child: Column(children: [
        const Icon(Icons.psychology_alt_rounded, color: mindGold, size: 64),
        const SizedBox(height: 12),
        Text(_copy('50 QUESTIONS COMPLETED', 'أكملت 50 سؤالاً', '50 QUESTIONS TERMINÉES'),
          style: const TextStyle(color: mindGold, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(height: 8),
        Text(_copy('Your Mind Duel snapshot', 'ملخص جولتك', 'Aperçu de ta session'),
          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      ])),
      const SizedBox(height: 20),
      Text(_copy('Topics in this round', 'المحاور التي ظهرت في جولتك', 'Thèmes de cette session'),
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      ...categories.take(10).map((entry) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(
          color: mindSurface, borderRadius: BorderRadius.circular(14), border: Border.all(color: mindBorder)),
          child: Row(children: [Expanded(child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w700))),
            Text('${entry.value}', style: const TextStyle(color: mindLilac, fontWeight: FontWeight.w900))]),
        ),
      )),
      const SizedBox(height: 8),
      Text(_copy('Your answers are saved in Activity. This is a reflection snapshot, not a validated personality assessment.',
        'حُفظت إجاباتك في قسم النشاط. هذا ملخص للتأمل وليس تقييماً علمياً معتمداً للشخصية.',
        'Tes réponses sont enregistrées dans Activité. Cet aperçu invite à la réflexion, sans constituer une évaluation validée de la personnalité.'),
        style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5)),
      const SizedBox(height: 16),
      SizedBox(width: double.infinity, height: 52, child: FilledButton.icon(
        onPressed: () => setState(() { _stage = 'choose'; _current = 0; _soloMode = false; }),
        icon: const Icon(Icons.replay_rounded), label: Text(_copy('Play again', 'العب مجدداً', 'Rejouer')))),
    ]);
  }

  Widget _reveal(String lang) {
    final correct = MindDuelCodec.score(_answers, _predictions);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 20), Center(child: Container(width: 150, height: 150,
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: const RadialGradient(colors: [Color(0xFF523B91), Color(0xFF17132A)]),
          boxShadow: [BoxShadow(color: mindPurple.withOpacity(.28), blurRadius: 40, spreadRadius: 5)]),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$correct/${_questions.length}', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: mindGold)),
          Text(_copy('CORRECT', 'صحيح', 'JUSTES'), style: const TextStyle(fontSize: 10, letterSpacing: 1.4, color: mindLilac, fontWeight: FontWeight.w900)),
        ]))),
      const SizedBox(height: 24),
      Text(_copy('How well do you know them?', 'إلى أي حد تعرف صديقك؟', 'À quel point connais-tu ton ami ?'),
        style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 16),
      ...List.generate(_questions.length, (i) {
        final q = localizedQuestion(_questions[i], lang);
        final match = _answers[i] == _predictions[i];
        return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(17),
            border: Border.all(color: match ? mindSuccess.withOpacity(.55) : mindBorder)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${(i + 1).toString().padLeft(2, '0')} · ${q.prompt}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
            const SizedBox(height: 9),
            Row(children: [
              Expanded(child: Text('${_copy('THEIR PICK', 'اختياره', 'SON CHOIX')}: ${q.options[_answers[i]]}', style: const TextStyle(color: mindLilac, fontSize: 11))),
              Icon(match ? Icons.check_circle_rounded : Icons.compare_arrows_rounded, color: match ? mindSuccess : mindGold, size: 18),
            ]),
            const SizedBox(height: 5),
            Text('${_copy('YOUR GUESS', 'توقعك', 'TON CHOIX')}: ${q.options[_predictions[i]]}', style: const TextStyle(color: mindMuted, fontSize: 11)),
          ]),
        );
      }),
      const SizedBox(height: 12),
      SizedBox(width: double.infinity, height: 52, child: FilledButton.icon(
        onPressed: () => setState(() { _stage = 'choose'; _current = 0; _soloMode = false; }),
        icon: const Icon(Icons.replay_rounded), label: Text(_copy('Play another duel', 'ابدأ مواجهة أخرى', 'Nouveau duel')))),
    ]);
  }
}
