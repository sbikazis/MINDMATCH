import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/stories/data/story_library.dart';
import 'package:mindmatch/features/stories/data/story_path_engine.dart';

class StoryPathsScreen extends StatefulWidget {
  const StoryPathsScreen({super.key});
  @override
  State<StoryPathsScreen> createState() => _StoryPathsScreenState();
}

class _StoryPathsScreenState extends State<StoryPathsScreen> {
  StoryDefinition? _story;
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
    _restoreLibrary();
  }

  Future<void> _restoreLibrary() async {
    StoryPathProgress? latest;
    for (final story in StoryLibrary.all) {
      final value = await StoryPathEngine.instance.load(story.id);
      if (value != null && (latest == null ||
          (value.updatedAt?.isAfter(latest.updatedAt ?? DateTime(2000)) ?? false))) {
        latest = value;
      }
    }
    if (!mounted) return;
    setState(() {
      _progress = latest;
      _story = latest == null ? null : StoryLibrary.byId(latest.storyId);
      _loading = false;
    });
    if (latest?.completed == true) await _record(latest!);
  }

  Future<void> _openStory(StoryDefinition story) async {
    setState(() { _loading = true; _story = story; _progress = null; });
    final saved = await StoryPathEngine.instance.load(story.id);
    if (!mounted) return;
    setState(() { _progress = saved; _loading = false; _journeySaved = false; });
    if (saved?.completed == true) await _record(saved!);
  }

  Future<void> _start({bool fresh = false}) async {
    final story = _story;
    if (story == null) return;
    setState(() => _busy = true);
    if (fresh) await StoryPathEngine.instance.clear(story.id);
    final value = await StoryPathEngine.instance.start(story);
    if (!mounted) return;
    setState(() { _progress = value; _journeySaved = false; _busy = false; });
  }

  Future<void> _choose(StoryChoice choice) async {
    final story = _story;
    final current = _progress;
    if (story == null || current == null || _busy) return;
    setState(() => _busy = true);
    final value = await StoryPathEngine.instance.choose(story, current, choice);
    if (!mounted) return;
    setState(() { _progress = value; _busy = false; });
    if (value.completed) await _record(value);
  }

  Future<void> _record(StoryPathProgress value) async {
    final ending = value.endingId;
    if (ending == null) return;
    await MindMatchJourney.instance.complete(
      eventId: 'story:${value.storyId}:$ending',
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
          leading: _story == null ? null : IconButton(
            onPressed: () => setState(() { _story = null; _progress = null; }),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(_copy('STORY LIBRARY', 'مكتبة القصص', 'BIBLIOTHÈQUE'),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
        ),
        body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _story == null ? _library()
          : _progress == null ? _storyIntro()
          : _progress!.completed ? _ending() : _scene(),
      ),
    );
  }

  Widget _library() => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      _hero(_copy('15 journeys. 315 turning points.', '15 رحلة و315 موقفاً مؤثراً', '15 récits. 315 moments décisifs.'),
        _copy('Choose a story. Every one contains 21 moments, recurring characters, meaningful decisions and a story-specific reflection.',
          'اختر قصة. تحتوي كل قصة على 21 موقفاً وشخصيات متكررة وقرارات مؤثرة وقراءة خاصة بقراراتك.',
          'Choisis un récit. Chacun contient 21 moments, des personnages récurrents, des décisions et une réflexion dédiée.'),
        Icons.auto_stories_rounded),
      const SizedBox(height: 16),
      for (var i = 0; i < StoryLibrary.all.length; i++) ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(
            'assets/images/stories/${StoryLibrary.all[i].id}/cover.webp',
            height: 142,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _imageFallback(StoryLibrary.all[i].title.forLanguage(_lang), 142),
          ),
        ),
        const SizedBox(height: 7),
        _choice(
          '${i + 1}. ${StoryLibrary.all[i].title.forLanguage(_lang)}',
          StoryLibrary.all[i].intro.forLanguage(_lang),
          Icons.menu_book_rounded,
          () => _openStory(StoryLibrary.all[i]),
        ),
        const SizedBox(height: 9),
      ],
    ],
  );

  Widget _storyIntro() {
    final story = _story!;
    return ListView(padding: const EdgeInsets.all(22), children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(
          'assets/images/stories/${story.id}/cover.webp',
          height: 190,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _imageFallback(story.title.forLanguage(_lang), 190),
        ),
      ),
      const SizedBox(height: 12),
      _hero(story.title.forLanguage(_lang), story.intro.forLanguage(_lang), Icons.auto_stories_rounded),
      const SizedBox(height: 14),
      _section(_copy('MAIN CHARACTERS', 'الشخصيات الرئيسية', 'PERSONNAGES PRINCIPAUX')),
      for (final character in story.characters) _tag(character),
      _section(_copy('ILLUSTRATION DIRECTION', 'التوجيه البصري', 'DIRECTION VISUELLE')),
      Text(_copy('Each moment has a scene brief for the art pipeline. Visual assets can be produced from these descriptions.',
        'لكل موقف وصف بصري مخصص يمكن استخدامه لإنتاج الرسوم لاحقاً.',
        'Chaque moment possède un brief visuel destiné à la production des illustrations.'),
        style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.5)),
      const SizedBox(height: 14),
      _choice(_progress == null
          ? _copy('Begin this story', 'ابدأ هذه القصة', 'Commencer')
          : _copy('Resume story', 'استكمل القصة', 'Reprendre'),
        _copy('21 story moments with decisions that shape your ending.',
          '21 موقفاً قصصياً تتراكم اختياراتك فيها لتشكيل النهاية.',
          '21 moments où tes choix façonnent la conclusion.'),
        Icons.play_arrow_rounded,
        () => _progress == null ? _start() : setState(() {}),
      ),
      if (_progress != null) ...[
        const SizedBox(height: 8),
        _choice(_copy('Restart from the beginning', 'أعد القصة من البداية', 'Recommencer'),
          _copy('Clear this story progress and start again.', 'امسح تقدم هذه القصة وابدأ من جديد.', 'Effacer la progression et recommencer.'),
          Icons.replay_rounded, () => _start(fresh: true)),
      ],
    ]);
  }

  Widget _scene() {
    final story = _story!;
    final progress = _progress!;
    final node = story.nodes[progress.nodeId];
    if (node == null) return _recovery();
    final momentIndex = progress.choiceIds.length;
    final visual = momentIndex < story.illustrationPrompts.length
        ? story.illustrationPrompts[momentIndex] : '';
    return ListView(key: ValueKey('${story.id}:${node.id}'), padding: const EdgeInsets.all(22), children: [
      Row(children: [
        Expanded(child: Text(story.title.forLanguage(_lang),
          style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900))),
        Text('${progress.choiceIds.length + 1}/21',
          style: const TextStyle(color: mindMuted, fontSize: 11, fontWeight: FontWeight.w800)),
      ]),
      const SizedBox(height: 8),
      ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(
        value: (progress.choiceIds.length + 1) / 21, minHeight: 5,
        backgroundColor: mindBorder, valueColor: const AlwaysStoppedAnimation(mindLilac))),
      const SizedBox(height: 15),
      ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset(
          'assets/images/stories/${story.id}/scene_${(momentIndex + 1).toString().padLeft(2, '0')}.webp',
          height: 205,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _imageFallback(node.title.forLanguage(_lang), 205),
        ),
      ),
      const SizedBox(height: 12),
      _hero(node.title.forLanguage(_lang), node.body.forLanguage(_lang), Icons.movie_filter_rounded),
      if (node.dialogue.forLanguage(_lang).isNotEmpty) ...[
        const SizedBox(height: 10),
        Container(padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(14), border: Border.all(color: mindBorder)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_copy('CHARACTER DIALOGUE', 'حوار الشخصيات', 'DIALOGUE'),
              style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900)),
            const SizedBox(height: 7),
            Text(node.dialogue.forLanguage(_lang), style: const TextStyle(fontSize: 11, height: 1.6)),
          ])),
      ],
      if (visual.isNotEmpty) ...[
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(14), border: Border.all(color: mindBorder)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_copy('SCENE ART BRIEF', 'وصف المشهد البصري', 'BRIEF VISUEL'),
              style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(visual, style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.5)),
          ])),
      ],
      const SizedBox(height: 18),
      _section(_copy('WHAT WILL YOU DO?', 'ماذا ستفعل؟', 'QUE VAS-TU FAIRE ?')),
      for (final choice in node.choices) ...[
        _choice(choice.title.forLanguage(_lang), choice.detail.forLanguage(_lang),
          Icons.arrow_forward_rounded, () => _choose(choice)),
        const SizedBox(height: 9),
      ],
      Text(_copy('Your progress is saved separately for this story after every choice.',
        'يُحفظ تقدمك بشكل مستقل لهذه القصة بعد كل اختيار.',
        'Ta progression est sauvegardée séparément pour ce récit après chaque choix.'),
        style: const TextStyle(color: mindMuted, fontSize: 10)),
    ]);
  }

  Widget _ending() {
    final story = _story!;
    final progress = _progress!;
    final ending = story.endings[progress.endingId];
    if (ending == null) return _recovery();
    final tags = progress.consequences.toList()..sort();
    return ListView(padding: const EdgeInsets.all(22), children: [
      _hero(_copy('YOUR ENDING', 'نهايتك', 'TA CONCLUSION'),
        ending.forLanguage(_lang), Icons.auto_awesome_rounded),
      const SizedBox(height: 16),
      _section(_copy('STORY-SPECIFIC REPORT', 'تقرير خاص بالقصة', 'RAPPORT DU RÉCIT')),
      Text(story.reportFocus, style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.5)),
      const SizedBox(height: 10),
      Text(_copy('Decision themes from your actual choices:', 'الموضوعات المستخلصة من اختياراتك الفعلية:', 'Thèmes issus de tes choix réels :'),
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
      const SizedBox(height: 8),
      for (final tag in tags) _tag(_consequenceLabel(tag)),
      const SizedBox(height: 16),
      _section(_copy('YOUR DECISION JOURNEY', 'رحلة قراراتك', 'TES DÉCISIONS')),
      Text(_copy(
        'A review of the choices you actually made, in the order they shaped the story.',
        'مراجعة لاختياراتك الفعلية بالترتيب الذي ساهمت به في تشكيل القصة.',
        'Un aperçu de tes choix réels, dans l’ordre où ils ont façonné le récit.'),
        style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5)),
      const SizedBox(height: 10),
      for (var index = 0; index < progress.choiceIds.length; index++) ...[
        _decisionReview(story, progress, index),
        const SizedBox(height: 7),
      ],
      const SizedBox(height: 10),
      Text(_journeySaved
        ? _copy('Ending recorded in Mind Journey.', 'سُجلت النهاية في رحلة العقل.', 'Fin enregistrée dans le parcours mental.')
        : _copy('Choices and ending are saved on this device.', 'اختياراتك ونهايتك محفوظة على هذا الجهاز.', 'Tes choix et ta fin sont enregistrés sur cet appareil.'),
        style: const TextStyle(color: mindMuted, fontSize: 10)),
      const SizedBox(height: 18),
      _choice(_copy('Replay this story', 'أعد هذه القصة', 'Rejouer ce récit'),
        _copy('Make different decisions and explore another ending.', 'اتخذ قرارات مختلفة واكتشف نهاية أخرى.', 'Fais d’autres choix et découvre une autre fin.'),
        Icons.replay_rounded, () => _start(fresh: true)),
      const SizedBox(height: 8),
      _choice(_copy('Back to story library', 'العودة إلى مكتبة القصص', 'Retour à la bibliothèque'),
        _copy('Choose another story.', 'اختر قصة أخرى.', 'Choisir un autre récit.'),
        Icons.library_books_rounded, () => setState(() { _story = null; _progress = null; })),
    ]);
  }

  Widget _recovery() => Center(child: FilledButton(
    onPressed: () => _start(fresh: true),
    child: Text(_copy('Restart story', 'أعد القصة', 'Recommencer')),
  ));

  String _consequenceLabel(String tag) {
    const translations = <String, List<String>>{
      'care': ['الرعاية والاهتمام', 'Attention et bienveillance'],
      'continuity': ['الاستمرارية', 'Continuité'],
      'courage': ['الشجاعة', 'Courage'],
      'empathy': ['التعاطف', 'Empathie'],
      'experimentation': ['التجربة والتعلم', 'Expérimentation et apprentissage'],
      'information_seeking': ['البحث عن المعلومات', 'Recherche d’informations'],
      'initiative': ['المبادرة', 'Initiative'],
      'responsibility': ['تحمل المسؤولية', 'Responsabilité'],
      'reflection': ['التأمل', 'Réflexion'],
      'adaptability': ['التكيف', 'Adaptabilité'],
      'openness': ['الانفتاح', 'Ouverture'],
      'patience': ['الصبر', 'Patience'],
      'boldness': ['الجرأة', 'Audace'],
      'analysis': ['التحليل', 'Analyse'],
      'caution': ['التروي والحذر', 'Prudence'],
      'trust': ['الثقة', 'Confiance'],
      'exploration': ['الاستكشاف', 'Exploration'],
      'personal_connection': ['العلاقات الإنسانية', 'Lien humain'],
      'commitment': ['الالتزام', 'Engagement'],
      'focus': ['التركيز', 'Concentration'],
    };
    final values = translations[tag];
    if (values == null) return tag.replaceAll('_', ' ');
    return _lang == 'ar' ? values[0] : _lang == 'fr' ? values[1] : tag.replaceAll('_', ' ');
  }

  Widget _decisionReview(StoryDefinition story, StoryPathProgress progress, int index) {
    final node = story.nodes['moment_${index + 1}'];
    if (node == null) return const SizedBox.shrink();
    final choiceId = progress.choiceIds[index];
    StoryChoice? selected;
    for (final choice in node.choices) {
      if (choice.id == choiceId) { selected = choice; break; }
    }
    if (selected == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: mindSurface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: mindBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${index + 1}. ${node.title.forLanguage(_lang)}',
          style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Text(selected.title.forLanguage(_lang),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(selected.detail.forLanguage(_lang),
          style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.45)),
      ]),
    );
  }

  Widget _imageFallback(String label, double height) => Container(
    height: height,
    width: double.infinity,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF39204F), Color(0xFF171326)],
      ),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: mindLilac.withOpacity(.45)),
    ),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.auto_stories_rounded, color: mindGold, size: 34),
      const SizedBox(height: 8),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Text(label, textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
      ),
    ]),
  );

  Widget _section(String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(value, style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .7)),
  );

  Widget _tag(String value) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
    decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(11), border: Border.all(color: mindBorder)),
    child: Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
  );

  Widget _hero(String title, String body, IconData icon) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(23),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF49316F), Color(0xFF211832), Color(0xFF15121F)]),
      border: Border.all(color: const Color(0xFF8065B4)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: mindGold, size: 30),
      const SizedBox(height: 14),
      Text(title, style: const TextStyle(color: mindGold, fontSize: 12, fontWeight: FontWeight.w900)),
      const SizedBox(height: 9),
      Text(body, style: const TextStyle(fontSize: 15, height: 1.6, fontWeight: FontWeight.w700)),
    ]),
  );

  Widget _choice(String title, String subtitle, IconData icon, VoidCallback onTap) => Material(
    color: mindSurface, borderRadius: BorderRadius.circular(16),
    child: InkWell(onTap: _busy ? null : onTap, borderRadius: BorderRadius.circular(16),
      child: Container(padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: mindBorder)),
        child: Row(children: [
          Icon(icon, color: mindLilac, size: 21),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.45)),
          ])),
          const Icon(Icons.arrow_forward_ios_rounded, color: mindMuted, size: 13),
        ])),
    ),
  );
}
