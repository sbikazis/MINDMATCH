import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/core/widgets/mindmatch_asset_image.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';

class MindJourneyScreen extends StatefulWidget {
  const MindJourneyScreen({super.key});

  @override
  State<MindJourneyScreen> createState() => _MindJourneyScreenState();
}

class _MindJourneyScreenState extends State<MindJourneyScreen> {
  String _copy(String en, String ar, String fr) {
    switch (Localizations.localeOf(context).languageCode) {
      case 'ar': return ar;
      case 'fr': return fr;
      default: return en;
    }
  }

  @override
  void initState() {
    super.initState();
    MindMatchJourney.instance.load();
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: mindSurface,
        title: Text(_copy('Reset Mind Passport?', 'إعادة ضبط جواز العقل؟', 'Réinitialiser le passeport mental ?')),
        content: Text(_copy(
          'This clears local XP, discovered themes, explored questions, and journey events on this device. This cannot be undone.',
          'سيؤدي ذلك إلى مسح النقاط والموضوعات المكتشفة والأسئلة المستكشفة وسجل الرحلة المحفوظ محلياً على هذا الجهاز. لا يمكن التراجع عن ذلك.',
          'Cela effacera les XP, thèmes découverts, questions explorées et événements enregistrés sur cet appareil. Cette action est irréversible.',
        ), style: const TextStyle(color: mindMuted, height: 1.45)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_copy('CANCEL', 'إلغاء', 'ANNULER'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: mindDanger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(_copy('RESET', 'إعادة الضبط', 'RÉINITIALISER')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await MindMatchJourney.instance.reset();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_copy('Mind Passport was reset on this device.', 'تمت إعادة ضبط جواز العقل على هذا الجهاز.', 'Le passeport mental a été réinitialisé sur cet appareil.')),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Localizations.localeOf(context).languageCode == 'ar';
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: mindBackground,
        appBar: AppBar(
          backgroundColor: mindBackground,
          title: Text(_copy('MIND JOURNEY', 'رحلة العقل', 'PARCOURS MENTAL'),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1)),
          actions: [
            IconButton(
              tooltip: _copy('Reset local progress', 'إعادة ضبط التقدم المحلي', 'Réinitialiser la progression locale'),
              onPressed: _confirmReset,
              icon: const Icon(Icons.restart_alt_rounded, color: mindMuted),
            ),
          ],
        ),
        body: ValueListenableBuilder<MindJourneySnapshot>(
          valueListenable: MindMatchJourney.instance.snapshot,
          builder: (context, progress, _) {
            final next = switch (progress.level) { 1 => 100, 2 => 300, 3 => 650, 4 => 1200, _ => 1200 };
            final previous = switch (progress.level) { 1 => 0, 2 => 100, 3 => 300, 4 => 650, _ => 1200 };
            final fraction = progress.level == 5 ? 1.0 : ((progress.totalXp - previous) / (next - previous)).clamp(0.0, 1.0);
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: progress.level >= 5
                        ? const [Color(0xFF69508F), Color(0xFF34264E), Color(0xFF15121F)]
                        : progress.level >= 4
                          ? const [Color(0xFF554477), Color(0xFF29203D), Color(0xFF15121F)]
                          : const [Color(0xFF49336C), Color(0xFF211A35), Color(0xFF15121F)]),
                    border: Border.all(color: const Color(0xFF725B9B)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_copy('YOUR MIND IS IN MOTION', 'عقلك في رحلة اكتشاف', 'TON ESPRIT ÉVOLUE'),
                      style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 14),
                    Text(_copy(_levelName(progress.level), _levelArabic(progress.level), _levelFrench(progress.level)),
                      style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    Text('${progress.totalXp} XP', style: const TextStyle(color: mindLilac, fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 16),
                    ClipRRect(borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(value: fraction, minHeight: 9, backgroundColor: mindSurface,
                        valueColor: const AlwaysStoppedAnimation<Color>(mindPurple))),
                    const SizedBox(height: 8),
                    Text(progress.level == 5
                      ? _copy('You reached the highest journey level.', 'وصلت إلى أعلى مستوى في الرحلة.', 'Tu as atteint le niveau maximum.')
                      : _copy('${next - progress.totalXp} XP to your next level', 'بقي ${next - progress.totalXp} نقطة للمستوى التالي', 'Encore ${next - progress.totalXp} XP avant le prochain niveau'),
                      style: const TextStyle(color: mindMuted, fontSize: 11)),
                  ]),
                ),
                const SizedBox(height: 24),
                Row(children: [
                  Expanded(child: Text(_copy('MIND PASSPORT', 'جواز العقل', 'PASSEPORT MENTAL'),
                    style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2))),
                  Text('${progress.discoveredThemes.length} / 8',
                    style: const TextStyle(color: mindLilac, fontSize: 12, fontWeight: FontWeight.w900)),
                ]),
                const SizedBox(height: 7),
                Text(_copy('Discover the ways you think by exploring different kinds of questions.',
                  'اكتشف طرق تفكيرك من خلال استكشاف أنواع مختلفة من الأسئلة.',
                  'Découvre tes façons de penser en explorant différents types de questions.'),
                  style: const TextStyle(color: mindMuted, height: 1.5, fontSize: 12)),
                const SizedBox(height: 13),
                _constellation(progress, Localizations.localeOf(context).languageCode),
                const SizedBox(height: 14),
                Text(_copy('THEME LIST', 'قائمة الموضوعات', 'LISTE DES THÈMES'),
                  style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                const SizedBox(height: 8),
                ...MindTheme.values.map((theme) {
                  final tagged = mindThemeByQuestionId.entries
                      .where((entry) => entry.value.contains(theme))
                      .map((entry) => entry.key).toSet();
                  final found = tagged.intersection(progress.discoveredQuestionIds).length;
                  final unlocked = progress.discoveredThemes.contains(theme);
                  final language = Localizations.localeOf(context).languageCode;
                  return Semantics(
                    button: true,
                    label: '${_themeName(theme, language)}. ${_copy('$found of 2 distinct questions explored', 'تم استكشاف $found من سؤالين مختلفين', '$found questions distinctes explorées')}. ${_copy(unlocked ? 'Discovered' : 'Not yet discovered', unlocked ? 'تم اكتشافه' : 'لم يُكتشف بعد', unlocked ? 'Découvert' : 'Pas encore découvert')}.',
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 7),
                      decoration: BoxDecoration(
                        color: mindSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: mindBorder),
                      ),
                      child: ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 2),
                        leading: Icon(_themeIcon(theme), color: unlocked ? mindLilac : mindMuted, size: 20),
                        title: Text(_themeName(theme, language),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                        subtitle: Text(_copy('$found of 2 distinct questions explored',
                          'تم استكشاف $found من سؤالين مختلفين',
                          '$found questions distinctes explorées'),
                          style: const TextStyle(color: mindMuted, fontSize: 10)),
                        trailing: Icon(unlocked ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
                          color: unlocked ? mindSuccess : mindMuted, size: 17),
                        onTap: () => _showThemeDetails(theme, language, tagged, progress),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 22),
                Text(_copy('YOUR ACHIEVEMENTS', 'إنجازاتك', 'TES RÉUSSITES'),
                  style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                const SizedBox(height: 9),
                _achievementCard(
                  _copy('First discovery', 'الاكتشاف الأول', 'Première découverte'),
                  _copy('Complete your first journey activity.', 'أكمل أول نشاط في رحلتك.', 'Termine ta première activité.'),
                  Icons.emoji_events_outlined, progress.unlockedAchievementIds.contains('first_discovery'), image: 'assets/images/achievements/first_discovery.webp'),
                _achievementCard(
                  _copy('Ten milestones', 'عشر محطات', 'Dix étapes'),
                  _copy('Complete 10 distinct journey activities.', 'أكمل 10 أنشطة مختلفة في الرحلة.', 'Termine 10 activités distinctes.'),
                  Icons.flag_outlined, progress.unlockedAchievementIds.contains('ten_milestones'), image: 'assets/images/achievements/decision_master.webp'),
                _achievementCard(
                  _copy('Curious explorer', 'مستكشف فضولي', 'Explorateur curieux'),
                  _copy('Explore 10 distinct questions.', 'استكشف 10 أسئلة مختلفة.', 'Explore 10 questions distinctes.'),
                  Icons.travel_explore_rounded, progress.unlockedAchievementIds.contains('curious_explorer'), image: 'assets/images/achievements/mind_explorer.webp'),
                _achievementCard(
                  _copy('Three horizons', 'ثلاثة آفاق', 'Trois horizons'),
                  _copy('Discover three Mind Passport themes.', 'اكتشف ثلاثة موضوعات في جواز العقل.', 'Découvre trois thèmes du passeport.'),
                  Icons.hub_outlined, progress.unlockedAchievementIds.contains('three_horizons'), image: 'assets/images/achievements/emotional_insight.webp'),
                _achievementCard(
                  _copy('Complete constellation', 'الكوكبة المكتملة', 'Constellation complète'),
                  _copy('Discover all eight Mind Passport themes.', 'اكتشف موضوعات جواز العقل الثمانية.', 'Découvre les huit thèmes du passeport.'),
                  Icons.stars_rounded, progress.unlockedAchievementIds.contains('complete_constellation'), image: 'assets/images/achievements/mindmatch_legend.webp'),
                const SizedBox(height: 18),
                Text(_copy('A NEXT STEP TO EXPLORE', 'خطوة مقترحة للاكتشاف', 'UNE PROCHAINE PISTE'),
                  style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                const SizedBox(height: 9),
                _recommendationCard(progress, Localizations.localeOf(context).languageCode),
                const SizedBox(height: 22),
                Text(_copy('JOURNEY REWARDS', 'مكافآت الرحلة', 'RÉCOMPENSES DU PARCOURS'),
                  style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                const SizedBox(height: 9),
                _rewardCard(
                  _copy('Explorer frame', 'إطار المستكشف', 'Cadre explorateur'),
                  _copy('A profile frame for reaching Mind Explorer.', 'إطار للملف الشخصي عند بلوغ مستوى مستكشف العقل.', 'Un cadre de profil obtenu au niveau Explorateur mental.'),
                  Icons.crop_square_rounded,
                  progress.level >= 2,
                ),
                _rewardCard(
                  _copy('Perspective badge', 'شارة المنظور', 'Badge perspective'),
                  _copy('A badge for reaching Perspective Seeker.', 'شارة عند بلوغ مستوى باحث المنظورات.', 'Un badge obtenu au niveau Chercheur de perspectives.'),
                  Icons.military_tech_rounded,
                  progress.level >= 3,
                ),
                _rewardCard(
                  _copy('Violet accent palette', 'ألوان بنفسجية مميزة', 'Palette violette'),
                  _copy('A visual accent unlocked at Deep Thinker.', 'لمسات بصرية تُفتح عند بلوغ مستوى المفكر العميق.', 'Des accents visuels débloqués au niveau Penseur profond.'),
                  Icons.palette_outlined,
                  progress.level >= 4,
                ),
                _rewardCard(
                  _copy('Mind Master passport theme', 'سمة جواز سيد العقل', 'Thème du passeport Maître de l’esprit'),
                  _copy('A distinctive passport visual theme for the highest level.', 'سمة بصرية مميزة لجواز العقل عند بلوغ أعلى مستوى.', 'Un thème visuel spécial du passeport au niveau maximal.'),
                  Icons.auto_awesome_rounded,
                  progress.level >= 5,
                ),
                const SizedBox(height: 14),
                Text(_copy('YOUR JOURNEY', 'تقدمك', 'TA PROGRESSION'),
                  style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                const SizedBox(height: 10),
                _stat(_copy('Completed moments', 'اللحظات المكتملة', 'Moments terminés'), progress.completedEventIds.length.toString()),
                _stat(_copy('Questions explored', 'الأسئلة المستكشفة', 'Questions explorées'), progress.discoveredQuestionIds.length.toString()),
                const SizedBox(height: 18),
                Text(_copy('MILESTONES', 'الإنجازات', 'ÉTAPES CLÉS'),
                  style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                const SizedBox(height: 9),
                _milestone(
                  _copy('First discovery', 'الاكتشاف الأول', 'Première découverte'),
                  _copy('Complete your first activity.', 'أكمل أول نشاط لك.', 'Termine ta première activité.'),
                  progress.completedEventIds.isNotEmpty,
                  Icons.flag_rounded,
                ),
                _milestone(
                  _copy('Curious explorer', 'المستكشف الفضولي', 'Explorateur curieux'),
                  _copy('Explore 10 distinct questions.', 'استكشف 10 أسئلة مختلفة.', 'Explore 10 questions distinctes.'),
                  progress.discoveredQuestionIds.length >= 10,
                  Icons.travel_explore_rounded,
                ),
                _milestone(
                  _copy('Four perspectives', 'أربع زوايا', 'Quatre perspectives'),
                  _copy('Discover four Mind Passport themes.', 'اكتشف أربعة موضوعات في جواز العقل.', 'Découvre quatre thèmes du passeport mental.'),
                  progress.discoveredThemes.length >= 4,
                  Icons.auto_awesome_rounded,
                ),
                _milestone(
                  _copy('Mind Master', 'سيد العقل', 'Maître de l’esprit'),
                  _copy('Reach level five in your own time.', 'صل إلى المستوى الخامس وفق وتيرتك.', 'Atteins le niveau cinq à ton rythme.'),
                  progress.level >= 5,
                  Icons.workspace_premium_rounded,
                ),
                const SizedBox(height: 12),
                Text(_copy('Progress is saved privately on this device. It is not a public ranking.',
                  'يُحفظ تقدمك بشكل خاص على هذا الجهاز، ولا يمثل ترتيباً عاماً.',
                  'Ta progression reste privée sur cet appareil. Ce n’est pas un classement public.'),
                  style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.5)),
              ],
            );
          },
        ),
      ),
    );
  }


  Widget _milestone(String title, String description, bool unlocked, IconData icon) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
    decoration: BoxDecoration(
      color: mindSurface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: unlocked ? mindLilac.withOpacity(.55) : mindBorder),
    ),
    child: Row(children: [
      Icon(icon, color: unlocked ? mindGold : mindMuted, size: 21),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
        const SizedBox(height: 3),
        Text(description, style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.35)),
      ])),
      Icon(unlocked ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
        color: unlocked ? mindSuccess : mindMuted, size: 17),
    ]),
  );

  Widget _achievementCard(String title, String description, IconData icon, bool unlocked, {String? image}) => Container(
    margin: const EdgeInsets.only(bottom: 7),
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
    decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(14),
      border: Border.all(color: unlocked ? mindLilac.withOpacity(.5) : mindBorder)),
    child: Row(children: [
      if (image != null)
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: MindMatchAssetImage(
            assetPath: image,
            width: 46,
            height: 46,
            fallbackIcon: icon,
          ),
        )
      else
        Icon(icon, color: unlocked ? mindGold : mindMuted, size: 21),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
        const SizedBox(height: 2),
        Text(description, style: const TextStyle(color: mindMuted, fontSize: 9, height: 1.35)),
      ])),
      Icon(unlocked ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
        color: unlocked ? mindSuccess : mindMuted, size: 17),
    ]),
  );

  Widget _recommendationCard(MindJourneySnapshot progress, String language) {
    int count(MindTheme theme) => mindThemeByQuestionId.entries
      .where((entry) => entry.value.contains(theme))
      .where((entry) => progress.discoveredQuestionIds.contains(entry.key)).length;
    final candidates = MindTheme.values.where((theme) => !progress.discoveredThemes.contains(theme)).toList()
      ..sort((a, b) => count(b).compareTo(count(a)));
    if (candidates.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(15), border: Border.all(color: mindBorder)),
        child: Text(_copy('You have discovered every passport theme. Keep exploring at your own pace.',
          'اكتشفت جميع موضوعات جواز العقل. واصل الاستكشاف بالوتيرة التي تناسبك.',
          'Tu as découvert tous les thèmes du passeport. Continue à explorer à ton rythme.'),
          style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5)),
      );
    }
    final theme = candidates.first;
    final found = count(theme);
    final tagged = mindThemeByQuestionId.entries
      .where((entry) => entry.value.contains(theme)).map((entry) => entry.key).toSet();
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () => _showThemeDetails(theme, language, tagged, progress),
      child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: const LinearGradient(colors: [Color(0xFF302448), Color(0xFF1C192B)]),
        border: Border.all(color: mindLilac.withOpacity(.45)),
      ),
      child: Row(children: [
        Icon(_themeIcon(theme), color: mindGold, size: 25),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_themeName(theme, language), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(found == 1
            ? _copy('Explore one more distinct question in this theme to discover it.',
              'استكشف سؤالاً مختلفاً إضافياً في هذا الموضوع لاكتشافه.',
              'Explore une autre question distincte de ce thème pour le découvrir.')
            : _copy('Try a question from this theme to begin discovering it.',
              'جرّب سؤالاً من هذا الموضوع لبدء اكتشافه.',
              'Essaie une question de ce thème pour commencer à le découvrir.'),
            style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.4)),
        ])),
        Text('$found/2', style: const TextStyle(color: mindLilac, fontWeight: FontWeight.w900)),
      ]),
      ),
    );
  }

  Widget _rewardCard(String title, String description, IconData icon, bool unlocked) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: BoxDecoration(
      color: mindSurface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: unlocked ? mindLilac.withOpacity(.55) : mindBorder),
    ),
    child: Row(children: [
      Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: (unlocked ? mindGold : mindMuted).withOpacity(.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: unlocked ? mindGold : mindMuted, size: 20),
      ),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
        const SizedBox(height: 3),
        Text(description, style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.4)),
      ])),
      const SizedBox(width: 8),
      Icon(unlocked ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
        color: unlocked ? mindSuccess : mindMuted, size: 18),
    ]),
  );

  Widget _constellation(MindJourneySnapshot progress, String language) {
    final themes = MindTheme.values;
    return LayoutBuilder(builder: (context, constraints) {
      final size = math.min(constraints.maxWidth, 330.0);
      final center = size / 2;
      final radius = size * .34;
      return Center(child: SizedBox(width: size, height: size, child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _ConstellationPainter())),
        Positioned(
          left: center - 45, top: center - 45,
          child: Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(colors: [Color(0xFF59438D), Color(0xFF211A35)]),
              border: Border.all(color: mindLilac.withOpacity(.6), width: 1.5),
              boxShadow: [BoxShadow(color: mindPurple.withOpacity(.25), blurRadius: 20)],
            ),
            child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.psychology_alt_rounded, color: mindGold, size: 27),
              Text('MINDMATCH', style: TextStyle(color: mindLilac, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 1)),
            ]),
          ),
        ),
        for (var i = 0; i < themes.length; i++)
          _themeNode(themes[i], i, center, radius, size, language, progress),
      ])));
    });
  }

  Widget _themeNode(MindTheme theme, int index, double center, double radius,
      double size, String language, MindJourneySnapshot progress) {
    const nodeSize = 64.0;
    final angle = -math.pi / 2 + index * math.pi / 4;
    final left = (center + radius * math.cos(angle) - nodeSize / 2).clamp(0.0, size - nodeSize);
    final top = (center + radius * math.sin(angle) - nodeSize / 2).clamp(0.0, size - nodeSize);
    final tagged = mindThemeByQuestionId.entries
        .where((entry) => entry.value.contains(theme)).map((entry) => entry.key).toSet();
    final found = tagged.intersection(progress.discoveredQuestionIds).length;
    final unlocked = progress.discoveredThemes.contains(theme);
    return Positioned(left: left, top: top, child: Tooltip(
      message: _themeName(theme, language),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _showThemeDetails(theme, language, tagged, progress),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          width: nodeSize, height: nodeSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: unlocked
              ? const LinearGradient(colors: [Color(0xFF354B72), Color(0xFF242044)])
              : const LinearGradient(colors: [Color(0xFF211D33), Color(0xFF171426)]),
            border: Border.all(color: unlocked ? mindLilac.withOpacity(.9) : mindBorder, width: unlocked ? 1.6 : 1),
            boxShadow: unlocked ? [BoxShadow(color: mindLilac.withOpacity(.2), blurRadius: 14)] : const [],
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(_themeIcon(theme), color: unlocked ? mindLilac : mindMuted, size: 18),
            const SizedBox(height: 2),
            Text(_themeShortName(theme, language), textAlign: TextAlign.center, maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: unlocked ? Colors.white : mindMuted, fontSize: 8, fontWeight: FontWeight.w800)),
            Text(unlocked ? '✓' : '$found/2',
              style: TextStyle(color: unlocked ? mindSuccess : mindMuted, fontSize: 9, fontWeight: FontWeight.w900)),
          ]),
        ),
      ),
    ));
  }

  void _showThemeDetails(MindTheme theme, String language, Set<String> tagged,
      MindJourneySnapshot progress) {
    final found = tagged.intersection(progress.discoveredQuestionIds);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: mindSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(_themeIcon(theme), color: mindLilac, size: 24),
            const SizedBox(width: 10),
            Expanded(child: Text(_themeName(theme, language), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900))),
            Text('${found.length}/2', style: const TextStyle(color: mindLilac, fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 8),
          Text(_copy('Complete two distinct tagged questions to discover this theme.',
            'أكمل سؤالين مختلفين مرتبطين بهذا الموضوع لاكتشافه.',
            'Termine deux questions distinctes associées à ce thème pour le découvrir.'),
            style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.5)),
          const SizedBox(height: 12),
          if (found.isEmpty)
            Text(_copy('No contributing questions recorded yet.', 'لم تُسجل أسئلة مساهمة بعد.', 'Aucune question contributive enregistrée pour le moment.'),
              style: const TextStyle(color: mindMuted, fontSize: 12))
          else
            ...found.map((id) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                const Icon(Icons.check_circle_outline_rounded, color: mindSuccess, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(id.replaceAll('_', ' '), style: const TextStyle(color: Colors.white, fontSize: 12))),
              ]),
            )),
        ]),
      )),
    );
  }

  IconData _themeIcon(MindTheme theme) => switch (theme) {
    MindTheme.curiosity => Icons.travel_explore_rounded,
    MindTheme.planning => Icons.route_rounded,
    MindTheme.empathy => Icons.favorite_border_rounded,
    MindTheme.creativity => Icons.auto_awesome_rounded,
    MindTheme.logic => Icons.account_tree_rounded,
    MindTheme.socialPerspective => Icons.groups_2_rounded,
    MindTheme.riskUncertainty => Icons.explore_rounded,
    MindTheme.communication => Icons.forum_outlined,
  };

  String _themeShortName(MindTheme theme, String lang) {
    const names = {
      MindTheme.curiosity: ['Curious', 'فضول', 'Curieux'],
      MindTheme.planning: ['Planning', 'تخطيط', 'Planif.'],
      MindTheme.empathy: ['Empathy', 'تعاطف', 'Empathie'],
      MindTheme.creativity: ['Create', 'إبداع', 'Créativité'],
      MindTheme.logic: ['Logic', 'منطق', 'Logique'],
      MindTheme.socialPerspective: ['Social', 'اجتماعي', 'Social'],
      MindTheme.riskUncertainty: ['Risk', 'مخاطرة', 'Risque'],
      MindTheme.communication: ['Connect', 'تواصل', 'Échange'],
    };
    return names[theme]![lang == 'ar' ? 1 : lang == 'fr' ? 2 : 0];
  }

  Widget _stat(String label, String value) => Container(
    margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(15), border: Border.all(color: mindBorder)),
    child: Row(children: [Expanded(child: Text(label, style: const TextStyle(color: mindMuted, fontSize: 12))),
      Text(value, style: const TextStyle(color: mindLilac, fontWeight: FontWeight.w900, fontSize: 15))]),
  );

  String _levelName(int level) => const ['','Curious Mind','Mind Explorer','Perspective Seeker','Deep Thinker','Mind Master'][level];
  String _levelArabic(int level) => const ['','العقل الفضولي','مستكشف العقل','باحث المنظورات','المفكر العميق','سيد العقل'][level];
  String _levelFrench(int level) => const ['','Esprit curieux','Explorateur mental','Chercheur de perspectives','Penseur profond','Maître de l’esprit'][level];

  String _themeName(MindTheme theme, String lang) {
    const names = {
      MindTheme.curiosity: ['Curiosity','الفضول','Curiosité'],
      MindTheme.planning: ['Planning','التخطيط','Planification'],
      MindTheme.empathy: ['Empathy','التعاطف','Empathie'],
      MindTheme.creativity: ['Creativity','الإبداع','Créativité'],
      MindTheme.logic: ['Logic','المنطق','Logique'],
      MindTheme.socialPerspective: ['Social perspective','المنظور الاجتماعي','Perspective sociale'],
      MindTheme.riskUncertainty: ['Risk & uncertainty','المخاطرة وعدم اليقين','Risque et incertitude'],
      MindTheme.communication: ['Communication','التواصل','Communication'],
    };
    final i = lang == 'ar' ? 1 : lang == 'fr' ? 2 : 0;
    return names[theme]![i];
  }
}

class _ConstellationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * .34;
    final orbit = Paint()..color = mindLilac.withOpacity(.17)..style = PaintingStyle.stroke..strokeWidth = 1;
    canvas.drawCircle(center, radius, orbit);
    canvas.drawCircle(center, radius * .58, orbit..color = mindLilac.withOpacity(.09));
    final spoke = Paint()..color = mindLilac.withOpacity(.16)..strokeWidth = 1;
    for (var i = 0; i < 8; i++) {
      final angle = -math.pi / 2 + i * math.pi / 4;
      final end = Offset(center.dx + radius * math.cos(angle), center.dy + radius * math.sin(angle));
      canvas.drawLine(center, end, spoke);
      canvas.drawCircle(end, 2, Paint()..color = mindLilac.withOpacity(.45));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
