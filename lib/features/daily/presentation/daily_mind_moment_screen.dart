import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/daily/data/mindmatch_retention.dart';
import 'package:mindmatch/features/daily/domain/daily_mind_moment.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

class DailyMindMomentScreen extends StatefulWidget {
  const DailyMindMomentScreen({super.key});

  @override
  State<DailyMindMomentScreen> createState() => _DailyMindMomentScreenState();
}

class _DailyMindMomentScreenState extends State<DailyMindMomentScreen> {
  late final DateTime _date = DateTime.now();
  late final DailyMindMomentScenario _scenario = dailyMindMomentFor(_date);
  final List<int> _answers = <int>[];
  int _step = -1;
  DailyMindMomentOutcome? _outcome;

  String _copy(String en, String ar, String fr, String language) =>
      language == 'ar' ? ar : language == 'fr' ? fr : en;

  void _start() {
    HapticFeedback.lightImpact();
    setState(() => _step = 0);
  }

  void _select(int answer) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_answers.length > _step) {
        _answers[_step] = answer;
      } else {
        _answers.add(answer);
      }
    });
  }

  void _goBack() {
    if (_outcome != null || _step <= 0) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _step--);
  }

  Future<void> _continue() async {
    if (_step < 0 || _answers.length <= _step) return;
    HapticFeedback.lightImpact();
    if (_step < dailyMindMomentPrompts.length - 1) {
      setState(() => _step++);
      return;
    }

    final outcome = assessDailyMindMoment(_answers);
    setState(() => _outcome = outcome);
    // Showing the reveal must not wait on optional local storage I/O.
    unawaited(MindMatchRetention.instance.recordDailyCompletion(_date));
    final dayKey = '${_date.year.toString().padLeft(4, '0')}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';
    unawaited(MindMatchJourney.instance.complete(
      eventId: 'daily:${_scenario.id}:$dayKey',
      activity: MindJourneyActivity.dailyMoment,
    ));
  }

  String _shareText(String language) {
    final profile = dailyMindMomentProfile(_outcome!.style);
    final choices = List<String>.generate(
      _answers.length,
      (index) => dailyMindMomentPrompts[index]
          .options[_answers[index]]
          .forLanguage(language),
    );
    return [
      'MINDMATCH — ${_copy('Today’s Mind Reveal', 'اكتشاف اليوم في MINDMATCH', 'Ma révélation du jour', language)}',
      _scenario.title.forLanguage(language),
      profile.title.forLanguage(language),
      profile.description.forLanguage(language),
      ...choices.asMap().entries.map((entry) => '${entry.key + 1}. ${entry.value}'),
      _copy(
        'A reflection on one story, not a fixed personality label.',
        'انعكاس لاختياراتك في قصة واحدة، وليس تصنيفاً ثابتاً لشخصيتك.',
        'Une réflexion sur une seule histoire, pas une étiquette de personnalité.',
        language,
      ),
    ].join('\n\n');
  }

  Future<void> _share() async {
    final language = AppStrings.of(context).languageCode;
    await Share.share(
      _shareText(language),
      subject: _copy(
        'My MINDMATCH Mind Reveal',
        'اكتشافي في MINDMATCH',
        'Ma révélation MINDMATCH',
        language,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = AppStrings.of(context).languageCode;
    final isArabic = language == 'ar';
    final completed = _outcome != null;
    final title = completed
        ? _copy('MIND REVEAL', 'اكتشاف العقول', 'RÉVÉLATION', language)
        : _copy('DAILY MIND MOMENT', 'لحظة العقول اليومية', 'MOMENT DU JOUR', language);

    return Scaffold(
      backgroundColor: mindBackground,
      appBar: AppBar(
        backgroundColor: mindBackground,
        leading: IconButton(
          tooltip: _copy('Back', 'رجوع', 'Retour', language),
          onPressed: _goBack,
          icon: Icon(isArabic ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 11,
            letterSpacing: isArabic ? 0 : 1.5,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOutCubic,
          child: completed
              ? _buildReveal(language)
              : _step < 0
                  ? _buildIntro(language)
                  : _buildDecision(language),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
          child: completed
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: _share,
                        icon: const Icon(Icons.ios_share_rounded, size: 18),
                        label: Text(_copy('SHARE MY REVEAL', 'شارك اكتشافي', 'PARTAGER MA RÉVÉLATION', language)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: mindLilac,
                          side: const BorderSide(color: mindBorder),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: FilledButton.styleFrom(
                          backgroundColor: mindPurple,
                          foregroundColor: const Color(0xFF160F25),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text(_copy('BACK TO HOME', 'العودة إلى الرئيسية', 'RETOUR À L’ACCUEIL', language)),
                      ),
                    ),
                  ],
                )
              : _step < 0
                  ? SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton.icon(
                        onPressed: _start,
                        icon: const Icon(Icons.auto_awesome_rounded),
                        label: Text(_copy('ENTER THE MOMENT', 'ادخل إلى اللحظة', 'ENTRER DANS LE MOMENT', language)),
                        style: FilledButton.styleFrom(
                          backgroundColor: mindPurple,
                          foregroundColor: const Color(0xFF160F25),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                        ),
                      ),
                    )
                  : SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: _answers.length > _step ? _continue : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: mindPurple,
                          disabledBackgroundColor: mindSurfaceRaised,
                          foregroundColor: const Color(0xFF160F25),
                          disabledForegroundColor: mindMuted,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                        ),
                        child: Text(
                          _step == dailyMindMomentPrompts.length - 1
                              ? _copy('REVEAL MY MOMENT', 'اكشف معنى اختياراتي', 'RÉVÉLER MON MOMENT', language)
                              : _copy('CONTINUE', 'متابعة', 'CONTINUER', language),
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildIntro(String language) {
    return SingleChildScrollView(
      key: const ValueKey('daily-moment-intro'),
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(23),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(27),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF49336C), Color(0xFF211A35), Color(0xFF15121F)],
              ),
              border: Border.all(color: const Color(0xFF725B9B)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: mindGold.withOpacity(.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: mindGold, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _copy('TODAY’S STORY', 'قصة اليوم', 'L’HISTOIRE DU JOUR', language),
                      style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Center(
                  child: Text(
                    _scenario.symbol,
                    style: const TextStyle(color: mindLilac, fontSize: 62, height: 1),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _scenario.title.forLanguage(language),
                  style: const TextStyle(fontSize: 27, height: 1.12, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                Text(
                  _scenario.setup.forLanguage(language),
                  style: const TextStyle(color: Color(0xFFD1C8E0), fontSize: 13, height: 1.65),
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _metaChip(Icons.alt_route_rounded, _copy('3 decisions', '٣ قرارات', '3 décisions', language)),
              _metaChip(Icons.schedule_rounded, _copy('2–3 min', '٢–٣ دقائق', '2–3 min', language)),
              _metaChip(Icons.lock_outline_rounded, _copy('Private on this device', 'خاص على هذا الجهاز', 'Privé sur cet appareil', language)),
            ],
          ),
          ValueListenableBuilder<RetentionSnapshot>(
            valueListenable: MindMatchRetention.instance.snapshot,
            builder: (context, retention, _) => retention.completedToday
                ? Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 15),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: mindSuccess.withOpacity(.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: mindSuccess.withOpacity(.28)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline_rounded, color: mindSuccess, size: 18),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            _copy(
                              'You completed today’s moment. You can replay it any time.',
                              'أكملت لحظة اليوم. يمكنك خوضها مجدداً متى شئت.',
                              'Tu as terminé le moment du jour. Tu peux le rejouer quand tu veux.',
                              language,
                            ),
                            style: const TextStyle(color: mindSuccess, fontSize: 10, height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 22),
          Text(
            _copy(
              'There are no right answers. Follow the choices that feel natural in this story.',
              'لا توجد إجابات صحيحة أو خاطئة. اختر ما يبدو طبيعياً لك داخل هذه القصة.',
              'Il n’y a pas de bonne réponse. Choisis ce qui te semble naturel dans cette histoire.',
              language,
            ),
            style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _metaChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: mindSurface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: mindBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: mindLilac),
          const SizedBox(width: 7),
          Text(label, style: const TextStyle(color: mindMuted, fontSize: 10, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildDecision(String language) {
    final prompt = dailyMindMomentPrompts[_step];
    final selected = _answers.length > _step ? _answers[_step] : -1;
    final icons = <IconData>[
      Icons.explore_rounded,
      Icons.visibility_rounded,
      Icons.people_alt_rounded,
      Icons.route_rounded,
    ];
    final letters = <String>['A', 'B', 'C', 'D'];

    return SingleChildScrollView(
      key: ValueKey('daily-moment-step-$_step'),
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _copy('THE STORY UNFOLDS', 'تتطور القصة', 'L’HISTOIRE AVANCE', language),
                  style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                ),
              ),
              Text(
                '${_step + 1} / 3',
                style: const TextStyle(color: mindLilac, fontSize: 12, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: (_step + 1) / 3,
              minHeight: 6,
              backgroundColor: mindSurfaceRaised,
              valueColor: const AlwaysStoppedAnimation<Color>(mindPurple),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            _scenario.title.forLanguage(language).toUpperCase(),
            style: const TextStyle(color: mindMuted, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .8),
          ),
          const SizedBox(height: 13),
          Text(
            prompt.prompt.forLanguage(language),
            style: const TextStyle(fontSize: 25, height: 1.2, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 22),
          ...List<Widget>.generate(4, (index) {
            final isSelected = selected == index;
            return Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Semantics(
                button: true,
                selected: isSelected,
                label: prompt.options[index].forLanguage(language),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _select(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF302448) : mindSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: isSelected ? mindPurple : mindBorder, width: isSelected ? 1.6 : 1),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? mindPurple : mindSurfaceRaised,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: isSelected
                              ? const Icon(Icons.check_rounded, color: Color(0xFF160F25), size: 19)
                              : Icon(icons[index], color: mindLilac, size: 18),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Text(
                            prompt.options[index].forLanguage(language),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              height: 1.4,
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(letters[index], style: const TextStyle(color: mindMuted, fontSize: 10, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 4),
          Text(
            _copy('Choose the answer that feels most like your move.', 'اختر الإجابة الأقرب إلى تصرفك.', 'Choisis la réponse qui correspond le mieux à ton réflexe.', language),
            style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildReveal(String language) {
    final outcome = _outcome!;
    final profile = dailyMindMomentProfile(outcome.style);
    final selected = outcome.evidence;

    return SingleChildScrollView(
      key: const ValueKey('daily-moment-reveal'),
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF45315F), Color(0xFF211A35), Color(0xFF171326)],
              ),
              border: Border.all(color: const Color(0xFF725B9B)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, color: mindGold, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      _copy('YOUR MOMENT, DECODED', 'اختياراتك، وما وراءها', 'TON MOMENT DÉCODÉ', language),
                      style: const TextStyle(color: mindGold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .7),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  profile.title.forLanguage(language),
                  style: const TextStyle(fontSize: 27, height: 1.12, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                Text(
                  profile.description.forLanguage(language),
                  style: const TextStyle(color: Color(0xFFD7CFE4), fontSize: 12, height: 1.65),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _copy('WHAT SHAPED THIS READ', 'ما الذي شكّل هذا الانطباع؟', 'CE QUI A GUIDÉ CETTE LECTURE', language),
            style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8),
          ),
          const SizedBox(height: 11),
          ...List<Widget>.generate(selected.length, (index) {
            final answer = dailyMindMomentPrompts[index].options[selected[index]].forLanguage(language);
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: mindSurface,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: mindBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 25,
                    height: 25,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: mindPurple.withOpacity(.16), borderRadius: BorderRadius.circular(8)),
                    child: Text('${index + 1}', style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(width: 11),
                  Expanded(child: Text(answer, style: const TextStyle(color: Colors.white, fontSize: 11, height: 1.45))),
                ],
              ),
            );
          }),
          const SizedBox(height: 9),
          _reflectionCard(
            icon: Icons.question_answer_outlined,
            title: _copy('A question to keep', 'سؤال يستحق التفكير', 'Une question à garder', language),
            body: profile.reflection.forLanguage(language),
          ),
          const SizedBox(height: 10),
          _reflectionCard(
            icon: Icons.lightbulb_outline_rounded,
            title: _copy('A tiny experiment', 'تجربة صغيرة', 'Une petite expérience', language),
            body: profile.experiment.forLanguage(language),
          ),
          const SizedBox(height: 15),
          Text(
            _copy(
              'This is a reflection on your choices in this one story — not a fixed personality label or a scientific assessment.',
              'هذا انعكاس لاختياراتك في هذه القصة فقط، وليس تصنيفاً ثابتاً لشخصيتك أو تقييماً علمياً.',
              'Cette lecture reflète tes choix dans cette histoire uniquement — ce n’est ni une étiquette fixe ni une évaluation scientifique.',
              language,
            ),
            style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.55),
          ),
        ],
      ),
    );
  }

  Widget _reflectionCard({required IconData icon, required String title, required String body}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: mindSurface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: mindBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: mindGold, size: 19),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(body, style: const TextStyle(color: Colors.white, fontSize: 11, height: 1.55)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
