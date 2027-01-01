import 'package:flutter/material.dart';

import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/ads/data/mindmatch_ads.dart';
import 'package:mindmatch/features/challenges/presentation/mind_duel_screen.dart';
import 'package:mindmatch/features/daily/data/mindmatch_retention.dart';
import 'package:mindmatch/features/daily/presentation/daily_mind_moment_screen.dart';
import 'package:mindmatch/features/discover/presentation/pages/custom_challenge_screen.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/mystery/presentation/mind_mystery_screen.dart';
import 'package:mindmatch/features/quick_play/presentation/quick_choice_modes_screen.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_catalog.dart';
import 'package:mindmatch/features/quiz/presentation/pages/quiz_screen.dart';
import 'package:mindmatch/features/realtime/data/live_room_client.dart';
import 'package:mindmatch/features/realtime/presentation/pages/live_room_screen.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  String _category = 'all';

  static const _colors = [
    Color(0xFFB99AFF), Color(0xFFFFC58A), Color(0xFF85D8CE),
    Color(0xFFFF91B5), Color(0xFF9BB8FF), Color(0xFFFFD58A),
    Color(0xFFB4A0F2), Color(0xFF82C6A9),
  ];

  static IconData _packIcon(String id) => switch (id) {
    'thinking' => Icons.psychology_alt_rounded,
    'logic' => Icons.functions_rounded,
    'creative' => Icons.lightbulb_outline_rounded,
    'chaos' => Icons.bolt_rounded,
    'social' => Icons.groups_rounded,
    'lifestyle' => Icons.headphones_rounded,
    'imagination' => Icons.auto_awesome_rounded,
    'connection' => Icons.diversity_3_rounded,
    'teamwork' => Icons.hub_rounded,
    'creativity' => Icons.palette_outlined,
    'travel' => Icons.explore_rounded,
    'digital' => Icons.devices_rounded,
    'hobbies' => Icons.palette_rounded,
    'reading' => Icons.menu_book_rounded,
    _ => Icons.category_rounded,
  };

  static String _categoryFor(String id) {
    if (const {'thinking', 'logic'}.contains(id)) return 'thinking';
    if (const {'creative', 'creativity', 'imagination'}.contains(id)) return 'creative';
    if (const {'social', 'connection', 'teamwork'}.contains(id)) return 'people';
    return 'explore';
  }

  String _copy(String language, String en, String ar, String fr) =>
      language == 'ar' ? ar : language == 'fr' ? fr : en;

  void _open(Widget screen) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => screen),
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final language = strings.languageCode;
    final isArabic = language == 'ar';
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width < 360 ? 16.0 : 22.0;
    final columns = width >= 720 ? 3 : width < 360 ? 1 : 2;
    final packs = quizPacks.where((pack) => !const {
      'personality', 'emotional', 'ambition', 'deep', 'friendship',
    }.contains(pack.id)).toList(growable: false);
    final visiblePacks = _category == 'all'
        ? packs
        : packs.where((pack) => _categoryFor(pack.id) == _category).toList(growable: false);

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: mindBackground,
        body: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(horizontal, 22, horizontal, 12),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(strings.t('discoverEyebrow'), style: const TextStyle(color: mindLilac, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      Text(strings.t('discoverTitle'), style: const TextStyle(fontSize: 29, height: 1.2, fontWeight: FontWeight.w900, letterSpacing: -.5)),
                      const SizedBox(height: 8),
                      Text(strings.t('discoverBody'), style: const TextStyle(color: mindMuted, fontSize: 13, height: 1.55)),
                      const SizedBox(height: 18),
                      const _DiscoverProgressPanel(),
                      const SizedBox(height: 20),
                      Text(_copy(language, 'TODAY’S EXPERIENCES', 'تجارب اليوم', 'EXPÉRIENCES DU JOUR'),
                        style: const TextStyle(color: mindLilac, fontSize: 10, letterSpacing: .9, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 11),
                      _ActivityCard(
                        icon: Icons.auto_awesome_rounded,
                        color: mindGold,
                        title: _copy(language, 'Daily Surprise', 'مفاجأة اليوم', 'Surprise du jour'),
                        description: _copy(language, 'A short story and three choices that reveal a fresh perspective.', 'قصة قصيرة وثلاثة اختيارات تكشف زاوية جديدة من تفكيرك.', 'Une courte histoire et trois choix pour découvrir une nouvelle perspective.'),
                        onTap: () => _open(const DailyMindMomentScreen()),
                      ),
                      const SizedBox(height: 10),
                      _ActivityCard(
                        icon: Icons.psychology_alt_rounded,
                        color: mindLilac,
                        title: _copy(language, 'Mind Mystery', 'لغز العقول', 'Mystère mental'),
                        description: _copy(language, 'One new logic or lateral-thinking puzzle each day, with a helpful explanation.', 'لغز جديد يومياً في المنطق أو التفكير الجانبي، مع شرح للإجابة.', 'Une énigme de logique ou de réflexion chaque jour, avec une explication.'),
                        onTap: () => _open(const MindMysteryScreen()),
                      ),
                      const SizedBox(height: 10),
                      _ActivityCard(
                        icon: Icons.groups_rounded,
                        color: mindMagenta,
                        title: _copy(language, 'Mind Duel', 'مواجهة العقول', 'Duel des esprits'),
                        description: _copy(language, 'Play solo or challenge a friend with a private invitation code.', 'العب منفرداً أو تحدَّ صديقاً برمز دعوة خاص.', 'Joue en solo ou défie un ami avec un code d’invitation privé.'),
                        onTap: () => _open(const MindDuelScreen()),
                      ),
                      const SizedBox(height: 10),
                      if (LiveRoomClient.isConfigured) ...[
                        _ActivityCard(
                          icon: Icons.wifi_tethering_rounded,
                          color: mindGold,
                          title: strings.t('liveRoomTitle'),
                          description: strings.t('liveRoomIntro'),
                          onTap: () => _open(const LiveRoomScreen()),
                        ),
                        const SizedBox(height: 10),
                      ],
                      _ActivityCard(
                        icon: Icons.bolt_rounded,
                        color: mindLilac,
                        title: _copy(language, 'Would You Rather / 10-Second Sprint', 'ماذا تفضل؟ / تحدي 10 ثوانٍ', 'Tu préfères ? / Sprint 10 s'),
                        description: _copy(language, 'Choose your pace: thoughtful decisions or a quick ten-second round.', 'اختر إيقاعك: قرارات هادئة أو جولة سريعة بعشر ثوانٍ.', 'Choisis ton rythme : réflexion tranquille ou sprint de dix secondes.'),
                        onTap: () => _open(const QuickChoiceModesScreen()),
                      ),
                      const SizedBox(height: 10),
                      _ActivityCard(
                        icon: Icons.shuffle_rounded,
                        color: mindGold,
                        title: strings.t('quickMixTitle'),
                        description: strings.t('quickMixBody'),
                        onTap: () => _open(QuizScreen(questions: quickMixQuestions())),
                      ),
                      const SizedBox(height: 10),
                      _ActivityCard(
                        icon: Icons.all_inclusive_rounded,
                        color: mindLilac,
                        title: strings.t('marathonTitle'),
                        description: strings.t('marathonBody'),
                        onTap: () => _open(QuizScreen(questions: marathonQuestions())),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: () => _open(const CustomChallengeScreen()),
                          icon: const Icon(Icons.tune_rounded, size: 17),
                          label: Text(strings.t('customChallengeCreate'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .4)),
                        ),
                      ),
                      const SizedBox(height: 25),
                      Text(_copy(language, 'EXPLORE BY CATEGORY', 'استكشف حسب التصنيف', 'EXPLORER PAR CATÉGORIE'),
                        style: const TextStyle(color: mindLilac, fontSize: 10, letterSpacing: .9, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: [
                          _categoryChip(language, 'all', _copy(language, 'All', 'الكل', 'Tout')),
                          _categoryChip(language, 'thinking', _copy(language, 'Thinking', 'التفكير', 'Réflexion')),
                          _categoryChip(language, 'creative', _copy(language, 'Creativity', 'الإبداع', 'Créativité')),
                          _categoryChip(language, 'people', _copy(language, 'People', 'العلاقات', 'Relations')),
                          _categoryChip(language, 'explore', _copy(language, 'Lifestyle & discovery', 'الحياة والاكتشاف', 'Vie & découverte')),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(_copy(language, 'PERSONAL QUIZ LIBRARY', 'مكتبة الاختبارات', 'BIBLIOTHÈQUE DES QUIZ'),
                        style: const TextStyle(color: mindGold, fontSize: 10, letterSpacing: .8, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 110),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final pack = visiblePacks[index];
                      final color = _colors[index % _colors.length];
                      final category = _categoryFor(pack.id);
                      final categoryLabel = switch (category) {
                        'thinking' => _copy(language, 'THINKING', 'تفكير', 'RÉFLEXION'),
                        'creative' => _copy(language, 'CREATIVITY', 'إبداع', 'CRÉATIVITÉ'),
                        'people' => _copy(language, 'PEOPLE', 'علاقات', 'RELATIONS'),
                        _ => _copy(language, 'DISCOVERY', 'اكتشاف', 'DÉCOUVERTE'),
                      };
                      return Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                        child: Ink(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF29203D), Color(0xFF151120)],
                            ),
                            border: Border.all(color: color.withOpacity(.24)),
                            boxShadow: [BoxShadow(color: color.withOpacity(.055), blurRadius: 20, offset: const Offset(0, 8))],
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () => _open(QuizScreen(
                              questions: pack.questions,
                              assessmentId: const {'thinking', 'hobbies', 'reading'}.contains(pack.id) ? pack.id : null,
                            )),
                            child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 44, height: 44, alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                                            colors: [color.withOpacity(.24), color.withOpacity(.07)]),
                                          borderRadius: BorderRadius.circular(15),
                                          border: Border.all(color: color.withOpacity(.25)),
                                        ),
                                        child: Icon(_packIcon(pack.id), color: color, size: 23),
                                      ),
                                      const Spacer(),
                                      Icon(isArabic ? Icons.north_west_rounded : Icons.north_east_rounded, color: color.withOpacity(.72), size: 16),
                                    ],
                                  ),
                                  const Spacer(),
                                  Text(strings.t(pack.titleKey), maxLines: 1, overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                                  const SizedBox(height: 5),
                                  Text(strings.t(pack.descriptionKey), maxLines: 2, overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: mindMuted, fontSize: 9, height: 1.35)),
                                  const Spacer(),
                                  Row(
                                    children: [
                                      Expanded(child: Text(categoryLabel, maxLines: 1, overflow: TextOverflow.ellipsis,
                                        style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .45))),
                                      Text('${pack.questions.length} ${strings.t('questionsShort')}',
                                        style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w900)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: visiblePacks.length,
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: width < 360 ? 164 : 178,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 112),
                  child: const MindMatchNativeAd(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryChip(String language, String value, String label) => ChoiceChip(
    label: Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
    selected: _category == value,
    onSelected: (_) => setState(() => _category = value),
    selectedColor: mindPurple.withOpacity(.24),
    backgroundColor: mindSurface,
    side: BorderSide(color: _category == value ? mindLilac : mindBorder),
    labelStyle: TextStyle(color: _category == value ? mindLilac : mindMuted),
    showCheckmark: false,
  );
}

class _DiscoverProgressPanel extends StatefulWidget {
  const _DiscoverProgressPanel();

  @override
  State<_DiscoverProgressPanel> createState() => _DiscoverProgressPanelState();
}

class _DiscoverProgressPanelState extends State<_DiscoverProgressPanel> {
  String _copy(String language, String en, String ar, String fr) =>
      language == 'ar' ? ar : language == 'fr' ? fr : en;

  @override
  void initState() {
    super.initState();
    MindMatchRetention.instance.load();
    MindMatchHistory.instance.load();
    MindMatchJourney.instance.load();
  }

  String _dayKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  int _weeklyActivities(List<QuizHistoryEntry> entries, Set<String> events) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
    final quizCount = entries.where((entry) =>
      !entry.completedAt.isBefore(start) && !entry.completedAt.isAfter(now)).length;
    final eventCount = events.where((id) {
      final datePart = id.substring(id.lastIndexOf(':') + 1);
      final date = DateTime.tryParse(datePart);
      return date != null && !date.isBefore(start) && !date.isAfter(now);
    }).length;
    return quizCount + eventCount;
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final today = _dayKey(DateTime.now());
    return ValueListenableBuilder<RetentionSnapshot>(
      valueListenable: MindMatchRetention.instance.snapshot,
      builder: (context, retention, _) =>
        ValueListenableBuilder<List<QuizHistoryEntry>>(
          valueListenable: MindMatchHistory.instance.entries,
          builder: (context, entries, _) =>
            ValueListenableBuilder<MindJourneySnapshot>(
              valueListenable: MindMatchJourney.instance.snapshot,
              builder: (context, journey, _) {
                final mysteryDone = journey.completedEventIds.contains('mystery:$today');
                final weekly = _weeklyActivities(entries, journey.completedEventIds);
                final recommendedTitle = !retention.completedToday
                    ? _copy(language, 'Daily Surprise', 'مفاجأة اليوم', 'Surprise du jour')
                    : !mysteryDone
                        ? _copy(language, 'Mind Mystery', 'لغز العقول', 'Mystère mental')
                        : _copy(language, 'Quick Mix', 'مزيج سريع', 'Mix rapide');
                final recommendedBody = !retention.completedToday
                    ? _copy(language, 'Start with a short story and three choices.', 'ابدأ بقصة قصيرة وثلاثة اختيارات.', 'Commence par une courte histoire et trois choix.')
                    : !mysteryDone
                        ? _copy(language, 'Try today’s small logic challenge.', 'جرّب تحدي المنطق اليوم.', 'Essaie le petit défi logique du jour.')
                        : _copy(language, 'Explore a fresh set of questions.', 'اكتشف مجموعة جديدة من الأسئلة.', 'Découvre une nouvelle série de questions.');
                final VoidCallback recommendationTap = !retention.completedToday
                    ? () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DailyMindMomentScreen()))
                    : !mysteryDone
                        ? () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MindMysteryScreen()))
                        : () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => QuizScreen(questions: quickMixQuestions())));
                return Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(23),
                    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [Color(0xFF302448), Color(0xFF191426)]),
                    border: Border.all(color: mindLilac.withOpacity(.28)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Icon(Icons.insights_rounded, color: mindGold, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_copy(language, 'YOUR MIND JOURNEY', 'رحلتك الذهنية', 'TON PARCOURS MENTAL'),
                          style: const TextStyle(color: mindGold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .8))),
                        Text(_copy(language, 'WEEKLY', 'أسبوعي', 'SEMAINE'),
                          style: const TextStyle(color: mindMuted, fontSize: 8, fontWeight: FontWeight.w900)),
                      ]),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          _stat(entries.length.toString(), _copy(language, 'Quizzes', 'اختبارات', 'Quiz')),
                          const SizedBox(width: 9),
                          _stat(retention.currentStreak.toString(), _copy(language, 'Day streak', 'أيام متتالية', 'Jours de suite')),
                          const SizedBox(width: 9),
                          _stat(journey.totalXp.toString(), 'XP'),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(children: [
                        Expanded(child: Text(_copy(language, 'This week’s activity', 'نشاط هذا الأسبوع', 'Activité de la semaine'),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800))),
                        Text('${weekly.clamp(0, 99)} / 3', style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900)),
                      ]),
                      const SizedBox(height: 7),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: (weekly / 3).clamp(0.0, 1.0).toDouble(),
                          minHeight: 5,
                          backgroundColor: mindSurfaceRaised,
                          valueColor: const AlwaysStoppedAnimation<Color>(mindPurple),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Material(
                        color: mindSurface.withOpacity(.75),
                        borderRadius: BorderRadius.circular(15),
                        child: InkWell(
                          onTap: recommendationTap,
                          borderRadius: BorderRadius.circular(15),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(children: [
                              const Icon(Icons.auto_awesome_rounded, color: mindLilac, size: 20),
                              const SizedBox(width: 10),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(_copy(language, 'SUGGESTED NEXT', 'الخطوة المقترحة', 'PROCHAINE ÉTAPE'),
                                  style: const TextStyle(color: mindLilac, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .7)),
                                const SizedBox(height: 4),
                                Text(recommendedTitle, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                                const SizedBox(height: 2),
                                Text(recommendedBody, style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.4)),
                              ])),
                              Icon(language == 'ar' ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded, color: mindLilac, size: 17),
                            ]),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ),
    );
  }

  Widget _stat(String value, String label) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 7),
      decoration: BoxDecoration(color: mindSurface.withOpacity(.8), borderRadius: BorderRadius.circular(13)),
      child: Column(children: [
        Text(value, style: const TextStyle(color: mindLilac, fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 3),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: mindMuted, fontSize: 8, fontWeight: FontWeight.w700)),
      ]),
    ),
  );
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: mindSurface,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: color.withOpacity(.28)),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [color.withOpacity(.23), color.withOpacity(.07)]),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 3),
                    Text(description, style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Directionality.of(context) == TextDirection.rtl
                  ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
                color: color, size: 17),
            ],
          ),
        ),
      ),
    );
  }
}
