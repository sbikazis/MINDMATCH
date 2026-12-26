import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:mindmatch/app/app_locale.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/challenges/data/challenge_codec.dart';
import 'package:mindmatch/features/daily/data/mindmatch_retention.dart';
import 'package:mindmatch/features/daily/presentation/daily_mind_moment_screen.dart';
import 'package:mindmatch/features/challenges/presentation/mind_duel_screen.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/history/presentation/pages/history_screen.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/journey/presentation/mind_journey_screen.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/features/quiz/presentation/pages/quiz_screen.dart';
import 'package:mindmatch/features/quick_play/presentation/quick_choice_modes_screen.dart';
import 'package:mindmatch/features/ads/data/mindmatch_ads.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _codeController = TextEditingController();
  String? _codeError;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _startQuiz({ChallengeData? challenge}) {
    // The main hero is the full friend-compatibility experience. Keep the
    // seven-question Quick Mix available separately in Discover.
    final questions = challenge == null
        ? quizPacks.firstWhere((pack) => pack.id == 'friendship').questions
        : null;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          incomingChallenge: challenge,
          questions: questions,
        ),
      ),
    );
  }

  Future<void> _pasteChallenge() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final pasted = data?.text?.trim();
    if (!mounted || pasted == null || pasted.isEmpty) return;
    _codeController.text = pasted;
    if (mounted) _joinChallenge();
  }

  void _joinChallenge() {
    try {
      final challenge = ChallengeCodec.decode(_codeController.text);
      if (challenge.questionIds.isNotEmpty &&
          challenge.questionIds.any((id) => !mindMatchQuestions.any((question) => question.id == id))) {
        throw const FormatException('This challenge uses an unknown question set.');
      }
      setState(() => _codeError = null);
      _startQuiz(challenge: challenge);
    } on FormatException catch (error) {
      setState(() => _codeError = error.message);
    }
  }

  Widget _sectionHeading(String title, {String? action, VoidCallback? onAction}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: mindLilac,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: .8,
            ),
          ),
        ),
        if (action != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(action)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width < 360 ? 16.0 : 22.0;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -150,
            right: -130,
            child: IgnorePointer(
              child: Container(
                width: 330,
                height: 330,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [mindPurple.withOpacity(.20), Colors.transparent],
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
                  padding: EdgeInsets.fromLTRB(horizontal, 16, horizontal, 28),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFFE0D4FF), Color(0xFF7654D2)],
                              ),
                            ),
                            child: const Icon(
                              Icons.bubble_chart_rounded,
                              color: Color(0xFF130D22),
                              size: 25,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'MINDMATCH',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.8,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  strings.t('brandTag'),
                                  style: const TextStyle(
                                    color: mindMuted,
                                    fontSize: 9,
                                    letterSpacing: .8,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            tooltip: strings.t('languageSetting'),
                            initialValue: language,
                            onSelected: (value) => setMindLocale(Locale(value)),
                            color: mindSurfaceRaised,
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'en', child: Text('English')),
                              PopupMenuItem(value: 'ar', child: Text('العربية')),
                              PopupMenuItem(value: 'fr', child: Text('Français')),
                            ],
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                              decoration: BoxDecoration(
                                color: mindSurface,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(color: mindBorder),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.language_rounded, size: 16, color: mindLilac),
                                  const SizedBox(width: 6),
                                  Text(
                                    language.toUpperCase(),
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Image.asset(
                          'assets/images/home/mindmatch_hero.webp',
                          width: double.infinity,
                          height: 156,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(26),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF332650), Color(0xFF1B1729), Color(0xFF15121F)],
                          ),
                          border: Border.all(color: const Color(0xFF624D86)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                'assets/images/home/daily_discovery.webp',
                                width: double.infinity,
                                height: 118,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                              decoration: BoxDecoration(
                                color: mindPurple.withOpacity(.14),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Text(
                                language == 'ar' ? 'اكتشاف اليوم' : language == 'fr' ? 'DÉCOUVERTE DU JOUR' : "TODAY'S DISCOVERY",
                                style: const TextStyle(
                                  color: mindLilac,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: .7,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              language == 'ar'
                                  ? 'قصة تتغير باختياراتك'
                                  : language == 'fr'
                                      ? 'Une histoire façonnée par tes choix'
                                      : 'A story shaped by your choices',
                              style: const TextStyle(
                                fontSize: 29,
                                height: 1.12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -.5,
                              ),
                            ),
                            const SizedBox(height: 11),
                            Text(
                              language == 'ar'
                                  ? 'ثلاثة قرارات قصيرة، ومسار تكتشفه من خلال اختياراتك.'
                                  : language == 'fr'
                                      ? 'Trois décisions courtes et un parcours révélé par tes choix.'
                                      : 'Three short decisions. A new perspective revealed through your choices.',
                              style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.55),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: FilledButton.icon(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const DailyMindMomentScreen(),
                                  ),
                                ),
                                icon: const Icon(Icons.auto_awesome_rounded),
                                label: Text(language == 'ar' ? 'ادخل إلى اللحظة' : language == 'fr' ? 'ENTRER DANS LE MOMENT' : 'ENTER THE MOMENT'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Material(
                        color: mindSurface,
                        borderRadius: BorderRadius.circular(22),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                            builder: (_) => const MindDuelScreen(),
                          )),
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: const Color(0xFF7957FF).withOpacity(.55)),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft, end: Alignment.bottomRight,
                                colors: [Color(0xFF30204F), Color(0xFF171326), Color(0xFF14112A)],
                              ),
                              boxShadow: [BoxShadow(color: mindPurple.withOpacity(.12), blurRadius: 24, spreadRadius: 1)],
                            ),
                            child: Row(children: [
                              Container(width: 54, height: 54,
                                decoration: BoxDecoration(shape: BoxShape.circle,
                                  gradient: const LinearGradient(colors: [Color(0xFF7957FF), Color(0xFFF45BCB)]),
                                  boxShadow: [BoxShadow(color: mindPurple.withOpacity(.35), blurRadius: 20)]),
                                child: const Icon(Icons.psychology_alt_rounded, color: Colors.white, size: 29)),
                              const SizedBox(width: 15),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(language == 'ar' ? 'MIND DUEL · مواجهة العقول' : language == 'fr' ? 'MIND DUEL · Duel des esprits' : 'MIND DUEL',
                                  style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8)),
                                const SizedBox(height: 5),
                                Text(language == 'ar' ? 'هل تعرف صديقك حقاً؟' : language == 'fr' ? 'Connais-tu vraiment ton ami ?' : 'Can you read your friend’s mind?',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                                const SizedBox(height: 4),
                                Text(language == 'ar' ? '50 سؤالاً. توقعات متبادلة. ونتيجة تكشف مدى انسجامكما.' : language == 'fr' ? '50 questions. Des prédictions croisées et un rapport de compatibilité.' : '50 questions. Shared predictions. One revealing compatibility report.',
                                  style: const TextStyle(color: mindMuted, fontSize: 11)),
                              ])),
                              const Icon(Icons.arrow_forward_ios_rounded, color: mindLilac, size: 16),
                            ]),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Material(
                        color: mindSurface,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const QuickChoiceModesScreen(),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: mindCyan.withOpacity(.35)),
                            ),
                            child: Row(children: [
                              Container(
                                width: 42,
                                height: 42,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: mindCyan.withOpacity(.12),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: const Icon(Icons.bolt_rounded, color: mindCyan),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    language == 'ar' ? 'العب الآن' : language == 'fr' ? 'JOUER MAINTENANT' : 'PLAY NOW',
                                    style: const TextStyle(color: mindCyan, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .7),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    language == 'ar' ? 'ماذا تفضل؟ أو تحدي 10 ثوانٍ' : language == 'fr' ? 'Tu préfères ? ou Sprint 10 s' : 'Would You Rather or 10-Second Sprint',
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
                                  ),
                                ],
                              )),
                              const Icon(Icons.arrow_forward_ios_rounded, color: mindCyan, size: 14),
                            ]),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ValueListenableBuilder<MindJourneySnapshot>(
                        valueListenable: MindMatchJourney.instance.snapshot,
                        builder: (context, journey, _) {
                          final next = switch (journey.level) {
                            1 => 100, 2 => 300, 3 => 650, 4 => 1200, _ => 1200,
                          };
                          final previous = switch (journey.level) {
                            1 => 0, 2 => 100, 3 => 300, 4 => 650, _ => 1200,
                          };
                          final fraction = journey.level == 5 ? 1.0 :
                              ((journey.totalXp - previous) / (next - previous)).clamp(0.0, 1.0);
                          final levelName = switch (journey.level) {
                            1 => language == 'ar' ? 'العقل الفضولي' : language == 'fr' ? 'Esprit curieux' : 'Curious Mind',
                            2 => language == 'ar' ? 'مستكشف العقل' : language == 'fr' ? 'Explorateur mental' : 'Mind Explorer',
                            3 => language == 'ar' ? 'باحث المنظورات' : language == 'fr' ? 'Chercheur de perspectives' : 'Perspective Seeker',
                            4 => language == 'ar' ? 'المفكر العميق' : language == 'fr' ? 'Penseur profond' : 'Deep Thinker',
                            _ => language == 'ar' ? 'سيد العقل' : language == 'fr' ? 'Maître de l’esprit' : 'Mind Master',
                          };
                          return Material(
                            color: mindSurface,
                            borderRadius: BorderRadius.circular(18),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                                builder: (_) => const MindJourneyScreen(),
                              )),
                              child: Container(
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: mindBorder),
                                ),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Row(children: [
                                    const Icon(Icons.auto_awesome_rounded, color: mindLilac, size: 18),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(
                                      language == 'ar' ? 'رحلة العقل' : language == 'fr' ? 'PARCOURS MENTAL' : 'MIND JOURNEY',
                                      style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8),
                                    )),
                                    Text('${journey.discoveredThemes.length}/8',
                                      style: const TextStyle(color: mindGold, fontSize: 11, fontWeight: FontWeight.w900)),
                                    const SizedBox(width: 5),
                                    const Icon(Icons.arrow_forward_ios_rounded, color: mindMuted, size: 12),
                                  ]),
                                  const SizedBox(height: 8),
                                  Row(children: [
                                    Expanded(child: Text(levelName,
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900))),
                                    Text('${journey.totalXp} XP',
                                      style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900)),
                                  ]),
                                  const SizedBox(height: 9),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                      value: fraction,
                                      minHeight: 5,
                                      backgroundColor: mindBorder,
                                      valueColor: const AlwaysStoppedAnimation<Color>(mindPurple),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(language == 'ar'
                                      ? 'اكتشف موضوعات جديدة مع كل تجربة'
                                      : language == 'fr'
                                          ? 'Découvre de nouveaux thèmes à chaque expérience'
                                          : 'Discover new themes as you play',
                                    style: const TextStyle(color: mindMuted, fontSize: 10)),
                                ]),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      ValueListenableBuilder<RetentionSnapshot>(
                        valueListenable: MindMatchRetention.instance.snapshot,
                        builder: (context, retention, _) => Container(
                          padding: const EdgeInsets.all(17),
                          decoration: BoxDecoration(
                            color: mindSurface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: mindBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.today_rounded, color: mindGold, size: 19),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      strings.t('dailyLabel'),
                                      style: const TextStyle(
                                        color: mindGold,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                  if (retention.completedToday)
                                    const Icon(Icons.check_circle_rounded, color: mindSuccess, size: 19),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                strings.t('dailyTitle'),
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                strings.t('dailyDesc'),
                                style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45),
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: FilledButton.icon(
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const MindJourneyScreen(),
                                    ),
                                  ),
                                  icon: const Icon(Icons.insights_rounded),
                                  label: Text(language == 'ar' ? 'عرض تقدمي اليومي' : language == 'fr' ? 'VOIR MA PROGRESSION' : 'VIEW DAILY PROGRESS'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: mindGold,
                                    foregroundColor: const Color(0xFF211832),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(Icons.local_fire_department_rounded, color: mindGold, size: 19),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      retention.currentStreak > 0
                                          ? '${retention.currentStreak} ${strings.t('streakDays')}'
                                          : strings.t('streakStart'),
                                      style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.4),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(17),
                        decoration: BoxDecoration(
                          color: mindSurface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: mindBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionHeading(strings.t('join')),
                            const SizedBox(height: 5),
                            Text(
                              strings.t('paste'),
                              style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _codeController,
                              textCapitalization: TextCapitalization.characters,
                              autocorrect: false,
                              decoration: InputDecoration(
                                hintText: strings.t('codeHint'),
                                prefixIcon: const Icon(Icons.qr_code_2_rounded),
                                suffixIcon: IconButton(
                                  tooltip: 'Paste challenge code',
                                  onPressed: _pasteChallenge,
                                  icon: const Icon(Icons.content_paste_rounded),
                                ),
                                errorText: _codeError,
                              ),
                              onChanged: (_) {
                                if (_codeError != null) setState(() => _codeError = null);
                              },
                            ),
                            const SizedBox(height: 11),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: OutlinedButton.icon(
                                onPressed: _joinChallenge,
                                icon: const Icon(Icons.group_add_rounded),
                                label: Text(strings.t('enter')),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      ValueListenableBuilder<List<QuizHistoryEntry>>(
                        valueListenable: MindMatchHistory.instance.entries,
                        builder: (context, entries, _) => Material(
                          color: mindSurface,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => const HistoryScreen()),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(17),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: mindPurple.withOpacity(.14),
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: const Icon(Icons.history_rounded, color: mindLilac),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          strings.t('historyTitle'),
                                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          entries.isEmpty ? strings.t('historyEmpty') : strings.t('historySubtitle'),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.35),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (entries.isNotEmpty)
                                    Text(
                                      '${entries.length}',
                                      style: const TextStyle(color: mindGold, fontWeight: FontWeight.w900),
                                    ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.chevron_right_rounded, color: mindMuted),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: Text(
                          strings.t('privacy'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: mindMuted, fontSize: 9, letterSpacing: .3),
                        ),
                      ),
                      ValueListenableBuilder<bool>(
                        valueListenable: MindMatchAds.instance.privacyOptionsVisible,
                        builder: (context, visible, _) => visible
                            ? Center(
                                child: TextButton(
                                  onPressed: MindMatchAds.instance.showPrivacyOptions,
                                  child: Text(strings.t('privacyChoices')),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
