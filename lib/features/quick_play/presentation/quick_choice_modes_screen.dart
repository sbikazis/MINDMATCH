import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';

class _ChoicePrompt {
  const _ChoicePrompt(this.en, this.ar, this.fr, this.aEn, this.aAr, this.aFr,
      this.bEn, this.bAr, this.bFr);
  final String en, ar, fr, aEn, aAr, aFr, bEn, bAr, bFr;

  String prompt(String lang) => lang == 'ar' ? ar : lang == 'fr' ? fr : en;
  String optionA(String lang) => lang == 'ar' ? aAr : lang == 'fr' ? aFr : aEn;
  String optionB(String lang) => lang == 'ar' ? bAr : lang == 'fr' ? bFr : bEn;
}

const _prompts = <_ChoicePrompt>[
  _ChoicePrompt('Explore a place no one in your group has visited, or revisit a place full of memories?',
    'هل تستكشف مكاناً لم يزره أحد من مجموعتك، أم تعود إلى مكان مليء بالذكريات؟',
    'Explorer un lieu inconnu de ton groupe ou revisiter un endroit plein de souvenirs ?',
    'Explore somewhere new','استكشف مكاناً جديداً','Explorer un lieu nouveau',
    'Return to a meaningful place','عد إلى مكان يحمل ذكرى','Revenir dans un lieu marquant'),
  _ChoicePrompt('Have a whole day to create something, or a whole day to solve a fascinating puzzle?',
    'هل تفضل يوماً كاملاً لصنع شيء جديد، أم لحل لغز ممتع؟',
    'Consacrer une journée à créer quelque chose ou à résoudre une énigme captivante ?',
    'Create something','اصنع شيئاً جديداً','Créer quelque chose',
    'Solve a puzzle','حل لغزاً','Résoudre une énigme'),
  _ChoicePrompt('Understand every language, or be able to remember every book you read?',
    'هل تفهم كل اللغات، أم تتذكر كل كتاب تقرؤه؟',
    'Comprendre toutes les langues ou te souvenir de chaque livre lu ?',
    'Understand every language','افهم كل اللغات','Comprendre toutes les langues',
    'Remember every book','تذكر كل كتاب','Retenir chaque livre'),
  _ChoicePrompt('Plan a perfect trip in advance, or discover the journey as you go?',
    'هل تخطط لرحلة مثالية مسبقاً، أم تكتشف تفاصيلها أثناء الطريق؟',
    'Planifier un voyage parfait à l’avance ou découvrir au fil du trajet ?',
    'Plan it all','خطط لكل شيء','Tout planifier',
    'Go with discovery','اترك مجالاً للمفاجآت','Improviser'),
  _ChoicePrompt('Work on one big idea for a month, or try a different small idea every day?',
    'هل تعمل على فكرة كبيرة لشهر، أم تجرب فكرة صغيرة مختلفة كل يوم؟',
    'Travailler un mois sur une grande idée ou tester une petite idée différente chaque jour ?',
    'One big idea','فكرة كبيرة واحدة','Une grande idée',
    'A new idea each day','فكرة جديدة كل يوم','Une idée par jour'),
  _ChoicePrompt('Have a quiet workspace with no interruptions, or a lively place full of conversation?',
    'هل تختار مكان عمل هادئاً بلا مقاطعات، أم مكاناً حيوياً مليئاً بالحوار؟',
    'Un espace calme sans interruption ou un lieu vivant rempli de conversations ?',
    'Quiet focus','هدوء وتركيز','Calme et concentration',
    'Lively atmosphere','أجواء حيوية','Ambiance animée'),
  _ChoicePrompt('Learn a skill from a patient mentor, or learn by experimenting on your own?',
    'هل تتعلم مهارة من مرشد صبور، أم بالتجربة بنفسك؟',
    'Apprendre avec un mentor patient ou expérimenter par toi-même ?',
    'Learn with a mentor','تعلم مع مرشد','Avec un mentor',
    'Learn by experimenting','تعلم بالتجربة','Par expérimentation'),
  _ChoicePrompt('Keep a detailed record of your memories, or keep them as moments without notes?',
    'هل توثق ذكرياتك بالتفصيل، أم تتركها لحظات تعيشها دون تدوين؟',
    'Garder une trace détaillée de tes souvenirs ou les vivre sans les noter ?',
    'Write memories down','دوّن ذكرياتك','Noter ses souvenirs',
    'Keep them as moments','عشها كما هي','Les garder en moments'),
  _ChoicePrompt('Build something useful with a team, or create something personal on your own?',
    'هل تبني شيئاً مفيداً مع فريق، أم تصنع شيئاً شخصياً بمفردك؟',
    'Construire quelque chose d’utile en équipe ou créer quelque chose de personnel seul ?',
    'Build as a team','ابنِ مع فريق','Construire en équipe',
    'Create independently','ابتكر بمفردك','Créer en solo'),
  _ChoicePrompt('Get one thoughtful question every morning, or one surprising challenge every evening?',
    'هل تتلقى سؤالاً عميقاً كل صباح، أم تحدياً مفاجئاً كل مساء؟',
    'Recevoir une question réfléchie chaque matin ou un défi surprenant chaque soir ?',
    'A morning question','سؤال صباحي','Une question le matin',
    'An evening challenge','تحدٍ مسائي','Un défi le soir'),
];

class QuickChoiceModesScreen extends StatefulWidget {
  const QuickChoiceModesScreen({super.key});

  @override
  State<QuickChoiceModesScreen> createState() => _QuickChoiceModesScreenState();
}

class _QuickChoiceModesScreenState extends State<QuickChoiceModesScreen> {
  Timer? _timer;
  int _index = 0;
  int? _choice;
  int _seconds = 10;
  int _answeredRounds = 0;
  bool _started = false;
  bool _timed = false;
  bool _finished = false;

  String _copy(String en, String ar, String fr) {
    final lang = Localizations.localeOf(context).languageCode;
    return lang == 'ar' ? ar : lang == 'fr' ? fr : en;
  }

  void _start({required bool timed}) {
    _timer?.cancel();
    setState(() {
      _index = 0; _choice = null; _seconds = 10; _answeredRounds = 0;
      _timed = timed; _started = true; _finished = false;
    });
    if (timed) _startClock();
  }

  void _startClock() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_seconds <= 1) {
        timer.cancel();
        _advance();
      } else {
        setState(() => _seconds--);
      }
    });
  }

  void _advance() {
    _timer?.cancel();
    if (_choice != null) _answeredRounds++;
    if (_index == 4) {
      setState(() => _finished = true);
      return;
    }
    setState(() { _index++; _choice = null; _seconds = 10; });
    if (_timed) _startClock();
  }

  void _select(int value) {
    if (_choice != null || _finished) return;
    setState(() => _choice = value);
    if (!_timed) {
      // Keep the selected choice visible until the player advances.
    }
  }

  void _restart() {
    _timer?.cancel();
    setState(() { _started = false; _finished = false; _index = 0; _choice = null; _seconds = 10; _answeredRounds = 0; });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final rtl = lang == 'ar';
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: mindBackground,
        appBar: AppBar(
          backgroundColor: mindBackground,
          title: Text(_copy('QUICK CHOICES', 'اختيارات سريعة', 'CHOIX RAPIDES'),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1)),
        ),
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: !_started ? _modePicker() : _finished ? _result() : _round(lang),
          ),
        ),
      ),
    );
  }

  Widget _modePicker() => ListView(
    key: const ValueKey('mode-picker'),
    padding: const EdgeInsets.all(22),
    children: [
      const SizedBox(height: 22),
      const Icon(Icons.bolt_rounded, color: mindGold, size: 48),
      const SizedBox(height: 16),
      Text(_copy('Choose your pace', 'اختر إيقاعك', 'Choisis ton rythme'),
        textAlign: TextAlign.center, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
      const SizedBox(height: 9),
      Text(_copy('Five thoughtful dilemmas. No right or wrong answers.',
        'خمسة اختيارات ممتعة، ولا توجد إجابة صحيحة أو خاطئة.',
        'Cinq dilemmes amusants. Aucune bonne ou mauvaise réponse.'),
        textAlign: TextAlign.center, style: const TextStyle(color: mindMuted, height: 1.5)),
      const SizedBox(height: 28),
      _modeCard(Icons.all_inclusive_rounded,
        _copy('Would You Rather', 'ماذا تفضل؟', 'Tu préfères ?'),
        _copy('Take your time and explore each choice.', 'فكر بهدوء وخذ وقتك في كل اختيار.', 'Prends ton temps pour chaque choix.'),
        _copy('PLAY WITHOUT TIMER', 'العب دون مؤقت', 'JOUER SANS TEMPS'), () => _start(timed: false)),
      const SizedBox(height: 14),
      _modeCard(Icons.timer_outlined,
        _copy('10-Second Sprint', 'تحدي 10 ثوانٍ', 'Sprint de 10 secondes'),
        _copy('Make each choice within ten seconds. An untimed mode is always available.', 'اختر خلال عشر ثوانٍ لكل سؤال. ويمكنك دائماً اللعب دون مؤقت.', 'Choisis en dix secondes. Le mode sans temps reste disponible.'),
        _copy('START SPRINT', 'ابدأ التحدي', 'LANCER LE SPRINT'), () => _start(timed: true)),
    ],
  );

  Widget _modeCard(IconData icon, String title, String body, String action, VoidCallback onTap) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(colors: [Color(0xFF302448), Color(0xFF171326)]),
      border: Border.all(color: mindBorder),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: mindLilac, size: 28),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      Text(body, style: const TextStyle(color: mindMuted, height: 1.45, fontSize: 12)),
      const SizedBox(height: 15),
      SizedBox(width: double.infinity, child: FilledButton(onPressed: onTap, child: Text(action))),
    ]),
  );

  Widget _round(String lang) {
    final prompt = _prompts[_index];
    return ListView(
      key: ValueKey('round-$_index'),
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
      children: [
        Row(children: [
          Expanded(child: Text(_copy('ROUND ${_index + 1} OF 5', 'الجولة ${_index + 1} من 5', 'MANCHE ${_index + 1} SUR 5'),
            style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1))),
          if (_timed) Row(children: [
            const Icon(Icons.timer_rounded, color: mindGold, size: 17),
            const SizedBox(width: 5),
            Text('00:${_seconds.toString().padLeft(2, '0')}', style: const TextStyle(color: mindGold, fontWeight: FontWeight.w900)),
          ]),
        ]),
        const SizedBox(height: 13),
        ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: (_index + 1) / 5, minHeight: 5,
          backgroundColor: mindSurface, valueColor: const AlwaysStoppedAnimation(mindPurple))),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(23), border: Border.all(color: mindBorder)),
          child: Text(prompt.prompt(lang), textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 21, height: 1.45, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 18),
        _choiceCard(0, prompt.optionA(lang)),
        const SizedBox(height: 12),
        _choiceCard(1, prompt.optionB(lang)),
        const SizedBox(height: 18),
        if (!_timed) SizedBox(height: 50, child: FilledButton(
          onPressed: _choice == null ? null : _advance,
          child: Text(_copy('NEXT', 'التالي', 'SUIVANT')),
        )),
        if (_timed) Text(_copy('Choose before the timer ends. You can also play without a timer from the start screen.',
          'اختر قبل انتهاء الوقت. ويمكنك اللعب دون مؤقت من الشاشة السابقة.',
          'Choisis avant la fin du temps. Tu peux aussi jouer sans chronomètre depuis l’écran précédent.'),
          textAlign: TextAlign.center, style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.5)),
      ],
    );
  }

  Widget _choiceCard(int value, String label) {
    final selected = _choice == value;
    return Material(
      color: selected ? const Color(0xFF332650) : mindSurface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => _select(value),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? mindPurple : mindBorder, width: selected ? 1.6 : 1)),
          child: Row(children: [
            Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? mindLilac : mindMuted, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.35))),
          ]),
        ),
      ),
    );
  }

  Widget _result() => Center(
    key: const ValueKey('result'),
    child: Padding(
      padding: const EdgeInsets.all(26),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.auto_awesome_rounded, color: mindGold, size: 54),
        const SizedBox(height: 16),
        Text(_copy('Five choices made.', 'تم إكمال خمس اختيارات.', 'Cinq choix effectués.'),
          textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 9),
        Text(_copy('You answered ', 'أجبت عن ', 'Tu as répondu à ') +
          '$_answeredRounds/5' + _copy(' prompts. Skipped rounds are not counted.', ' من 5 أسئلة. لا تُحتسب الجولات التي تجاوزتها.', ' questions sur 5. Les manches ignorées ne sont pas comptées.'),
          textAlign: TextAlign.center, style: const TextStyle(color: mindMuted, height: 1.5)),
        const SizedBox(height: 8),
        Text(_copy('There are no scores here—just five moments of discovery.',
          'لا توجد درجات هنا، بل خمس لحظات استكشاف.',
          'Aucun score ici, juste cinq moments de découverte.'),
          textAlign: TextAlign.center, style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5)),
        const SizedBox(height: 22),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: _restart,
          child: Text(_copy('PLAY AGAIN', 'العب مجدداً', 'REJOUER')))),
      ]),
    ),
  );
}
