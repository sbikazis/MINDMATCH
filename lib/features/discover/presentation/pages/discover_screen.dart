import 'package:flutter/material.dart';

import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/ads/data/mindmatch_ads.dart';
import 'package:mindmatch/features/discover/presentation/pages/custom_challenge_screen.dart';
import 'package:mindmatch/features/quick_play/presentation/quick_choice_modes_screen.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_catalog.dart';
import 'package:mindmatch/features/quiz/presentation/pages/quiz_screen.dart';
import 'package:mindmatch/features/realtime/data/live_room_client.dart';
import 'package:mindmatch/features/realtime/presentation/pages/live_room_screen.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  static const _colors = [
    Color(0xFFB99AFF),
    Color(0xFFFFC58A),
    Color(0xFF85D8CE),
    Color(0xFFFF91B5),
    Color(0xFF9BB8FF),
    Color(0xFFFFD58A),
    Color(0xFFB4A0F2),
    Color(0xFF82C6A9),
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

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final language = strings.languageCode;
    final isArabic = language == 'ar';
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width < 360 ? 16.0 : 22.0;
    final columns = width >= 720 ? 3 : width < 360 ? 1 : 2;
    final packs = quizPacks
        .where((pack) => !const {
              'personality',
              'emotional',
              'ambition',
              'deep',
              'friendship',
            }.contains(pack.id))
        .toList(growable: false);

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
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
                      Text(
                        strings.t('discoverEyebrow'),
                        style: const TextStyle(
                          color: mindLilac,
                          fontSize: 10,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        strings.t('discoverTitle'),
                        style: const TextStyle(
                          fontSize: 29,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        strings.t('discoverBody'),
                        style: const TextStyle(
                          color: mindMuted,
                          fontSize: 13,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 22),
                      if (LiveRoomClient.isConfigured) ...[
                        _ActivityCard(
                          icon: Icons.wifi_tethering_rounded,
                          color: mindGold,
                          title: strings.t('liveRoomTitle'),
                          description: strings.t('liveRoomIntro'),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const LiveRoomScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      _ActivityCard(
                        icon: Icons.bolt_rounded,
                        color: mindGold,
                        title: strings.t('quickMixTitle'),
                        description: strings.t('quickMixBody'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => QuizScreen(
                              questions: quickMixQuestions(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ActivityCard(
                        icon: Icons.bolt_rounded,
                        color: mindLilac,
                        title: isArabic
                            ? 'ماذا تفضل؟ / تحدي 10 ثوانٍ'
                            : language == 'fr'
                                ? 'Tu préfères ? / Sprint 10 s'
                                : 'Would You Rather / 10-Second Sprint',
                        description: isArabic
                            ? 'خمسة اختيارات ممتعة، مع مؤقت اختياري.'
                            : language == 'fr'
                                ? 'Cinq dilemmes, avec chronomètre facultatif.'
                                : 'Five playful dilemmas, with an optional timer.',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const QuickChoiceModesScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ActivityCard(
                        icon: Icons.all_inclusive_rounded,
                        color: mindLilac,
                        title: strings.t('marathonTitle'),
                        description: strings.t('marathonBody'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => QuizScreen(
                              questions: marathonQuestions(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CustomChallengeScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.tune_rounded, size: 17),
                          label: Text(
                            strings.t('customChallengeCreate'),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: .4,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        strings.t('discoverPacks'),
                        style: const TextStyle(
                          color: mindLilac,
                          fontSize: 12,
                          letterSpacing: .8,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 110),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final pack = packs[index];
                      final color = _colors[index % _colors.length];
                      return Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                        child: Ink(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF211A35),
                                Color(0xFF151120),
                              ],
                            ),
                            border: Border.all(color: color.withOpacity(.24)),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(.055),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => QuizScreen(
                                  questions: pack.questions,
                                  assessmentId: const {
                                    'thinking',
                                    'hobbies',
                                    'reading',
                                  }.contains(pack.id)
                                      ? pack.id
                                      : null,
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              color.withOpacity(.24),
                                              color.withOpacity(.07),
                                            ],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(15),
                                          border: Border.all(
                                            color: color.withOpacity(.25),
                                          ),
                                        ),
                                        child: Icon(
                                          _packIcon(pack.id),
                                          color: color,
                                          size: 23,
                                        ),
                                      ),
                                      const Spacer(),
                                      Icon(
                                        isArabic
                                            ? Icons.north_west_rounded
                                            : Icons.north_east_rounded,
                                        color: color.withOpacity(.72),
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Text(
                                    strings.t(pack.titleKey),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    strings.t(pack.descriptionKey),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: mindMuted,
                                      fontSize: 9,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  Text(
                                    '${pack.questions.length} ${strings.t('questionsShort')}',
                                    style: TextStyle(
                                      color: color,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: packs.length,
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
                  color: color.withOpacity(.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: const TextStyle(
                        color: mindMuted,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.arrow_back_rounded
                    : Icons.arrow_forward_rounded,
                color: color,
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
