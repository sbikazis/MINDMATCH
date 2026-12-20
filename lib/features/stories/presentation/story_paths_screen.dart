import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/stories/data/story_path_engine.dart';

class StoryPathsScreen extends StatefulWidget {
  const StoryPathsScreen({super.key});
  @override
  State<StoryPathsScreen> createState() => _StoryPathsScreenState();
}

class _StoryPathsScreenState extends State<StoryPathsScreen> {
  StoryPathProgress? _progress;
  bool _loading = true;
  bool _busy = false;
  bool _journeySaved = false;
  String get _lang => Localizations.localeOf(context).languageCode;
  String _copy(String en, String ar, String fr) =>
      _lang == 'ar' ? ar : _lang == 'fr' ? fr : en;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final value = await StoryPathEngine.instance.load(lastTrainStory.id);
    if (!mounted) return;
    setState(() { _progress = value; _loading = false; });
    if (value?.completed == true) await _record(value!);
  }

  Future<void> _start({bool fresh = false}) async {
    setState(() => _busy = true);
    if (fresh) await StoryPathEngine.instance.clear(lastTrainStory.id);
    final value = await StoryPathEngine.instance.start(lastTrainStory);
    if (!mounted) return;
    setState(() { _progress = value; _journeySaved = false; _busy = false; });
  }

  Future<void> _choose(StoryChoice choice) async {
    final current = _progress;
    if (current == null || _busy) return;
    setState(() => _busy = true);
    final value = await StoryPathEngine.instance.choose(lastTrainStory, current, choice);
    if (!mounted) return;
    setState(() { _progress = value; _busy = false; });
    if (value.completed) await _record(value);
  }

  Future<void> _record(StoryPathProgress value) async {
    final ending = value.endingId;
    if (ending == null) return;
    await MindMatchJourney.instance.complete(
      eventId: 'story:${lastTrainStory.id}:$ending',
      activity: MindJourneyActivity.story,
    );
    if (mounted) setState(() => _journeySaved = true);
  }

  @override
  Widget build(BuildContext context) {
    final rtl = _lang == 'ar';
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: mindBackground,
        appBar: AppBar(
          backgroundColor: mindBackground,
          title: Text(_copy('STORY PATHS', 'مسارات القصص', 'PARCOURS NARRATIFS'),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
        ),
        body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _progress == null ? _intro()
          : _progress!.completed ? _ending() : _scene(),
      ),
    );
  }

  Widget _intro() => ListView(padding: const EdgeInsets.all(22), children: [
    _hero(lastTrainStory.title.forLanguage(_lang), lastTrainStory.intro.forLanguage(_lang), Icons.train_rounded),
    const SizedBox(height: 18),
    _choice(_copy('Begin the story', 'ابدأ القصة', 'Commencer'),
      _copy('Three decisions. Different consequences. More than one ending.', 'ثلاثة قرارات وعواقب مختلفة وأكثر من نهاية.', 'Trois décisions, des conséquences différentes et plusieurs fins.'),
      Icons.play_arrow_rounded, () => _start()),
  ]);

  Widget _scene() {
    final progress = _progress!;
    final node = lastTrainStory.nodes[progress.nodeId];
    if (node == null) return _recovery();
    return ListView(key: ValueKey(node.id), padding: const EdgeInsets.all(22), children: [
      Row(children: List.generate(3, (i) => Expanded(child: Container(
        margin: EdgeInsetsDirectional.only(end: i == 2 ? 0 : 6), height: 5,
        decoration: BoxDecoration(color: i < progress.choiceIds.length ? mindLilac : mindBorder,
          borderRadius: BorderRadius.circular(8)),
      )))),
      const SizedBox(height: 16),
      _hero(node.title.forLanguage(_lang), node.body.forLanguage(_lang), Icons.alt_route_rounded),
      const SizedBox(height: 18),
      for (final choice in node.choices) ...[
        _choice(choice.title.forLanguage(_lang), choice.detail.forLanguage(_lang),
          Icons.arrow_forward_rounded, () => _choose(choice)),
        const SizedBox(height: 10),
      ],
      Text(_copy('Progress is saved after every choice. You can leave and continue later.',
        'يُحفظ تقدمك بعد كل اختيار، ويمكنك المغادرة والمتابعة لاحقاً.',
        'La progression est enregistrée après chaque choix. Tu peux revenir plus tard.'),
        style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5)),
    ]);
  }

  Widget _ending() {
    final progress = _progress!;
    final ending = lastTrainStory.endings[progress.endingId];
    if (ending == null) return _recovery();
    final labels = <String, List<String>>{
      'curiosity':['Curiosity','الفضول','Curiosité'],
      'personal_connection':['Personal connection','الارتباط الشخصي','Lien personnel'],
      'caution':['Caution','الحذر','Prudence'],
      'information_seeking':['Seeking information','البحث عن المعلومات','Recherche d’informations'],
      'boldness':['Openness to the unknown','الانفتاح على المجهول','Ouverture à l’inconnu'],
      'care':['Care and patience','العناية والصبر','Attention et patience'],
      'trust':['Trust','الثقة','Confiance'],
      'exploration':['Exploration','الاستكشاف','Exploration'],
      'analysis':['Analysis','التحليل','Analyse'],
      'empathy':['Empathy','التعاطف','Empathie'],
      'responsibility':['Responsibility','المسؤولية','Responsabilité'],
      'commitment':['Commitment','الالتزام','Engagement'],
      'focus':['Focus','التركيز','Concentration'],
    };
    final index = _lang == 'ar' ? 1 : _lang == 'fr' ? 2 : 0;
    return ListView(padding: const EdgeInsets.all(22), children: [
      _hero(_copy('YOUR STORY ENDING', 'نهاية قصتك', 'LA FIN DE TON HISTOIRE'),
        ending.forLanguage(_lang), Icons.auto_awesome_rounded),
      const SizedBox(height: 18),
      Text(_copy('DECISION REFLECTION', 'قراءة قراراتك', 'LECTURE DE TES DÉCISIONS'),
        style: const TextStyle(color: mindLilac, fontWeight: FontWeight.w900, fontSize: 11)),
      const SizedBox(height: 8),
      Text(_copy('This reflection describes themes in the choices you made in this story. It is not a personality diagnosis or a permanent label.',
        'تعرض هذه القراءة الموضوعات التي ظهرت في اختياراتك داخل القصة، وليست تشخيصاً للشخصية أو وصفاً ثابتاً لك.',
        'Cette lecture décrit les thèmes de tes choix dans cette histoire. Ce n’est ni un diagnostic ni une étiquette définitive.'),
        style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.5)),
      const SizedBox(height: 12),
      for (final tag in progress.consequences)
        Container(margin: const EdgeInsets.only(bottom: 7), padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(13), border: Border.all(color: mindBorder)),
          child: Row(children: [
            const Icon(Icons.check_circle_outline_rounded, color: mindLilac, size: 17),
            const SizedBox(width: 9),
            Expanded(child: Text(labels[tag]?[index] ?? tag, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
          ])),
      const SizedBox(height: 10),
      Text(_journeySaved
        ? _copy('Ending recorded in your Mind Journey.', 'سُجلت النهاية في رحلة العقل.', 'Fin enregistrée dans ton parcours mental.')
        : _copy('Your story choices and ending are saved on this device.', 'اختياراتك ونهايتك محفوظة على هذا الجهاز.', 'Tes choix et ta fin sont enregistrés sur cet appareil.'),
        style: const TextStyle(color: mindMuted, fontSize: 11)),
      const SizedBox(height: 18),
      _choice(_copy('Explore another path', 'استكشف مساراً آخر', 'Explorer un autre parcours'),
        _copy('Start again and make different choices.', 'ابدأ من جديد واتخذ اختيارات مختلفة.', 'Recommence et fais des choix différents.'),
        Icons.replay_rounded, () => _start(fresh: true)),
    ]);
  }

  Widget _recovery() => Center(child: Padding(
    padding: const EdgeInsets.all(24),
    child: FilledButton(onPressed: () => _start(fresh: true),
      child: Text(_copy('Start a new story', 'ابدأ قصة جديدة', 'Commencer une nouvelle histoire'))),
  ));

  Widget _hero(String title, String body, IconData icon) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(25),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF49316F), Color(0xFF211832), Color(0xFF15121F)]),
      border: Border.all(color: const Color(0xFF8065B4)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: mindGold, size: 32),
      const SizedBox(height: 16),
      Text(title, style: const TextStyle(color: mindGold, fontSize: 11, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      Text(body, style: const TextStyle(fontSize: 17, height: 1.6, fontWeight: FontWeight.w700)),
    ]),
  );

  Widget _choice(String title, String subtitle, IconData icon, VoidCallback onTap) => Material(
    color: mindSurface, borderRadius: BorderRadius.circular(18),
    child: InkWell(onTap: _busy ? null : onTap, borderRadius: BorderRadius.circular(18),
      child: Container(padding: const EdgeInsets.all(16),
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
        ])),
    ),
  );
}
