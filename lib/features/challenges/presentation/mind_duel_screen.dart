import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/challenges/data/mind_duel_codec.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';

class MindDuelScreen extends StatefulWidget {
  const MindDuelScreen({super.key});
  @override
  State<MindDuelScreen> createState() => _MindDuelScreenState();
}

class _MindDuelScreenState extends State<MindDuelScreen> {
  final _code = TextEditingController();
  List<QuizQuestion> _questions = const [];
  List<int> _answers = [];
  List<int> _predictions = [];
  String? _invite;
  String? _error;
  String _stage = 'choose';
  bool _creator = true;

  String _copy(String en, String ar, String fr) {
    switch (Localizations.localeOf(context).languageCode) {
      case 'ar': return ar;
      case 'fr': return fr;
      default: return en;
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _beginCreator() {
    final pool = dailyQuestions(DateTime.now());
    _questions = pool.take(5).toList(growable: false);
    _answers = [];
    _predictions = [];
    _invite = null;
    _current = 0;
    _creator = true;
    setState(() { _stage = 'answer'; _error = null; });
  }

  void _beginPredictor() {
    try {
      final invitation = MindDuelCodec.decode(_code.text, mindMatchQuestions);
      _questions = invitation.questions;
      _answers = invitation.answers;
      _predictions = [];
      _creator = false;
      setState(() { _stage = 'predict'; _error = null; });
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
  }

  int _current = 0;
  void _next() {
    final selected = _creator ? _answers : _predictions;
    if (selected.length <= _current) return;
    if (_current < 4) {
      setState(() => _current++);
      return;
    }
    if (_creator) {
      setState(() {
        _invite = MindDuelCodec.encode(_questions, _answers);
        _stage = 'invite';
        _current = 0;
      });
    } else {
      setState(() { _stage = 'reveal'; _current = 0; });
      unawaited(MindMatchJourney.instance.complete(
        eventId: 'mind-duel:${_code.text.trim()}',
        activity: MindJourneyActivity.mindDuel,
        questionIds: _questions.map((question) => question.id),
      ));
    }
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
    switch (_stage) {
      case 'choose': return _choose();
      case 'answer': return _questionFlow(lang, creator: true);
      case 'predict': return _questionFlow(lang, creator: false);
      case 'invite': return _inviteView();
      case 'enter': return _enterCode();
      case 'reveal': return _reveal(lang);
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
    Text(_copy('Five questions. One prediction duel. A reveal you will want to share.',
      'خمسة أسئلة. تحدٍ واحد. ونتيجة تستحق المشاركة.',
      'Cinq questions. Un duel de prédiction. Une révélation à partager.'),
      style: const TextStyle(color: mindMuted, fontSize: 14, height: 1.55)),
    const SizedBox(height: 28),
    _actionCard(Icons.bolt_rounded, _copy('Create a duel', 'أنشئ مواجهة', 'Créer un duel'),
      _copy('Answer first, then challenge a friend.', 'أجب أولاً ثم تحدَّ صديقاً.', 'Réponds, puis défie un ami.'), _beginCreator, mindPurple),
    const SizedBox(height: 14),
    _actionCard(Icons.auto_awesome_rounded, _copy('I have a code', 'لديّ رمز دعوة', 'J’ai un code'),
      _copy('Predict their five answers.', 'توقّع إجاباتهم الخمس.', 'Devine ses cinq réponses.'), () => setState(() { _stage = 'enter'; }), const Color(0xFFF45BCB)),
    if (_stage == 'enter') const SizedBox.shrink(),
  ]);


  Widget _enterCode() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SizedBox(height: 28),
    const Icon(Icons.qr_code_2_rounded, size: 54, color: mindLilac),
    const SizedBox(height: 18),
    Text(_copy('Enter your friend’s code', 'أدخل رمز صديقك', 'Saisis le code de ton ami'),
      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
    const SizedBox(height: 12),
    Text(_copy('You will answer five predictions before the reveal.',
      'ستتوقع خمس إجابات قبل كشف النتيجة.',
      'Tu devineras cinq réponses avant la révélation.'),
      style: const TextStyle(color: mindMuted, height: 1.5)),
    const SizedBox(height: 22),
    TextField(controller: _code, autocorrect: false, textCapitalization: TextCapitalization.characters,
      decoration: InputDecoration(
        hintText: 'MD1-…',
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
    TextButton(onPressed: () => setState(() { _stage = 'choose'; _error = null; }),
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

  Widget _actionCard(IconData icon, String title, String subtitle, VoidCallback onTap, Color accent) =>
    Material(color: mindSurface, borderRadius: BorderRadius.circular(22), child: InkWell(
      borderRadius: BorderRadius.circular(22), onTap: onTap,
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
      Row(children: List.generate(5, (i) => Expanded(child: AnimatedContainer(duration: const Duration(milliseconds: 220),
        margin: const EdgeInsetsDirectional.only(end: 6), height: 5, decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9), color: i <= _current ? mindPurple : mindBorder))))),
      const SizedBox(height: 25),
      Text(creator ? _copy('YOUR ANSWER', 'إجابتك أنت', 'TA RÉPONSE') : _copy('YOUR PREDICTION', 'توقّعك', 'TA PRÉDICTION'),
        style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
      const SizedBox(height: 12),
      Text(localized.prompt, style: const TextStyle(fontSize: 25, height: 1.2, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      Text('${_current + 1} / 5', style: const TextStyle(color: mindMuted, fontWeight: FontWeight.w700)),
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
        child: Text(_current == 4 ? _copy('Finish', 'إنهاء', 'Terminer') : _copy('Continue', 'متابعة', 'Continuer')),
      )),
    ]);
  }

  Widget _inviteView() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SizedBox(height: 24), const Icon(Icons.mark_email_read_rounded, size: 48, color: mindSuccess),
    const SizedBox(height: 18),
    Text(_copy('Your duel is ready', 'مواجهتك جاهزة', 'Ton duel est prêt'), style: const TextStyle(fontSize: 29, fontWeight: FontWeight.w900)),
    const SizedBox(height: 10),
    Text(_copy('Send this code to your friend. Their answers stay hidden until they finish all five predictions.',
      'أرسل هذا الرمز إلى صديقك. ستبقى إجاباتك مخفية في الواجهة حتى ينهي توقعاته الخمسة.',
      'Envoie ce code à ton ami. Tes réponses restent masquées dans l’interface jusqu’à ses cinq prédictions.'),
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
    TextButton(onPressed: () => setState(() { _stage = 'choose'; }), child: Text(_copy('Back to Mind Duel', 'العودة', 'Retour'))),
  ]);

  Widget _reveal(String lang) {
    final correct = MindDuelCodec.score(_answers, _predictions);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 20), Center(child: Container(width: 150, height: 150,
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: const RadialGradient(colors: [Color(0xFF523B91), Color(0xFF17132A)]),
          boxShadow: [BoxShadow(color: mindPurple.withOpacity(.28), blurRadius: 40, spreadRadius: 5)]),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$correct/5', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: mindGold)),
          Text(_copy('CORRECT', 'صحيح', 'JUSTES'), style: const TextStyle(fontSize: 10, letterSpacing: 1.4, color: mindLilac, fontWeight: FontWeight.w900)),
        ]))),
      const SizedBox(height: 24),
      Text(_copy('How well do you know them?', 'إلى أي حد تعرف صديقك؟', 'À quel point connais-tu ton ami ?'),
        style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 16),
      ...List.generate(5, (i) {
        final q = localizedQuestion(_questions[i], lang);
        final match = _answers[i] == _predictions[i];
        return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(17),
            border: Border.all(color: match ? mindSuccess.withOpacity(.55) : mindBorder)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('0${i + 1} · ${q.prompt}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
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
        onPressed: () => setState(() { _stage = 'choose'; _current = 0; }),
        icon: const Icon(Icons.replay_rounded), label: Text(_copy('Play another duel', 'ابدأ مواجهة أخرى', 'Nouveau duel')))),
    ]);
  }
}
