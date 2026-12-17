import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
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
        ),
        body: ValueListenableBuilder<MindJourneySnapshot>(
          valueListenable: MindMatchJourney.instance.snapshot,
          builder: (context, progress, _) {
            final next = switch (progress.level) { 1 => 100, 2 => 300, 3 => 650, 4 => 1200, _ => 1200 };
            final previous = switch (progress.level) { 1 => 0, 2 => 100, 3 => 300, 4 => 650, _ => 1200 };
            final fraction = progress.level == 5 ? 1.0 : ((progress.totalXp - previous) / (next - previous)).clamp(0.0, 1.0);
            final themes = MindTheme.values;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [Color(0xFF49336C), Color(0xFF211A35), Color(0xFF15121F)]),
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
                Text(_copy('MIND PASSPORT', 'جواز العقل', 'PASSEPORT MENTAL'),
                  style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                const SizedBox(height: 7),
                Text(_copy('Discover the ways you think by exploring different kinds of questions.',
                  'اكتشف طرق تفكيرك من خلال استكشاف أنواع مختلفة من الأسئلة.',
                  'Découvre tes façons de penser en explorant différents types de questions.'),
                  style: const TextStyle(color: mindMuted, height: 1.5, fontSize: 12)),
                const SizedBox(height: 13),
                ...themes.map((theme) {
                  final unlocked = progress.discoveredThemes.contains(theme);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
                    decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: unlocked ? mindPurple.withOpacity(.7) : mindBorder)),
                    child: Row(children: [
                      Icon(unlocked ? Icons.auto_awesome_rounded : Icons.lock_outline_rounded,
                        color: unlocked ? mindLilac : mindMuted, size: 19),
                      const SizedBox(width: 12),
                      Expanded(child: Text(_themeName(theme, Localizations.localeOf(context).languageCode),
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800,
                          color: unlocked ? Colors.white : mindMuted))),
                      Text(unlocked
                        ? _copy('DISCOVERED', 'مكتشف', 'DÉCOUVERT')
                        : _copy('LOCKED', 'مقفل', 'VERROUILLÉ'),
                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900,
                          color: unlocked ? mindSuccess : mindMuted)),
                    ]),
                  );
                }),
                const SizedBox(height: 14),
                Text(_copy('YOUR JOURNEY', 'تقدمك', 'TA PROGRESSION'),
                  style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                const SizedBox(height: 10),
                _stat(_copy('Completed moments', 'اللحظات المكتملة', 'Moments terminés'), progress.completedEventIds.length.toString()),
                _stat(_copy('Questions explored', 'الأسئلة المستكشفة', 'Questions explorées'), progress.discoveredQuestionIds.length.toString()),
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
