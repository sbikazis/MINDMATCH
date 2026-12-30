import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/core/widgets/mindmatch_asset_image.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/stories/data/story_progress_store.dart';
import 'package:mindmatch/features/stories/domain/story_path_engine.dart';

class StoryPathsScreen extends StatefulWidget {
  const StoryPathsScreen({super.key});

  @override
  State<StoryPathsScreen> createState() => _StoryPathsScreenState();
}

class _StoryPathsScreenState extends State<StoryPathsScreen> {
  late final Future<void> _loadFuture;
  StoryPath? _selectedStory;
  StoryPathProgress? _progress;
  StoryReport? _report;

  String get _language => Localizations.localeOf(context).languageCode;
  bool get _rtl => _language == 'ar';

  String _copy(String en, String ar, String fr) => switch (_language) {
    'ar' => ar,
    'fr' => fr,
    _ => en,
  };

  @override
  void initState() {
    super.initState();
    _loadFuture = _load();
  }

  Future<void> _load() async {
    await StoryProgressStore.instance.load();
    await MindMatchJourney.instance.load();
  }

  Future<void> _openStory(StoryPath story) async {
    final existing = StoryProgressStore.instance.forStory(story.id);
    final progress = existing.inProgress || existing.decisions.length == story.decisionCount
        ? existing
        : existing.startAgain();
    if (!existing.inProgress && existing.decisions.length != story.decisionCount) {
      await StoryProgressStore.instance.save(story.id, progress);
    }
    if (!mounted) return;
    setState(() {
      _selectedStory = story;
      _progress = progress;
      _report = progress.decisions.length == story.decisionCount
          ? story.report(progress, language: _language)
          : null;
    });
  }

  Future<void> _choose(StoryChoice choice) async {
    final story = _selectedStory;
    final progress = _progress;
    if (story == null || progress == null || !progress.inProgress) return;
    final scene = story.sceneAt(
      progress.sceneIndex,
      language: _language,
      previousSignal: progress.lastSignal,
    );
    final next = progress.choose(scene, choice);
    if (identical(next, progress)) return;

    if (next.sceneIndex == story.decisionCount) {
      final report = story.report(next, language: _language);
      final completed = next.discoverEnding(report.endingId);
      final priorStoryEnding = MindMatchJourney.instance.snapshot.value.completedEventIds
          .any((id) => id.startsWith('story:' + story.id + ':'));
      final activity = progress.discoveredEndingIds.isEmpty && !priorStoryEnding
          ? MindJourneyActivity.story
          : MindJourneyActivity.alternateStoryEnding;
      await StoryProgressStore.instance.save(story.id, completed);
      await MindMatchJourney.instance.complete(
        eventId: 'story:' + story.id + ':ending:' + report.endingId,
        activity: activity,
      );
      if (!mounted) return;
      setState(() {
        _progress = completed;
        _report = report;
      });
      return;
    }

    await StoryProgressStore.instance.save(story.id, next);
    if (!mounted) return;
    setState(() => _progress = next);
  }

  Future<void> _replay() async {
    final story = _selectedStory;
    final progress = _progress;
    if (story == null || progress == null) return;
    final restarted = progress.startAgain();
    await StoryProgressStore.instance.save(story.id, restarted);
    if (!mounted) return;
    setState(() {
      _progress = restarted;
      _report = null;
    });
  }

  void _backToLibrary() => setState(() {
    _selectedStory = null;
    _progress = null;
    _report = null;
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
      child: FutureBuilder<void>(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              backgroundColor: mindBackground,
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return Scaffold(
              backgroundColor: mindBackground,
              appBar: AppBar(
                backgroundColor: mindBackground,
                title: Text(_copy('STORY PATHS', 'مسارات القصص', 'PARCOURS NARRATIFS')),
              ),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off_rounded, color: mindLilac, size: 38),
                      const SizedBox(height: 12),
                      Text(
                        _copy(
                          'The story library could not be loaded. Please reopen this page.',
                          'تعذر تحميل مكتبة القصص. يرجى إعادة فتح هذه الصفحة.',
                          'La bibliothèque n’a pas pu être chargée. Rouvre cette page.',
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          return Scaffold(
            backgroundColor: mindBackground,
            appBar: AppBar(
              backgroundColor: mindBackground,
              leading: _selectedStory == null
                  ? null
                  : IconButton(
                      tooltip: _copy('Back to stories', 'العودة إلى القصص', 'Retour aux histoires'),
                      onPressed: _backToLibrary,
                      icon: Icon(_rtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded),
                    ),
              title: Text(
                _selectedStory == null
                    ? _copy('STORY PATHS', 'مسارات القصص', 'PARCOURS NARRATIFS')
                    : _selectedStory!.title(_language),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: .7),
              ),
            ),
            body: _selectedStory == null
                ? _library()
                : _report == null
                    ? _scenePlayer()
                    : _endingReport(),
          );
        },
      ),
    );
  }

  Widget _library() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF49316F), Color(0xFF211832), Color(0xFF15121F)],
            ),
            border: Border.all(color: const Color(0xFF8065B4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.auto_stories_rounded, color: mindGold, size: 30),
              const SizedBox(height: 12),
              Text(
                _copy('YOUR CHOICES WRITE THE STORY', 'اختياراتك تكتب الحكاية', 'TES CHOIX ÉCRIVENT L’HISTOIRE'),
                style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8),
              ),
              const SizedBox(height: 8),
              Text(
                _copy(
                  '15 worlds. 21 decisions in every journey. Discover how one choice changes what happens next.',
                  '15 عالماً، و21 قراراً في كل رحلة. اكتشف كيف يغيّر اختيار واحد ما يحدث لاحقاً.',
                  '15 univers. 21 décisions par aventure. Découvre comment un choix transforme la suite.',
                ),
                style: const TextStyle(fontSize: 14, height: 1.55, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _stat(Icons.route_rounded, '15', _copy('stories', 'قصة', 'histoires')),
                  const SizedBox(width: 18),
                  _stat(Icons.account_tree_outlined, '21', _copy('decisions each', 'قراراً لكل قصة', 'décisions chacune')),
                  const SizedBox(width: 18),
                  _stat(Icons.flag_outlined, '3', _copy('ending paths', 'نهايات محتملة', 'fins possibles')),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          _copy('CHOOSE YOUR WORLD', 'اختر عالمك', 'CHOISIS TON UNIVERS'),
          style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: storyPaths.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 236,
          ),
          itemBuilder: (context, index) => _storyCard(storyPaths[index]),
        ),
      ],
    );
  }

  Widget _stat(IconData icon, String value, String label) => Expanded(
    child: Row(
      children: [
        Icon(icon, color: mindLilac, size: 16),
        const SizedBox(width: 5),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: mindMuted, fontSize: 8)),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _storyCard(StoryPath story) {
    final progress = StoryProgressStore.instance.forStory(story.id);
    final isResume = progress.inProgress;
    final isComplete = progress.decisions.length == story.decisionCount;
    final action = isResume
        ? _copy('CONTINUE', 'تابع', 'CONTINUER')
        : isComplete
            ? _copy('VIEW REPORT', 'عرض التقرير', 'VOIR LE RAPPORT')
            : _copy('START STORY', 'ابدأ القصة', 'COMMENCER');
    return Material(
      color: mindSurface,
      borderRadius: BorderRadius.circular(19),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openStory(story),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MindMatchAssetImage(
                    assetPath: story.coverAsset,
                    width: double.infinity,
                    height: double.infinity,
                    fallbackIcon: Icons.auto_stories_rounded,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xDD100D18)],
                        stops: [0.25, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 9,
                    child: Text(
                      story.title(_language),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, height: 1.2),
                    ),
                  ),
                  if (progress.discoveredEndingIds.isNotEmpty)
                    Positioned(
                      top: 9,
                      right: 9,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(color: const Color(0xDD171321), borderRadius: BorderRadius.circular(20)),
                        child: Text(
                          progress.discoveredEndingIds.length.toString() + '/3',
                          style: const TextStyle(color: mindGold, fontSize: 9, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    story.premise(_language),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: mindMuted, fontSize: 9, height: 1.35),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isResume
                              ? _copy('DECISION ', 'القرار ', 'DÉCISION ') +
                                  progress.sceneIndex.toString() +
                                  '/21'
                              : isComplete
                                  ? _copy('ENDING FOUND', 'تم اكتشاف نهاية', 'FIN DÉCOUVERTE')
                                  : _copy('21 DECISIONS', '21 قراراً', '21 DÉCISIONS'),
                          style: const TextStyle(color: mindLilac, fontSize: 8, fontWeight: FontWeight.w900),
                        ),
                      ),
                      Text(action, style: const TextStyle(color: mindGold, fontSize: 8, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scenePlayer() {
    final story = _selectedStory!;
    final progress = _progress!;
    final scene = story.sceneAt(
      progress.sceneIndex,
      language: _language,
      previousSignal: progress.lastSignal,
    );
    return ListView(
      key: ValueKey(story.id + ':scene:' + scene.index.toString()),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _copy('DECISION ', 'القرار ', 'DÉCISION ') +
                    (scene.index + 1).toString() +
                    _copy(' OF 21', ' من 21', ' SUR 21'),
                style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8),
              ),
            ),
            Text(
              (scene.index + 1).toString() + '/21',
              style: const TextStyle(color: mindMuted, fontSize: 10, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: (scene.index + 1) / story.decisionCount,
            minHeight: 6,
            backgroundColor: mindSurfaceRaised,
            valueColor: const AlwaysStoppedAnimation<Color>(mindMagenta),
          ),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(
            height: 218,
            width: double.infinity,
            child: MindMatchAssetImage(
              assetPath: scene.imageAsset,
              width: double.infinity,
              height: 218,
              fallbackIcon: Icons.auto_stories_rounded,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(scene.title, style: const TextStyle(color: mindGold, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: .8)),
        const SizedBox(height: 9),
        Text(scene.narrative, style: const TextStyle(fontSize: 16, height: 1.65, fontWeight: FontWeight.w600)),
        const SizedBox(height: 22),
        Text(
          _copy('WHAT WILL YOU DO?', 'ماذا ستفعل؟', 'QUE VAS-TU FAIRE ?'),
          style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8),
        ),
        const SizedBox(height: 11),
        for (final choice in scene.choices) ...[
          _choiceCard(choice),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 4),
        Center(
          child: Text(
            _copy('Your choices change later scenes and the ending.', 'اختياراتك تغيّر المشاهد اللاحقة والنهاية.', 'Tes choix changent les scènes suivantes et la fin.'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: mindMuted, fontSize: 10),
          ),
        ),
      ],
    );
  }

  Widget _choiceCard(StoryChoice choice) {
    final color = switch (choice.signal) {
      StorySignal.curiosity => mindLilac,
      StorySignal.courage => mindGold,
      StorySignal.care => mindMagenta,
    };
    final icon = switch (choice.signal) {
      StorySignal.curiosity => Icons.search_rounded,
      StorySignal.courage => Icons.bolt_rounded,
      StorySignal.care => Icons.favorite_border_rounded,
    };
    return Material(
      color: mindSurface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: () => _choose(choice),
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: color.withOpacity(.34)),
          ),
          child: Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(13)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(choice.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text(choice.description, style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.45)),
                  ],
                ),
              ),
              Icon(_rtl ? Icons.arrow_back_ios_rounded : Icons.arrow_forward_ios_rounded, color: color, size: 13),
            ],
          ),
        ),
      ),
    );
  }

  Widget _endingReport() {
    final story = _selectedStory!;
    final progress = _progress!;
    final report = _report!;
    final endingImage = story.sceneAsset(21);
    final total = report.totalDecisions == 0 ? 1 : report.totalDecisions;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(
            height: 205,
            child: MindMatchAssetImage(
              assetPath: endingImage,
              width: double.infinity,
              height: 205,
              fallbackIcon: Icons.flag_rounded,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          _copy('YOUR STORY ENDING', 'نهاية قصتك', 'LA FIN DE TON HISTOIRE'),
          style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
        ),
        const SizedBox(height: 8),
        Text(report.endingTitle, style: const TextStyle(color: mindGold, fontSize: 25, fontWeight: FontWeight.w900, height: 1.15)),
        const SizedBox(height: 10),
        Text(report.endingNarrative, style: const TextStyle(fontSize: 15, height: 1.65)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: mindSurface,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: mindBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_copy('WHAT YOUR DECISIONS SHOWED', 'ما أظهرته قراراتك', 'CE QUE TES DÉCISIONS RÉVÈLENT'),
                style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .6)),
              const SizedBox(height: 10),
              Text(report.interpretation, style: const TextStyle(fontSize: 12, height: 1.6)),
              const SizedBox(height: 17),
              for (final signal in StorySignal.values) ...[
                Row(
                  children: [
                    Expanded(child: Text(_signalLabel(signal), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800))),
                    Text(
                      (report.scores[signal] ?? 0).toString() + '/' + total.toString(),
                      style: const TextStyle(color: mindMuted, fontSize: 10, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (report.scores[signal] ?? 0) / total,
                    minHeight: 7,
                    backgroundColor: mindSurfaceRaised,
                    valueColor: AlwaysStoppedAnimation<Color>(switch (signal) {
                      StorySignal.curiosity => mindLilac,
                      StorySignal.courage => mindGold,
                      StorySignal.care => mindMagenta,
                    }),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
        const SizedBox(height: 17),
        Text(_copy('DECISIONS THAT SHAPED THIS ENDING', 'قرارات صنعت هذه النهاية', 'LES DÉCISIONS QUI ONT FAÇONNÉ CETTE FIN'),
          style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .6)),
        const SizedBox(height: 9),
        for (final decision in report.evidence) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(14), border: Border.all(color: mindBorder)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(decision.sceneTitle, style: const TextStyle(color: mindMuted, fontSize: 9, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(decision.choiceTitle, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
        const SizedBox(height: 9),
        Text(
          _copy('ENDINGS DISCOVERED', 'النهايات المكتشفة', 'FINS DÉCOUVERTES') +
              '  ' + progress.discoveredEndingIds.length.toString() + '/3',
          style: const TextStyle(color: mindGold, fontSize: 11, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 5),
        Text(
          _copy('Replay to explore a different decision pattern and uncover another ending. This reflection describes this story only; it is not a personality diagnosis.',
            'أعد القصة لتجربة نمط قرارات مختلف واكتشاف نهاية أخرى. هذا التأمل يصف اختياراتك في هذه القصة فقط، وليس تشخيصاً للشخصية.',
            'Rejoue pour explorer d’autres décisions et découvrir une autre fin. Cette réflexion décrit uniquement cette histoire, pas un diagnostic de personnalité.'),
          style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.5),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: _replay,
            icon: const Icon(Icons.replay_rounded),
            label: Text(_copy('EXPLORE ANOTHER PATH', 'استكشف مساراً آخر', 'EXPLORER UN AUTRE PARCOURS')),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _backToLibrary,
          child: Text(_copy('BACK TO ALL STORIES', 'العودة إلى كل القصص', 'RETOUR AUX HISTOIRES')),
        ),
      ],
    );
  }

  String _signalLabel(StorySignal signal) => switch (signal) {
    StorySignal.curiosity => _copy('Curiosity & evidence', 'الفضول والأدلة', 'Curiosité et preuves'),
    StorySignal.courage => _copy('Courage & initiative', 'الشجاعة والمبادرة', 'Courage et initiative'),
    StorySignal.care => _copy('Care & connection', 'الرعاية والتواصل', 'Attention et lien'),
  };

  Widget _imageFallback(IconData icon) => Container(
    color: const Color(0xFF282039),
    alignment: Alignment.center,
    child: Icon(icon, color: mindLilac, size: 42),
  );
}
