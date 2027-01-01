import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';

class WeeklyWrappedScreen extends StatelessWidget {
  const WeeklyWrappedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final rtl = lang == 'ar';
    String copy(String en, String ar, String fr) => lang == 'ar' ? ar : lang == 'fr' ? fr : en;
    final now = DateTime.now();
    final cutoff = now.subtract(const Duration(days: 7));
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: mindBackground,
        appBar: AppBar(
          backgroundColor: mindBackground,
          title: Text(copy('WEEKLY MIND WRAPPED', 'ملخص أسبوعك الذهني', 'TON RÉCAP MENTAL'),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: .8)),
        ),
        body: ValueListenableBuilder<List<QuizHistoryEntry>>(
          valueListenable: MindMatchHistory.instance.entries,
          builder: (context, entries, _) {
            final recent = entries.where((entry) =>
              !entry.completedAt.isBefore(cutoff) && !entry.completedAt.isAfter(now)).toList();
            final totalAnswers = recent.fold<int>(0, (sum, entry) => sum + entry.answers.length);
            final matches = recent.where((entry) => entry.matchPercent != null).toList();
            final averageMatch = matches.isEmpty ? null :
              (matches.fold<int>(0, (sum, entry) => sum + entry.matchPercent!) / matches.length).round();
            final eligible = recent.length >= 3;
            return ListView(
              padding: const EdgeInsets.all(22),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [Color(0xFF49316F), Color(0xFF211832), Color(0xFF15121F)]),
                    border: Border.all(color: const Color(0xFF8065B4)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.auto_awesome_rounded, color: mindGold, size: 32),
                    const SizedBox(height: 15),
                    Text(eligible
                      ? copy('YOUR WEEK IN MINDMATCH', 'أسبوعك في MINDMATCH', 'TA SEMAINE SUR MINDMATCH')
                      : copy('YOUR WEEK IS JUST STARTING', 'أسبوعك بدأ للتو', 'TA SEMAINE COMMENCE'),
                      style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 10),
                    Text(eligible
                      ? copy('A little more discovery.', 'المزيد من الاكتشاف.', 'Encore un peu de découverte.')
                      : copy('Play a few sessions to unlock your real recap.', 'أكمل ثلاث جلسات على الأقل لعرض ملخص مبني على نشاطك الحقيقي.', 'Termine au moins trois sessions pour obtenir un récap basé sur ton activité réelle.'),
                      style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, height: 1.3)),
                    const SizedBox(height: 8),
                    Text(copy('Based only on quiz sessions saved on this device during the last 7 days.',
                      'يعتمد فقط على جلسات الاختبارات المحفوظة على هذا الجهاز خلال آخر 7 أيام.',
                      'Basé uniquement sur les sessions de quiz enregistrées sur cet appareil durant les 7 derniers jours.'),
                      style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5)),
                  ]),
                ),
                const SizedBox(height: 20),
                if (eligible) ...[
                  _metric(copy('Sessions completed', 'الجلسات المكتملة', 'Sessions terminées'), recent.length.toString(), Icons.check_circle_outline_rounded),
                  _metric(copy('Choices explored', 'الاختيارات المستكشفة', 'Choix explorés'), totalAnswers.toString(), Icons.bubble_chart_outlined),
                  _metric(copy('Friend match average', 'متوسط تطابق الأصدقاء', 'Moyenne des matchs'), averageMatch == null ? copy('No friend matches yet', 'لا توجد مقارنات مع الأصدقاء بعد', 'Aucun match entre amis') : '$averageMatch%', Icons.people_outline_rounded),
                  const SizedBox(height: 14),
                  Text(copy('A note about this recap', 'ملاحظة حول هذا الملخص', 'À propos de ce récap'),
                    style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text(copy('It does not include daily stories or live-room activity unless those sessions are saved in quiz history. No population comparisons or personality labels are generated.',
                    'لا يشمل القصص اليومية أو الغرف المباشرة ما لم تُحفظ تلك الجلسات في سجل الاختبارات. ولا ينشئ مقارنات مع الآخرين أو تصنيفات للشخصية.',
                    'Les histoires quotidiennes et les salons en direct ne sont pas inclus sauf si leurs sessions figurent dans l’historique des quiz. Aucun classement de population ni profil de personnalité n’est généré.'),
                    style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.55)),
                ] else ...[
                  _metric(copy('Sessions so far', 'الجلسات حتى الآن', 'Sessions pour le moment'), recent.length.toString(), Icons.play_circle_outline_rounded),
                  const SizedBox(height: 10),
                  Text(copy('Your recap appears after 3 completed quiz sessions in a rolling 7-day window. Nothing is estimated or invented.',
                    'سيظهر ملخصك بعد إكمال 3 جلسات اختبارات خلال نافذة متحركة من 7 أيام. لا يتم تقدير أي بيانات أو اختلاقها.',
                    'Ton récap apparaît après 3 sessions de quiz terminées sur une période glissante de 7 jours. Aucune donnée n’est estimée ou inventée.'),
                    style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.6)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _metric(String label, String value, IconData icon) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(17), border: Border.all(color: mindBorder)),
    child: Row(children: [
      Icon(icon, color: mindLilac, size: 21),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: const TextStyle(color: mindMuted, fontSize: 11, fontWeight: FontWeight.w700))),
      Text(value, style: const TextStyle(color: mindLilac, fontSize: 19, fontWeight: FontWeight.w900)),
    ]),
  );
}
