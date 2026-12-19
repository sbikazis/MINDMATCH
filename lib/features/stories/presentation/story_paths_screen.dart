import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';

class StoryPathsScreen extends StatefulWidget {
  const StoryPathsScreen({super.key});

  @override
  State<StoryPathsScreen> createState() => _StoryPathsScreenState();
}

class _StoryPathsScreenState extends State<StoryPathsScreen> {
  int _stage = 0;
  int? _route;
  int? _ending;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    MindMatchJourney.instance.load();
  }

  String _copy(String en, String ar, String fr) {
    final lang = Localizations.localeOf(context).languageCode;
    return lang == 'ar' ? ar : lang == 'fr' ? fr : en;
  }

  String get _endingId => 'story:last-train:route-${_route ?? 0}:ending-${_ending ?? 0}';

  Future<void> _finish() async {
    final priorStoryEnding = MindMatchJourney.instance.snapshot.value.completedEventIds
        .any((id) => id.startsWith('story:last-train:'));
    await MindMatchJourney.instance.complete(
      eventId: _endingId,
      activity: priorStoryEnding
          ? MindJourneyActivity.alternateStoryEnding
          : MindJourneyActivity.story,
    );
    if (!mounted) return;
    setState(() {
      _saved = true;
      _stage = 2;
    });
  }

  void _restart() => setState(() {
    _stage = 0;
    _route = null;
    _ending = null;
    _saved = false;
  });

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
          title: Text(_copy('STORY PATHS', 'مسارات القصص', 'PARCOURS NARRATIFS'),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1)),
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: _stage == 0 ? _intro() : _stage == 1 ? _routeScene() : _endingScene(),
        ),
      ),
    );
  }

  Widget _intro() => ListView(
    key: const ValueKey('intro'),
    padding: const EdgeInsets.all(22),
    children: [
      _hero(
        _copy('THE LAST TRAIN', 'القطار الأخير', 'LE DERNIER TRAIN'),
        _copy('A quiet station. A train that should not be here. One choice changes the night.',
          'محطة هادئة. قطار لا يفترض أن يكون هنا. اختيار واحد سيغيّر مجرى الليل.',
          'Une gare silencieuse. Un train qui ne devrait pas être là. Un choix va changer la nuit.'),
        Icons.train_rounded,
      ),
      const SizedBox(height: 22),
      Text(_copy('The final train is waiting, but its doors are open only briefly. You notice a small envelope on the bench and a conductor watching the empty platform.',
        'القطار الأخير ينتظر، وأبوابه لن تبقى مفتوحة طويلاً. تلاحظ ظرفاً صغيراً على المقعد ومراقباً يتفقد الرصيف الخالي.',
        'Le dernier train attend, ses portes ne resteront pas ouvertes longtemps. Tu remarques une enveloppe sur le banc et un contrôleur qui observe le quai vide.'),
        style: const TextStyle(fontSize: 16, height: 1.65)),
      const SizedBox(height: 22),
      _choice(
        _copy('Inspect the envelope', 'افحص الظرف', 'Examiner l’enveloppe'),
        _copy('A personal message may explain why the train is here.', 'قد تكشف رسالة شخصية سبب وجود القطار.', 'Un message personnel pourrait expliquer la présence du train.'),
        Icons.mail_outline_rounded,
        () => setState(() { _route = 0; _stage = 1; }),
      ),
      const SizedBox(height: 12),
      _choice(
        _copy('Speak to the conductor', 'تحدث إلى المراقب', 'Parler au contrôleur'),
        _copy('The person in charge may know where this train is going.', 'قد يعرف المسؤول إلى أين يتجه هذا القطار.', 'La personne responsable sait peut-être où va ce train.'),
        Icons.person_outline_rounded,
        () => setState(() { _route = 1; _stage = 1; }),
      ),
    ],
  );

  Widget _routeScene() {
    final envelope = _route == 0;
    return ListView(
      key: const ValueKey('route'),
      padding: const EdgeInsets.all(22),
      children: [
        _hero(
          envelope
            ? _copy('A NAME YOU KNOW', 'اسم تعرفه', 'UN NOM FAMILIER')
            : _copy('THE UNLISTED DESTINATION', 'وجهة غير مدرجة', 'UNE DESTINATION INCONNUE'),
          envelope
            ? _copy('Inside the envelope is a note from an old friend: “The train can take you somewhere you have been avoiding.”',
                'داخل الظرف رسالة من صديق قديم: «يمكن لهذا القطار أن يأخذك إلى مكان كنت تتجنب مواجهته».',
                'Dans l’enveloppe, un mot d’un vieil ami : « Ce train peut t’emmener là où tu évites d’aller. »')
            : _copy('The conductor shows you a route map. One stop has no name, only a small symbol matching the station clock.',
                'يعرض عليك المراقب خريطة الطريق. إحدى المحطات بلا اسم، ولا تحمل سوى رمز يشبه ساعة المحطة.',
                'Le contrôleur te montre une carte. Un arrêt n’a pas de nom, seulement un symbole identique à celui de l’horloge.'),
          envelope ? Icons.mark_email_read_outlined : Icons.map_outlined,
        ),
        const SizedBox(height: 22),
        Text(_copy('The doors begin to close. What do you do?', 'بدأت الأبواب تُغلق. ماذا ستفعل؟', 'Les portes commencent à se fermer. Que fais-tu ?'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        _choice(
          _copy('Board the train', 'اصعد إلى القطار', 'Monter dans le train'),
          _copy('Follow the mystery and see where it leads.', 'اتبع الغموض واكتشف إلى أين سيقودك.', 'Suis le mystère et découvre où il mène.'),
          Icons.train_rounded,
          () => setState(() { _ending = 0; _stage = 2; }),
        ),
        const SizedBox(height: 12),
        _choice(
          _copy('Stay and help', 'ابقَ وساعد', 'Rester pour aider'),
          _copy('Someone may need you more than you need an answer.', 'قد يحتاج أحدهم إلى مساعدتك أكثر من حاجتك إلى إجابة.', 'Quelqu’un a peut-être davantage besoin de toi que toi d’une réponse.'),
          Icons.favorite_border_rounded,
          () => setState(() { _ending = 1; _stage = 2; }),
        ),
      ],
    );
  }

  Widget _endingScene() {
    final board = _ending == 0;
    final envelope = _route == 0;
    final title = board
      ? _copy('A NEW BEGINNING', 'بداية جديدة', 'UN NOUVEAU DÉPART')
      : _copy('THE MOMENT THAT MATTERED', 'اللحظة الأهم', 'LE MOMENT ESSENTIEL');
    final body = board
      ? (envelope
        ? _copy('The train carries you to a small coastal town. Your friend is waiting on the platform. The journey was never about escaping the past—it was about choosing to meet it.',
            'يأخذك القطار إلى بلدة ساحلية صغيرة. صديقك ينتظرك على الرصيف. لم تكن الرحلة هروباً من الماضي، بل قراراً بمواجهته.',
            'Le train t’emmène dans une petite ville côtière. Ton ami t’attend sur le quai. Le voyage ne consistait pas à fuir le passé, mais à accepter de le retrouver.')
        : _copy('The unnamed stop opens onto a quiet observatory. The conductor hands you a key and disappears. For once, you chose the unknown—and found a place to begin.',
            'تفتح المحطة المجهولة على مرصد هادئ. يسلمك المراقب مفتاحاً ثم يختفي. اخترت المجهول هذه المرة، ووجدت مكاناً للبداية.',
            'L’arrêt inconnu mène à un observatoire paisible. Le contrôleur te remet une clé puis disparaît. Tu as choisi l’inconnu et trouvé un nouveau départ.'))
      : (envelope
        ? _copy('You stay long enough to find the sender waiting nearby. The envelope was not a request to leave, but a reminder that someone still values your presence.',
            'تبقى قليلاً فتجد صاحب الرسالة قريباً. لم يكن الظرف دعوة إلى الرحيل، بل تذكيراً بأن وجودك ما زال مهماً لشخص ما.',
            'Tu restes et retrouves l’expéditeur tout près. L’enveloppe ne t’invitait pas à partir, elle te rappelait que ta présence compte encore.')
        : _copy('The conductor reveals that the train is carrying supplies to a remote shelter. You help unload them. The mysterious stop becomes a place you will remember for a different reason.',
            'يكشف المراقب أن القطار ينقل مؤناً إلى مأوى بعيد. تساعد في إنزالها، وتصبح المحطة الغامضة مكاناً تتذكره لسبب مختلف.',
            'Le contrôleur révèle que le train transporte des provisions pour un refuge isolé. Tu aides à les décharger. Cet arrêt mystérieux restera dans ta mémoire pour une autre raison.'));
    return ListView(
      key: const ValueKey('ending'),
      padding: const EdgeInsets.all(22),
      children: [
        _hero(title, body, board ? Icons.wb_twilight_rounded : Icons.favorite_rounded),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(18), border: Border.all(color: mindBorder)),
          child: Row(children: [
            const Icon(Icons.auto_awesome_rounded, color: mindGold),
            const SizedBox(width: 10),
            Expanded(child: Text(_saved
              ? _copy('This ending is saved in your Mind Journey.', 'تم حفظ هذه النهاية في رحلة عقلك.', 'Cette fin est enregistrée dans ton parcours mental.')
              : _copy('Your choice shaped this ending.', 'اختيارك هو ما صنع هذه النهاية.', 'Ton choix a façonné cette fin.'),
              style: const TextStyle(color: mindLilac, fontWeight: FontWeight.w700, fontSize: 12))),
          ]),
        ),
        const SizedBox(height: 20),
        SizedBox(height: 52, child: FilledButton.icon(
          onPressed: _saved ? _restart : _finish,
          icon: Icon(_saved ? Icons.replay_rounded : Icons.bookmark_add_outlined),
          label: Text(_saved
            ? _copy('EXPLORE ANOTHER PATH', 'استكشف مساراً آخر', 'EXPLORER UN AUTRE PARCOURS')
            : _copy('SAVE THIS ENDING', 'احفظ هذه النهاية', 'ENREGISTRER CETTE FIN')),
        )),
        if (_saved) ...[
          const SizedBox(height: 8),
          TextButton(onPressed: () => Navigator.pop(context),
            child: Text(_copy('BACK TO DISCOVER', 'العودة إلى الاستكشاف', 'RETOUR À DÉCOUVRIR'))),
        ],
      ],
    );
  }

  Widget _hero(String title, String body, IconData icon) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(25),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF49316F), Color(0xFF211832), Color(0xFF15121F)]),
      border: Border.all(color: const Color(0xFF8065B4)),
      boxShadow: [BoxShadow(color: mindPurple.withOpacity(.12), blurRadius: 25, offset: const Offset(0, 10))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: mindGold, size: 32),
      const SizedBox(height: 16),
      Text(title, style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
      const SizedBox(height: 10),
      Text(body, style: const TextStyle(fontSize: 17, height: 1.6, fontWeight: FontWeight.w700)),
    ]),
  );

  Widget _choice(String title, String subtitle, IconData icon, VoidCallback onTap) => Material(
    color: mindSurface,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: mindBorder)),
        child: Row(children: [
          Icon(icon, color: mindLilac, size: 23),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45)),
          ])),
          const Icon(Icons.arrow_forward_ios_rounded, color: mindMuted, size: 14),
        ]),
      ),
    ),
  );
}
