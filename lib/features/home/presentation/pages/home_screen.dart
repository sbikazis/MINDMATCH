import 'package:flutter/material.dart';

import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/app/app_locale.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_catalog.dart';
import 'package:mindmatch/features/quiz/presentation/pages/quiz_screen.dart';
import 'package:mindmatch/features/quiz/presentation/pages/personality_lab_80_screen.dart';
import 'package:mindmatch/features/quiz/presentation/pages/emotional_intelligence_30_screen.dart';
import 'package:mindmatch/features/quiz/presentation/pages/career_interest_30_screen.dart';
import 'package:mindmatch/features/quiz/presentation/pages/philosophy_30_screen.dart';
import 'package:mindmatch/features/quiz/presentation/pages/mind_match_50_screen.dart';
import 'package:mindmatch/features/stories/presentation/story_paths_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _copy(String language, String en, String ar, String fr) =>
      language == 'ar' ? ar : language == 'fr' ? fr : en;

  void _openQuiz(BuildContext context, String packId, {String? assessmentId}) {
    final pack = quizPacks.firstWhere((item) => item.id == packId);
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => QuizScreen(
        questions: pack.questions,
        assessmentId: assessmentId,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final rtl = language == 'ar';
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 760 ? 3 : 2;
    final horizontal = width < 360 ? 16.0 : 22.0;

    final systems = <_MajorSystem>[
      _MajorSystem(
        title: _copy(language, 'Mind Compatibility', 'توافق العقول', 'Compatibilité mentale'),
        subtitle: _copy(language, 'Discover how you and a friend think together.', 'اكتشف كيف تفكر أنت وصديقك معاً.', 'Découvrez comment vous pensez ensemble.'),
        icon: Icons.psychology_alt_rounded,
        color: const Color(0xFFB99AFF),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const MindMatch50Screen(),
        )),
      ),
      _MajorSystem(
        title: _copy(language, 'Mind Paths', 'مسارات العقول', 'Parcours mentaux'),
        subtitle: _copy(language, 'Stories shaped by your choices and consequences.', 'قصص تتغير حسب اختياراتك ونتائجها.', 'Des histoires façonnées par tes choix.'),
        icon: Icons.auto_stories_rounded,
        color: const Color(0xFFFF91B5),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const StoryPathsScreen(),
        )),
      ),
      _MajorSystem(
        title: _copy(language, 'Personality Lab', 'مختبر الشخصية', 'Laboratoire de personnalité'),
        subtitle: _copy(language, 'Explore your patterns, preferences and strengths.', 'اكتشف أنماطك وتفضيلاتك ونقاط قوتك.', 'Explore tes tendances et préférences.'),
        icon: Icons.fingerprint_rounded,
        color: const Color(0xFF85D8CE),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const PersonalityLab80Screen(),
        )),
      ),
      _MajorSystem(
        title: _copy(language, 'Emotional Intelligence', 'الذكاء العاطفي', 'Intelligence émotionnelle'),
        subtitle: _copy(language, 'Reflect on emotions, empathy and communication.', 'تأمل في المشاعر والتعاطف والتواصل.', 'Réfléchis aux émotions et à l’empathie.'),
        icon: Icons.favorite_rounded,
        color: const Color(0xFFFF91B5),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const EmotionalIntelligence30Screen(),
        )),
      ),
      _MajorSystem(
        title: _copy(language, 'Career Inclinations', 'الميول المهنية', 'Affinités professionnelles'),
        subtitle: _copy(language, 'Start exploring interests and personal ambitions.', 'ابدأ استكشاف اهتماماتك وطموحاتك.', 'Explore tes intérêts et ambitions.'),
        icon: Icons.explore_rounded,
        color: const Color(0xFFFFC58A),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const CareerInterest30Screen(),
        )),
      ),
      _MajorSystem(
        title: _copy(language, 'Philosophical Type', 'النمط الفلسفي', 'Profil philosophique'),
        subtitle: _copy(language, 'Begin with reflective questions about ideas and meaning.', 'ابدأ بأسئلة تأملية حول الأفكار والمعنى.', 'Commence par des questions sur les idées et le sens.'),
        icon: Icons.auto_awesome_rounded,
        color: const Color(0xFF9BB8FF),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const Philosophy30Screen(),
        )),
      ),
    ];

    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned(
              top: -150,
              right: rtl ? null : -120,
              left: rtl ? -120 : null,
              child: IgnorePointer(
                child: Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [mindPurple.withOpacity(.22), Colors.transparent],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(horizontal, 22, horizontal, 30),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [Color(0xFFE0D4FF), Color(0xFF7654D2)],
                                ),
                              ),
                              child: const Icon(Icons.bubble_chart_rounded, color: Color(0xFF130D22), size: 27),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('MINDMATCH', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 1.8)),
                                  const SizedBox(height: 3),
                                  Text(
                                    _copy(language, 'Understand the way you think', 'اكتشف طريقة تفكيرك', 'Comprends ta façon de penser'),
                                    style: const TextStyle(color: mindMuted, fontSize: 10, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: _copy(language, 'Language', 'اللغة', 'Langue'),
                              initialValue: language,
                              onSelected: (value) => setMindLocale(Locale(value)),
                              color: mindSurfaceRaised,
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'en', child: Text('English')),
                                PopupMenuItem(value: 'ar', child: Text('العربية')),
                                PopupMenuItem(value: 'fr', child: Text('Français')),
                              ],
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(13), border: Border.all(color: mindBorder)),
                                child: Row(children: [
                                  const Icon(Icons.language_rounded, size: 16, color: mindLilac),
                                  const SizedBox(width: 6),
                                  Text(language.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
                                ]),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                        Text(
                          _copy(language, 'Explore your mind.', 'اكتشف عقلك.', 'Explore ton esprit.'),
                          style: const TextStyle(fontSize: 30, height: 1.1, fontWeight: FontWeight.w900, letterSpacing: -.6),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          _copy(language, 'Six experiences. Different ways to understand yourself.', 'ست تجارب، وطرق مختلفة لفهم نفسك.', 'Six expériences pour mieux te comprendre.'),
                          style: const TextStyle(color: mindMuted, fontSize: 13, height: 1.5),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(child: Text(
                              _copy(language, 'MAIN EXPERIENCES', 'الأنظمة الرئيسية', 'EXPÉRIENCES PRINCIPALES'),
                              style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .9),
                            )),
                            Text('06', style: const TextStyle(color: mindGold, fontSize: 11, fontWeight: FontWeight.w900)),
                          ],
                        ),
                        const SizedBox(height: 13),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final gap = 12.0;
                            final cardWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;
                            return Wrap(
                              spacing: gap,
                              runSpacing: gap,
                              children: systems.map((system) => SizedBox(
                                width: cardWidth,
                                height: 190,
                                child: _SystemCard(
                                  system: system,
                                  rtl: rtl,
                                  openLabel: _copy(language, 'EXPLORE', 'استكشف', 'DÉCOUVRIR'),
                                ),
                              )).toList(growable: false),
                            );
                          },
                        ),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MajorSystem {
  const _MajorSystem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

class _SystemCard extends StatelessWidget {
  const _SystemCard({required this.system, required this.rtl, required this.openLabel});

  final _MajorSystem system;
  final bool rtl;
  final String openLabel;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: mindSurface,
      borderRadius: BorderRadius.circular(23),
      child: InkWell(
        borderRadius: BorderRadius.circular(23),
        onTap: system.onTap,
        child: Ink(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [system.color.withOpacity(.16), mindSurface, const Color(0xFF15121F)],
            ),
            border: Border.all(color: system.color.withOpacity(.34)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: system.color.withOpacity(.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: system.color.withOpacity(.3)),
                  ),
                  child: Icon(system.icon, color: system.color, size: 23),
                ),
                const Spacer(),
                Icon(rtl ? Icons.north_west_rounded : Icons.north_east_rounded, color: system.color.withOpacity(.8), size: 17),
              ]),
              const Spacer(),
              Text(system.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, height: 1.2, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(system.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.35)),
              const SizedBox(height: 10),
              Row(children: [
                Text(openLabel, style: TextStyle(color: system.color, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .5)),
                const SizedBox(width: 5),
                Icon(rtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded, color: system.color, size: 13),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
