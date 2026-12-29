import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/core/widgets/mindmatch_asset_image.dart';
import 'package:mindmatch/features/ads/data/mindmatch_ads.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_catalog.dart';
import 'package:mindmatch/features/discover/presentation/pages/custom_challenge_screen.dart';
import 'package:mindmatch/features/discover/presentation/pages/mind_mystery_screen.dart';
import 'package:mindmatch/features/daily/presentation/daily_mind_moment_screen.dart';
import 'package:mindmatch/features/quiz/presentation/pages/quiz_screen.dart';
import 'package:mindmatch/features/quick_play/presentation/quick_choice_modes_screen.dart';
import 'package:mindmatch/features/stories/presentation/story_paths_screen.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';
import 'package:mindmatch/features/realtime/data/live_room_client.dart';
import 'package:mindmatch/features/realtime/presentation/pages/live_room_screen.dart';

Widget _featureCard(BuildContext context, {required IconData icon, required Color color, required String title, required String description, required String action, required VoidCallback onTap}) {
  return Material(
    color: mindSurface,
    borderRadius: BorderRadius.circular(19),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Container(width: 46, height: 46, alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [color.withOpacity(.25), color.withOpacity(.07)]),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: color.withOpacity(.32)),
            ),
            child: Icon(icon, color: color, size: 24)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
            const SizedBox(height: 3),
            Text(description, style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45)),
          ])),
          Container(
            width: 66, height: 66,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [color.withOpacity(.24), const Color(0xFF171326)]),
              border: Border.all(color: color.withOpacity(.35)),
            ),
            child: Stack(alignment: Alignment.center, children: [
              Positioned(right: -12, top: -12, child: Container(width: 44, height: 44,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color.withOpacity(.35), width: 1.5)))),
              Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icon, color: color, size: 27),
                const SizedBox(height: 2),
                Text(action.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: color, fontSize: 7, fontWeight: FontWeight.w900)),
              ]),
              Positioned(bottom: 5, right: 6, child: Icon(Icons.auto_awesome_rounded, color: color.withOpacity(.8), size: 10)),
            ]),
          ),
        ]),
      ),
    ),
  );
}

Widget _discoverImageTile(BuildContext context, {required String image, required String title, required VoidCallback onTap}) {
  return Material(
    color: mindSurface,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Stack(fit: StackFit.expand, children: [
        MindMatchAssetImage(
          assetPath: image,
          width: double.infinity,
          height: double.infinity,
          fallbackIcon: Icons.explore_outlined,
        ),
        const DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Colors.transparent, Color(0xE6090817)]))),
        Positioned(left: 12, right: 12, bottom: 11,
          child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white))),
      ]),
    ),
  );
}

final _catalogGroups = <(String, String, String, List<dynamic>)>[
  ('فهم الذات', 'Mieux se connaître', 'Understand yourself', quizPacks.where((p) => const {'personality','thinking','emotional','emotional_intelligence','philosophy'}.contains(p.id)).toList()),
  ('العلاقات والتواصل', 'Relations et communication', 'Relationships & communication', quizPacks.where((p) => const {'friendship','social','connection','teamwork'}.contains(p.id)).toList()),
  ('الخيال والتفكير', 'Imagination et réflexion', 'Imagination & thinking', quizPacks.where((p) => const {'creative','creativity','deep','chaos','imagination','logic'}.contains(p.id)).toList()),
  ('الحياة والاهتمامات', 'Vie et centres d’intérêt', 'Life & interests', quizPacks.where((p) => const {'professional_interests','ambition','lifestyle','travel','digital','hobbies','reading'}.contains(p.id)).toList()),
];

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  static const _colors = [Color(0xFFB99AFF), Color(0xFFFFC58A), Color(0xFF85D8CE), Color(0xFFFF91B5), Color(0xFF9BB8FF), Color(0xFFFFD58A), Color(0xFFB4A0F2), Color(0xFF82C6A9)];
  static IconData _packIcon(String id) => switch (id) {
    'personality' => Icons.person_search_rounded,
    'thinking' => Icons.psychology_alt_rounded,
    'emotional' => Icons.favorite_border_rounded,
    'logic' => Icons.functions_rounded,
    'creative' => Icons.lightbulb_outline_rounded,
    'friendship' => Icons.handshake_rounded,
    'deep' => Icons.nights_stay_rounded,
    'chaos' => Icons.bolt_rounded,
    'social' => Icons.groups_rounded,
    'lifestyle' => Icons.headphones_rounded,
    'ambition' => Icons.rocket_launch_rounded,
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

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final isArabic = s.languageCode == 'ar';
    final screenWidth = MediaQuery.sizeOf(context).width;
    final gridColumns = screenWidth >= 720 ? 3 : screenWidth < 360 ? 1 : 2;
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(screenWidth < 360 ? 16 : 22, 22, screenWidth < 360 ? 16 : 22, 12),
              sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.t('discoverEyebrow'), style: TextStyle(color: mindLilac, fontSize: 10, letterSpacing: isArabic ? 0 : 1.5, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Text(s.t('discoverTitle'), style: TextStyle(fontSize: 29, height: 1.2, fontWeight: FontWeight.w900, letterSpacing: isArabic ? 0 : -.6)),
                const SizedBox(height: 8),
                Text(s.t('discoverBody'), style: const TextStyle(color: mindMuted, fontSize: 13, height: 1.55)),
                const SizedBox(height: 18),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 11,
                  mainAxisSpacing: 11,
                  childAspectRatio: 1.48,
                  children: [
                    _discoverImageTile(context,
                      image: 'assets/images/home/discover/mind_mystery.webp',
                      title: isArabic ? 'لغز العقل' : s.languageCode == 'fr' ? 'Mind Mystery' : 'Mind Mystery',
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MindMysteryScreen()))),
                    _discoverImageTile(context,
                      image: 'assets/images/home/discover/daily_challenge.webp',
                      title: isArabic ? 'تحدي اليوم' : s.languageCode == 'fr' ? 'Défi du jour' : 'Daily Challenge',
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QuickChoiceModesScreen()))),
                    _discoverImageTile(context,
                      image: 'assets/images/home/discover/story_paths.webp',
                      title: isArabic ? 'مسارات القصص' : s.languageCode == 'fr' ? 'Parcours narratifs' : 'Story Paths',
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const StoryPathsScreen()))),
                    _discoverImageTile(context,
                      image: 'assets/images/home/discover/personality_lab.webp',
                      title: isArabic ? 'مختبر الشخصية' : s.languageCode == 'fr' ? 'Laboratoire de personnalité' : 'Personality Lab',
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => QuizScreen(questions: quizPacks.firstWhere((pack) => pack.id == 'personality').questions, assessmentId: 'personality')))),
                    _discoverImageTile(context,
                      image: 'assets/images/home/daily_discovery.webp',
                      title: isArabic ? 'لحظة اليوم' : s.languageCode == 'fr' ? 'Moment du jour' : 'Daily Mind Moment',
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DailyMindMomentScreen()))),
                  ],
                ),
                const SizedBox(height: 20),
                if (LiveRoomClient.isConfigured) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: mindSurface,
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(color: const Color(0xFF725A9B)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.wifi_tethering_rounded, color: mindGold, size: 27),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.t('liveRoomTitle'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 3),
                        Text(s.t('liveRoomIntro'), style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45)),
                      ])),
                      IconButton(
                        tooltip: s.t('liveRoomJoin'),
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LiveRoomScreen())),
                        icon: Icon(isArabic ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded, color: mindGold),
                      ),
                    ]),
                  ),
                ],
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: mindSurface,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: const Color(0xFF493B60)),
                  ),
                  child: Row(children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: mindGold.withOpacity(.12),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(Icons.bolt_rounded, color: mindGold),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.t('quickMixTitle'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 3),
                      Text(s.t('quickMixBody'), style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45)),
                    ])),
                    IconButton(
                      tooltip: s.t('quickMixStart'),
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => QuizScreen(questions: quickMixQuestions()),
                      )),
                      icon: const Icon(Icons.arrow_forward_rounded, color: mindGold),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                _featureCard(
                  context,
                  icon: Icons.card_giftcard_rounded,
                  color: mindGold,
                  title: isArabic ? 'مفاجأة اليوم' : s.languageCode == 'fr' ? 'Surprise du jour' : 'Daily Surprise',
                  description: isArabic ? 'تجربة مختارة تتغير كل يوم، دون تكرار مفاجئ داخل اليوم.' : s.languageCode == 'fr' ? 'Une expérience choisie pour aujourd’hui.' : 'A curated experience selected for today.',
                  action: isArabic ? 'اكتشف' : s.languageCode == 'fr' ? 'Découvrir' : 'Discover',
                  onTap: () {
                    final day = DateTime.now().toLocal().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
                    switch (day % 4) {
                      case 0: Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MindMysteryScreen()));
                      case 1: Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QuickChoiceModesScreen()));
                      case 2: Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const StoryPathsScreen()));
                      default: Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => QuizScreen(questions: quickMixQuestions())));
                    }
                  },
                ),
                const SizedBox(height: 12),
                _featureCard(
                  context,
                  icon: Icons.extension_rounded,
                  color: mindLilac,
                  title: isArabic ? 'لغز العقل' : s.languageCode == 'fr' ? 'Mind Mystery' : 'Mind Mystery',
                  description: isArabic ? 'ألغاز منطق وملاحظة؛ لكل لغز حل واضح وتفسير بعد الإجابة.' : s.languageCode == 'fr' ? 'Des énigmes de logique avec une explication après chaque réponse.' : 'Logic and observation puzzles with a clear explanation after each answer.',
                  action: isArabic ? 'حل الألغاز' : s.languageCode == 'fr' ? 'Jouer' : 'Solve',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MindMysteryScreen())),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: mindSurface,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: const Color(0xFF725A9B)),
                  ),
                  child: Row(children: [
                    Container(width: 42, height: 42, alignment: Alignment.center,
                      decoration: BoxDecoration(color: mindPurple.withOpacity(.14), borderRadius: BorderRadius.circular(13)),
                      child: const Icon(Icons.bolt_rounded, color: mindLilac)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(isArabic ? 'ماذا تفضل؟ / تحدي 10 ثوانٍ' : s.languageCode == 'fr' ? 'Tu préfères ? / Sprint 10 s' : 'Would You Rather / 10-Second Sprint',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 3),
                      Text(isArabic ? 'خمسة اختيارات ممتعة، مع مؤقت اختياري.' : s.languageCode == 'fr' ? 'Cinq dilemmes, avec chronomètre facultatif.' : 'Five playful dilemmas, with an optional timer.',
                        style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45)),
                    ])),
                    IconButton(
                      tooltip: isArabic ? 'ابدأ' : s.languageCode == 'fr' ? 'Jouer' : 'Play',
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => const QuickChoiceModesScreen(),
                      )),
                      icon: const Icon(Icons.arrow_forward_rounded, color: mindLilac),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: mindSurface,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: const Color(0xFF725A9B)),
                  ),
                  child: Row(children: [
                    Container(width: 42, height: 42, alignment: Alignment.center,
                      decoration: BoxDecoration(color: mindMagenta.withOpacity(.14), borderRadius: BorderRadius.circular(13)),
                      child: const Icon(Icons.auto_stories_rounded, color: mindMagenta)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(isArabic ? 'مسارات القصص' : s.languageCode == 'fr' ? 'Parcours narratifs' : 'Story Paths',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 3),
                      Text(isArabic ? 'اختر طريقك واكتشف نهايات مختلفة.' : s.languageCode == 'fr' ? 'Fais tes choix et découvre plusieurs fins.' : 'Make choices that lead to different endings.',
                        style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45)),
                    ])),
                    IconButton(
                      tooltip: isArabic ? 'ابدأ القصة' : s.languageCode == 'fr' ? 'Jouer' : 'Play story',
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => const StoryPathsScreen(),
                      )),
                      icon: const Icon(Icons.arrow_forward_rounded, color: mindMagenta),
                    ),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: mindSurface,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: const Color(0xFF493B60)),
                  ),
                  child: Row(children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: mindLilac.withOpacity(.12),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(Icons.all_inclusive_rounded, color: mindLilac),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.t('marathonTitle'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 3),
                      Text(s.t('marathonBody'), style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45)),
                    ])),
                    IconButton(
                      tooltip: s.t('marathonStart'),
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => QuizScreen(questions: marathonQuestions()),
                      )),
                      icon: const Icon(Icons.arrow_forward_rounded, color: mindLilac),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const CustomChallengeScreen()),
                    ),
                    icon: const Icon(Icons.tune_rounded, size: 17),
                    label: Text(s.t('customChallengeCreate'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .4)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: mindLilac,
                      side: const BorderSide(color: Color(0xFF66518D)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF302448), Color(0xFF191525)]),
                    border: Border.all(color: const Color(0xFF725A9B).withOpacity(.75)),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.psychology_alt_rounded, color: mindLilac, size: 22),
                    const SizedBox(width: 11),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.t('personalityLabTitle'), style: TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: isArabic ? 0 : .8)),
                      const SizedBox(height: 5),
                      Text(s.t('personalityLabNote'), style: const TextStyle(color: mindMuted, fontSize: 9, height: 1.45)),
                    ])),
                  ]),
                ),
                const SizedBox(height: 18),
                Text(s.t('discoverPacks'), style: TextStyle(color: mindLilac, fontSize: 12, letterSpacing: isArabic ? 0 : 1, fontWeight: FontWeight.w900)),
              ])),
            ),
            ..._catalogGroups.map((group) => SliverPadding(
              padding: EdgeInsets.fromLTRB(screenWidth < 360 ? 16 : 22, 0, screenWidth < 360 ? 16 : 22, 14),
              sliver: SliverMainAxisGroup(slivers: [
                SliverToBoxAdapter(child: Padding(
                  padding: const EdgeInsets.only(bottom: 12, top: 4),
                  child: Text(isArabic ? group.$1 : s.languageCode == 'fr' ? group.$2 : group.$3,
                    style: const TextStyle(color: mindLilac, fontSize: 12, fontWeight: FontWeight.w900)),
                )),
                SliverGrid(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final pack = group.$4[index];
                  final color = _colors[index % _colors.length];
                  final imagePath = switch (pack.id) {
                    'personality' => 'assets/images/tests/personality_test.webp',
                    'emotional' || 'emotional_intelligence' => 'assets/images/tests/emotional_intelligence.webp',
                    'professional_interests' => 'assets/images/tests/career_inclinations.webp',
                    'philosophy' => 'assets/images/tests/philosophy.webp',
                    _ => null,
                  };
                  return Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                    child: Ink(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF211A35), Color(0xFF151120)]),
                        border: Border.all(color: color.withOpacity(.24)),
                        boxShadow: [BoxShadow(color: color.withOpacity(.055), blurRadius: 20, offset: const Offset(0, 8))],
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => QuizScreen(questions: pack.questions, assessmentId: const {'personality','thinking','emotional','friendship','hobbies','reading'}.contains(pack.id) ? pack.id : null))),
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            if (imagePath != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(13),
                                child: MindMatchAssetImage(
                                  assetPath: imagePath,
                                  height: 66,
                                  width: double.infinity,
                                  fallbackIcon: Icons.psychology_alt_rounded,
                                ),
                              )
                            else
                              Row(children: [
                              Container(width: 44, height: 44, alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [color.withOpacity(.24), color.withOpacity(.07)]),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(color: color.withOpacity(.25)),
                                ),
                                child: Icon(_packIcon(pack.id), color: color, size: 23)),
                              const Spacer(),
                              Icon(Icons.north_east_rounded, color: color.withOpacity(.72), size: 16),
                            ]),
                            const Spacer(),
                            Text(s.t(pack.titleKey), maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                            const SizedBox(height: 5),
                            Text(s.t(pack.descriptionKey), maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: mindMuted, fontSize: 9, height: 1.35)),
                            const SizedBox(height: 9),
                            Text('${pack.questions.length} ${s.t('questionsShort')}', style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900)),
                          ]),
                        ),
                      ),
                    ),
                  );
                }, childCount: group.$4.length),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: gridColumns, crossAxisSpacing: 12, mainAxisSpacing: 12, mainAxisExtent: screenWidth < 360 ? 180 : 196,
                ),
                ),
              ]),
            )),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 112),
                child: const MindMatchNativeAd(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}