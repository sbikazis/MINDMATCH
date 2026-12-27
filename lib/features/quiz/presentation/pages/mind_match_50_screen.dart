import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mindmatch/core/assessment/assessment_record.dart';
import 'package:mindmatch/core/assessment/local_assessment_repository.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/quiz/data/mind_match_50_challenge_codec.dart';
import 'package:mindmatch/features/quiz/data/mind_match_50_progress.dart';
import 'package:mindmatch/features/quiz/domain/models/mind_match_50_catalog.dart';

class MindMatch50Screen extends StatefulWidget {
  const MindMatch50Screen({super.key});
  @override
  State<MindMatch50Screen> createState() => _MindMatch50ScreenState();
}

class _MindMatch50ScreenState extends State<MindMatch50Screen> {
  final _code = TextEditingController();
  List<int> _answers = [];
  List<int>? _other;
  int _index = 0;
  int _selected = -1;
  String _sessionMode = 'solo';
  String _stage = 'choose';
  String? _invite;
  String? _error;
  bool _busy = false;

  String t(String en, String ar, String fr) =>
      switch (Localizations.localeOf(context).languageCode) {
        'ar' => ar, 'fr' => fr, _ => en,
      };

  @override
  void initState() {
    super.initState();
    unawaited(_restore());
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    final saved = await MindMatch50ProgressStore.instance.load();
    if (!mounted || saved == null || saved.answers.isEmpty || saved.answers.length >= 50) return;
    final resume = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: mindSurfaceRaised,
        title: Text(t('Resume your test?', 'استكمال الاختبار؟', 'Reprendre le test ?')),
        content: Text(t(
          'You have ' + saved.answers.length.toString() + ' saved answers.',
          'لديك ' + saved.answers.length.toString() + ' إجابة محفوظة.',
          'Tu as ' + saved.answers.length.toString() + ' réponses enregistrées.',
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('Start over', 'ابدأ من جديد', 'Recommencer'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t('Resume', 'استكمال', 'Reprendre'))),
        ],
      ),
    );
    if (!mounted) return;
    if (resume == true) {
      setState(() {
        _answers = [...saved.answers];
        _other = saved.otherAnswers;
        _sessionMode = saved.mode;
        _index = _answers.length;
        _stage = 'question';
      });
    } else {
      await MindMatch50ProgressStore.instance.clear();
    }
  }

  void _start({String mode = 'solo', List<int>? other}) {
    setState(() {
      _sessionMode = mode; _other = other; _answers = []; _index = 0;
      _selected = -1; _error = null; _stage = 'question';
    });
  }

  Future<void> _join() async {
    try {
      final challenge = MindMatch50ChallengeCodec.decode(_code.text);
      _start(mode: 'join', other: challenge.answers);
    } on FormatException catch (e) {
      setState(() => _error = e.message);
    }
  }

  Future<void> _compareCode() async {
    try {
      final challenge = MindMatch50ChallengeCodec.decode(_code.text);
      if (_answers.length != 50) throw const FormatException('Complete your test first.');
      setState(() { _other = challenge.answers; _stage = 'report'; _error = null; });
      await _saveResult();
    } on FormatException catch (e) {
      setState(() => _error = e.message);
    }
  }

  Future<void> _choose(int value) async {
    if (_busy) return;
    setState(() {
      _selected = value;
      if (_answers.length == _index) { _answers.add(value); } else { _answers[_index] = value; }
    });
    await MindMatch50ProgressStore.instance.save(_answers, mode: _sessionMode, otherAnswers: _other);
  }

  Future<void> _next() async {
    if (_selected < 0 || _busy) return;
    if (_index < 49) {
      setState(() { _index++; _selected = _answers.length > _index ? _answers[_index] : -1; });
      return;
    }
    setState(() => _busy = true);
    try {
      await MindMatch50ProgressStore.instance.clear();
      if (_sessionMode == 'create') {
        _invite = MindMatch50ChallengeCodec.encode(_answers);
        await _saveResult();
        setState(() => _stage = 'invite');
      } else {
        setState(() => _stage = 'report');
        await _saveResult();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Map<String, int> _totals() {
    final values = <MindMatchDimension, int>{for (final d in MindMatchDimension.values) d: 0};
    for (var i = 0; i < _answers.length; i++) {
      for (final e in mindMatch50Questions[i].options[_answers[i]].profile.entries) {
        values[e.key] = (values[e.key] ?? 0) + e.value;
      }
    }
    return {for (final e in values.entries) e.key.name: e.value};
  }

  MindMatchComparisonReport? get _report {
    if (_other == null || _answers.length != 50 || _other!.length != 50) return null;
    final a = [for (var i = 0; i < 50; i++) MindMatchAnswer(questionId: mindMatch50Questions[i].id, optionIndex: _answers[i])];
    final b = [for (var i = 0; i < 50; i++) MindMatchAnswer(questionId: mindMatch50Questions[i].id, optionIndex: _other![i])];
    return compareMindMatchAnswers(a, b);
  }

  Future<void> _saveResult() async {
    if (_answers.length != 50) return;
    final report = _report;
    final now = DateTime.now();
    await LocalAssessmentRepository.instance.save(AssessmentRecord(
      id: 'mind-match-50:' + now.microsecondsSinceEpoch.toString(),
      assessmentId: 'mind_match_50',
      completedAt: now,
      questionIds: mindMatch50Questions.map((q) => q.id).toList(),
      answers: _answers,
      reportData: {
        'mode': _sessionMode, 'dimensionTotals': _totals(),
        if (_other != null) 'otherAnswers': _other,
        if (report != null) 'matchPercent': report.matchPercent,
        if (report != null) 'sameChoiceCount': report.sameChoiceCount,
      },
    ));
  }

  String _dimension(MindMatchDimension d) => switch (d) {
    MindMatchDimension.connection => t('Connection', 'التواصل والارتباط', 'Connexion'),
    MindMatchDimension.curiosity => t('Curiosity', 'الفضول', 'Curiosité'),
    MindMatchDimension.communication => t('Communication', 'التواصل', 'Communication'),
    MindMatchDimension.decisionMaking => t('Decision-making', 'اتخاذ القرار', 'Décision'),
    MindMatchDimension.adventure => t('Adventure', 'المغامرة', 'Aventure'),
    MindMatchDimension.structure => t('Structure', 'التنظيم', 'Structure'),
    MindMatchDimension.empathy => t('Empathy', 'التعاطف', 'Empathie'),
    MindMatchDimension.ambition => t('Ambition', 'الطموح', 'Ambition'),
    MindMatchDimension.imagination => t('Imagination', 'الخيال', 'Imagination'),
    MindMatchDimension.lifestyle => t('Lifestyle', 'نمط الحياة', 'Mode de vie'),
  };

  String _category(String c) {
    const ar = {'Connection':'التواصل والارتباط','Communication':'التواصل','Curiosity':'الفضول','Decisions':'اتخاذ القرار','Adventure':'المغامرة','Structure':'التنظيم','Empathy':'التعاطف','Ambition':'الطموح','Imagination':'الخيال','Lifestyle':'نمط الحياة'};
    const fr = {'Connection':'Connexion','Communication':'Communication','Curiosity':'Curiosité','Decisions':'Décision','Adventure':'Aventure','Structure':'Structure','Empathy':'Empathie','Ambition':'Ambition','Imagination':'Imagination','Lifestyle':'Mode de vie'};
    final lang = Localizations.localeOf(context).languageCode;
    return lang == 'ar' ? (ar[c] ?? c) : lang == 'fr' ? (fr[c] ?? c) : c;
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Localizations.localeOf(context).languageCode == 'ar';
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: mindBackground,
        appBar: AppBar(
          title: Text(t('MIND COMPATIBILITY', 'توافق العقول', 'COMPATIBILITÉ MENTALE'),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
          backgroundColor: mindBackground,
          actions: [if (_stage != 'choose') IconButton(onPressed: () => setState(() => _stage = 'choose'), icon: const Icon(Icons.close_rounded))],
        ),
        body: SafeArea(child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: switch (_stage) {
            'choose' => _chooseView(),
            'join' => _joinView(),
            'question' => _questionView(),
            'invite' => _inviteView(),
            'report' => _reportView(),
            _ => const SizedBox.shrink(),
          },
        )),
      ),
    );
  }

  Widget _chooseView() => ListView(key: const ValueKey('choose'), padding: const EdgeInsets.all(22), children: [
    const SizedBox(height: 18),
    Container(height: 170, decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(23),
      gradient: const LinearGradient(colors: [Color(0xFF49336C), Color(0xFF17132B)]),
      border: Border.all(color: const Color(0xFF7656A7))),
      child: const Center(child: Icon(Icons.psychology_alt_rounded, color: Color(0xFFE3D8FF), size: 80))),
    const SizedBox(height: 22),
    Text(t('See how your minds connect.', 'اكتشف كيف تلتقي طريقة تفكيركما.', 'Découvrez comment vos esprits se rejoignent.'),
      style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
    const SizedBox(height: 8),
    Text(t('A 50-question reflection on communication, empathy, curiosity, decisions and everyday preferences.',
      'خمسون سؤالاً حول التواصل والتعاطف والفضول والقرارات والتفضيلات اليومية.',
      '50 questions sur la communication, l’empathie, la curiosité, les décisions et les préférences quotidiennes.'),
      style: const TextStyle(color: mindMuted, height: 1.5)),
    const SizedBox(height: 20),
    _mode(Icons.person_rounded, t('Play solo','اللعب الفردي','Jouer en solo'),
      t('Explore your own thinking profile.','اكتشف ملف طريقة تفكيرك.','Explore ton profil de réflexion.'), () => _start(), mindPurple),
    const SizedBox(height: 11),
    _mode(Icons.add_link_rounded, t('Create an invitation','إنشاء دعوة','Créer une invitation'),
      t('Answer first, then share a code.','أجب أولاً ثم شارك الرمز.','Réponds, puis partage un code.'), () => _start(mode: 'create'), mindGold),
    const SizedBox(height: 11),
    _mode(Icons.key_rounded, t('Join with a code','الانضمام برمز','Rejoindre avec un code'),
      t('Answer the same 50 questions as your friend.','أجب عن الأسئلة الخمسين نفسها.','Réponds aux mêmes 50 questions.'), () => setState(() { _stage = 'join'; _error = null; }), const Color(0xFF72D8C8)),
    const SizedBox(height: 18),
    Text(t('Live two-device synchronization is not yet connected to this 50-question flow. Invitation codes currently provide an offline comparison.',
      'المزامنة المباشرة بين جهازين لم تُربط بعد بهذا الاختبار. رموز الدعوة تتيح حالياً مقارنة دون اتصال مباشر.',
      'La synchronisation en direct entre deux appareils n’est pas encore reliée à ce test. Les codes permettent une comparaison hors ligne.'),
      style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.5)),
  ]);

  Widget _joinView() => ListView(key: const ValueKey('join'), padding: const EdgeInsets.all(22), children: [
    const SizedBox(height: 28),
    const Icon(Icons.key_rounded, size: 48, color: mindLilac),
    const SizedBox(height: 18),
    Text(t('Enter the invitation code','أدخل رمز الدعوة','Saisis le code d’invitation'), style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
    const SizedBox(height: 14),
    TextField(controller: _code, autocorrect: false, decoration: InputDecoration(
      hintText: 'MM50-…', filled: true, fillColor: mindSurface, errorText: _error,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
    const SizedBox(height: 14),
    SizedBox(height: 52, child: FilledButton(
      onPressed: _sessionMode == 'create' && _answers.length == 50 ? _compareCode : _join,
      child: Text(_sessionMode == 'create' && _answers.length == 50
        ? t('Compare friend’s response','قارن إجابة صديقك','Comparer la réponse de ton ami')
        : t('Continue','متابعة','Continuer')))),
    TextButton(onPressed: () => setState(() => _stage = 'choose'), child: Text(t('Back','رجوع','Retour'))),
  ]);

  Widget _questionView() {
    final q = mindMatch50Questions[_index];
    final selected = _answers.length > _index ? _answers[_index] : _selected;
    final progress = (_index + 1) / 50;
    return Column(key: const ValueKey('question'), crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 10), child: Row(children: [
        Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(
          value: progress, minHeight: 8, backgroundColor: mindSurfaceRaised, color: mindPurple))),
        const SizedBox(width: 12),
        Text((_index + 1).toString() + ' / 50', style: const TextStyle(color: mindLilac, fontWeight: FontWeight.w900)),
      ])),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 22), child: Row(children: [
        Expanded(child: Text(_category(q.category), style: const TextStyle(color: mindGold, fontWeight: FontWeight.w900, fontSize: 11))),
        Text((progress * 100).round().toString() + '%', style: const TextStyle(color: mindMuted, fontSize: 11)),
      ])),
      const SizedBox(height: 17),
      Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(22, 0, 22, 12), children: [
        Text(q.prompt, style: const TextStyle(fontSize: 25, height: 1.28, fontWeight: FontWeight.w900)),
        const SizedBox(height: 9),
        Text(t('Choose what feels most like you. There are no right or wrong answers.',
          'اختر ما يعبّر عنك أكثر. لا توجد إجابة صحيحة أو خاطئة.',
          'Choisis ce qui te correspond. Il n’y a pas de bonne ou mauvaise réponse.'),
          style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.5)),
        const SizedBox(height: 20),
        ...List.generate(4, (i) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Material(
          color: selected == i ? const Color(0xFF35264F) : mindSurface,
          borderRadius: BorderRadius.circular(17),
          child: InkWell(onTap: () => _choose(i), borderRadius: BorderRadius.circular(17),
            child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17), border: Border.all(color: selected == i ? mindPurple : mindBorder)),
              child: Row(children: [
                CircleAvatar(radius: 15, backgroundColor: selected == i ? mindPurple : mindSurfaceRaised,
                  child: Text(String.fromCharCode(65+i), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
                const SizedBox(width: 12),
                Expanded(child: Text(q.options[i].label, style: const TextStyle(fontSize: 13, height: 1.4))),
                if (selected == i) const Icon(Icons.check_circle_rounded, color: mindLilac),
              ])),
          ),
        ))),
      ])),
      Padding(padding: const EdgeInsets.fromLTRB(22, 8, 22, 18), child: SizedBox(height: 54, width: double.infinity,
        child: FilledButton(onPressed: selected < 0 || _busy ? null : _next,
          child: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : Text(_index == 49 ? t('Finish test','إنهاء الاختبار','Terminer') : t('Continue','متابعة','Continuer'))))),
    ]);
  }

  Widget _inviteView() => ListView(key: const ValueKey('invite'), padding: const EdgeInsets.all(22), children: [
    const SizedBox(height: 30),
    const Icon(Icons.mark_email_read_rounded, size: 52, color: mindSuccess),
    const SizedBox(height: 18),
    Text(t('Your invitation is ready','دعوتك جاهزة','Ton invitation est prête'), style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
    const SizedBox(height: 10),
    Text(t('Share this code. Your friend can answer the same 50 questions on their device and receive a comparison report.',
      'شارك هذا الرمز. يستطيع صديقك الإجابة عن الأسئلة الخمسين نفسها والحصول على تقرير مقارنة.',
      'Partage ce code. Ton ami pourra répondre aux mêmes 50 questions et recevoir un rapport comparatif.'),
      style: const TextStyle(color: mindMuted, height: 1.5)),
    const SizedBox(height: 20),
    SelectableText(_invite ?? '', textAlign: TextAlign.center, style: const TextStyle(color: mindLilac, fontSize: 14, fontWeight: FontWeight.w900)),
    const SizedBox(height: 12),
    FilledButton.icon(onPressed: () async {
      await Clipboard.setData(ClipboardData(text: _invite ?? ''));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('Invitation copied','تم نسخ الدعوة','Invitation copiée'))));
    }, icon: const Icon(Icons.copy_rounded), label: Text(t('Copy invitation','نسخ الدعوة','Copier l’invitation'))),
    OutlinedButton.icon(onPressed: () => Share.share(_invite ?? ''), icon: const Icon(Icons.share_rounded), label: Text(t('Share code','مشاركة الرمز','Partager le code'))),
    const SizedBox(height: 8),
    OutlinedButton(onPressed: () => setState(() { _sessionMode = 'create'; _stage = 'join'; _error = null; }),
      child: Text(t('Enter your friend’s response code','أدخل رمز إجابة صديقك','Saisir le code de réponse de ton ami'))),
    const SizedBox(height: 12),
    Text(t('This code contains your answers in readable Base64URL encoding. It is not encrypted; share it only with the intended person.',
      'يحتوي الرمز على إجاباتك بترميز قابل للقراءة وليس تشفيراً. شاركه مع الشخص المقصود فقط.',
      'Ce code contient tes réponses dans un encodage lisible, pas chiffré. Partage-le uniquement avec la personne prévue.'),
      style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.5)),
    TextButton(onPressed: () => setState(() => _stage = 'choose'), child: Text(t('Back','رجوع','Retour'))),
  ]);

  Widget _reportView() {
    final report = _report;
    final totals = _totals();
    final ownCode = MindMatch50ChallengeCodec.encode(_answers);
    return ListView(key: const ValueKey('report'), padding: const EdgeInsets.fromLTRB(20, 16, 20, 28), children: [
      Container(padding: const EdgeInsets.all(21), decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(colors: [Color(0xFF49336C), Color(0xFF1A1529)]),
        border: Border.all(color: const Color(0xFF7656A7))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(report == null ? t('YOUR THINKING PROFILE','ملف طريقة تفكيرك','TON PROFIL DE RÉFLEXION')
            : t('YOUR MIND COMPATIBILITY','توافق العقول بينكما','VOTRE COMPATIBILITÉ MENTALE'),
            style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          if (report != null) ...[
            Text(report.matchPercent.toString() + '%', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900)),
            Text(t('Answer-pattern overlap','تقارب نمط الإجابات','Proximité des réponses'), style: const TextStyle(color: mindLilac, fontSize: 12)),
            const SizedBox(height: 12),
            Text(t(report.sameChoiceCount.toString() + ' matching choices out of 50',
              report.sameChoiceCount.toString() + ' اختياراً متطابقاً من 50',
              report.sameChoiceCount.toString() + ' choix identiques sur 50'),
              style: const TextStyle(color: mindMuted, fontSize: 11)),
          ] else Text(t('50 answers completed','أكملت 50 إجابة','50 réponses terminées'),
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        ])),
      const SizedBox(height: 20),
      Text(t('TEN THINKING DIMENSIONS','عشرة محاور للتفكير','DIX DIMENSIONS'),
        style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      ...MindMatchDimension.values.map((d) {
        final dimensionScores = report?.dimensions ?? const <MindMatchDimensionScore>[];
        final matchingScores = dimensionScores.where((item) => item.dimension == d);
        final score = matchingScores.isNotEmpty
          ? matchingScores.first.percent
          : (((totals[d.name] ?? 0) / 150) * 100).round();
        return Container(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(14), border: Border.all(color: mindBorder)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(_dimension(d), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12))),
              Text(score.toString() + '%', style: const TextStyle(color: mindGold, fontWeight: FontWeight.w900))]),
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(
              value: (score / 100).clamp(0.0, 1.0), minHeight: 7, backgroundColor: mindSurfaceRaised, color: mindPurple)),
          ]));
      }),
      if (report != null) ...[
        _insights(t('Where you align','نقاط التقارب','Points communs'), report.sharedMoments, mindSuccess),
        _insights(t('Where you differ','نقاط الاختلاف','Différences'), report.differentMoments, mindGold),
        Text(t('Similarity is not a judgment of friendship quality. Differences can be useful conversation starters.',
          'التشابه ليس حكماً على جودة الصداقة؛ وقد تكون الاختلافات بداية لحوار مفيد.',
          'La similarité ne juge pas la qualité de votre amitié. Les différences peuvent ouvrir le dialogue.'),
          style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.5)),
        const SizedBox(height: 12),
        Text(t('Share your response code with your friend so they can compare their answers with yours.',
          'شارك رمز إجاباتك مع صديقك ليقارن إجاباته بإجاباتك.',
          'Partage ton code de réponses pour que ton ami puisse comparer ses choix aux tiens.'),
          style: const TextStyle(color: mindMuted, fontSize: 11)),
        SelectableText(ownCode, style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900)),
        OutlinedButton.icon(onPressed: () async { await Clipboard.setData(ClipboardData(text: ownCode)); },
          icon: const Icon(Icons.copy_rounded), label: Text(t('Copy my response code','نسخ رمز إجاباتي','Copier mon code'))),
      ] else
        OutlinedButton(onPressed: () => setState(() { _stage = 'join'; _error = null; }),
          child: Text(t('Compare with a friend’s response code','قارن برمز إجابات صديقك','Comparer avec le code d’un ami'))),
      const SizedBox(height: 12),
      OutlinedButton(onPressed: () => setState(() { _stage = 'choose'; _answers = []; _other = null; _index = 0; }),
        child: Text(t('Back to Mind Compatibility','العودة إلى توافق العقول','Retour à la compatibilité'))),
    ]);
  }

  Widget _insights(String title, List<String> items, Color color) => Container(
    margin: const EdgeInsets.only(top: 10), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(.35))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 12)),
      const SizedBox(height: 7),
      if (items.isEmpty) Text(t('No examples in this sample.','لا توجد أمثلة في هذه العينة.','Aucun exemple dans cet échantillon.'), style: const TextStyle(color: mindMuted, fontSize: 10))
      else ...items.map((item) => Padding(padding: const EdgeInsets.only(bottom: 6),
        child: Text('• ' + item, style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.4)))),
    ]),
  );

  Widget _mode(IconData icon, String title, String subtitle, VoidCallback action, Color color) => Material(
    color: mindSurface, borderRadius: BorderRadius.circular(17),
    child: InkWell(onTap: action, borderRadius: BorderRadius.circular(17),
      child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17), border: Border.all(color: color.withOpacity(.35))),
        child: Row(children: [
          Icon(icon, color: color, size: 25), const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
            const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: mindMuted, fontSize: 11)),
          ])),
          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: mindMuted),
        ])),
    ),
  );
}
