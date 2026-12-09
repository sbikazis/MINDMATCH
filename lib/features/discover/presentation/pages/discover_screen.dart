import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_catalog.dart';
import 'package:mindmatch/features/discover/presentation/pages/custom_challenge_screen.dart';
import 'package:mindmatch/features/quiz/presentation/pages/quiz_screen.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';
import 'package:mindmatch/features/realtime/data/live_room_client.dart';
import 'package:mindmatch/features/realtime/presentation/pages/live_room_screen.dart';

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
    _ => Icons.category_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final gridColumns = screenWidth >= 720 ? 3 : screenWidth < 360 ? 1 : 2;
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(screenWidth < 360 ? 16 : 22, 22, screenWidth < 360 ? 16 : 22, 12),
              sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.t('discoverEyebrow'), style: const TextStyle(color: mindLilac, fontSize: 9, letterSpacing: 2, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Text(s.t('discoverTitle'), style: const TextStyle(fontSize: 31, height: 1.1, fontWeight: FontWeight.w900, letterSpacing: -.8)),
                const SizedBox(height: 8),
                Text(s.t('discoverBody'), style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.5)),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF3C2B60), Color(0xFF1B1729)]),
                    border: Border.all(color: const Color(0xFF725A9B)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.auto_awesome_rounded, color: mindGold, size: 29),
                    const SizedBox(width: 13),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.t('discoverMixTitle'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(s.t('discoverMixBody'), style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.4)),
                    ])),
                    IconButton(
                      tooltip: s.t('discoverMixTitle'),
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => QuizScreen(questions: marathonQuestions()),
                      )),
                      icon: const Icon(Icons.arrow_forward_rounded, color: mindLilac),
                    ),
                  ]),
                ),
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
                        Text(s.t('liveRoomTitle'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 3),
                        Text(s.t('liveRoomIntro'), style: const TextStyle(color: mindMuted, fontSize: 9, height: 1.35)),
                      ])),
                      IconButton(
                        tooltip: s.t('liveRoomJoin'),
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LiveRoomScreen())),
                        icon: const Icon(Icons.arrow_forward_rounded, color: mindGold),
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
                      Text(s.t('quickMixBody'), style: const TextStyle(color: mindMuted, fontSize: 9, height: 1.35)),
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
                      Text(s.t('marathonBody'), style: const TextStyle(color: mindMuted, fontSize: 9, height: 1.35)),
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
                      Text(s.t('personalityLabTitle'), style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                      const SizedBox(height: 5),
                      Text(s.t('personalityLabNote'), style: const TextStyle(color: mindMuted, fontSize: 9, height: 1.45)),
                    ])),
                  ]),
                ),
                const SizedBox(height: 18),
                Text(s.t('discoverPacks'), style: const TextStyle(color: mindLilac, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w900)),
              ])),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(screenWidth < 360 ? 16 : 22, 0, screenWidth < 360 ? 16 : 22, 110),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final pack = quizPacks[index];
                  final color = _colors[index % _colors.length];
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
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => QuizScreen(questions: pack.questions, assessmentId: const {'personality','thinking','emotional'}.contains(pack.id) ? pack.id : null))),
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                            Text('${pack.questions.length} ${s.t('questionsShort')}', style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w900)),
                          ]),
                        ),
                      ),
                    ),
                  );
                }, childCount: quizPacks.length),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: gridColumns, crossAxisSpacing: 12, mainAxisSpacing: 12, mainAxisExtent: screenWidth < 360 ? 164 : 178,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
