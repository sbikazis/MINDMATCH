import 'package:flutter/material.dart';
import 'package:mindmatch/core/assessment/assessment_record.dart';
import 'package:mindmatch/core/assessment/local_assessment_repository.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/quiz/domain/models/emotional_intelligence_30.dart';

class EmotionalIntelligence30Screen extends StatefulWidget {
  const EmotionalIntelligence30Screen({super.key});
  @override
  State<EmotionalIntelligence30Screen> createState() => _EmotionalIntelligence30ScreenState();
}

class _EmotionalIntelligence30ScreenState extends State<EmotionalIntelligence30Screen> {
  final List<int> _answers = [];
  int _index = 0;

  String _pick(String en, String ar, String fr) {
    final language = Localizations.localeOf(context).languageCode;
    return language == 'ar' ? ar : language == 'fr' ? fr : en;
  }

  Future<void> _next() async {
    if (_answers.length <= _index) return;
    if (_index < emotionalIntelligence30Questions.length - 1) {
      setState(() => _index++);
      return;
    }
    final result = assessEmotionalIntelligence30(_answers);
    final completedAt = DateTime.now();
    await LocalAssessmentRepository.instance.save(AssessmentRecord(
      id: 'emotional30:\${completedAt.microsecondsSinceEpoch}',
      assessmentId: 'emotional30',
      completedAt: completedAt,
      questionIds: emotionalIntelligence30Questions.map((q) => q.id).toList(growable: false),
      answers: List<int>.unmodifiable(_answers),
      reportData: <String, Object?>{'overall': result.overall, 'dimensions': result.dimensionPercentages},
    ));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => EmotionalIntelligence30ReportScreen(answers: List<int>.unmodifiable(_answers)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final q = emotionalIntelligence30Questions[_index];
    final selected = _answers.length > _index ? _answers[_index] : -1;
    final progress = (_index + 1) / emotionalIntelligence30Questions.length;
    final labels = [
      _pick('Rarely like me', 'نادراً ما ينطبق عليّ', 'Me correspond rarement'),
      _pick('Sometimes like me', 'ينطبق عليّ أحياناً', 'Me correspond parfois'),
      _pick('Often like me', 'ينطبق عليّ غالباً', 'Me correspond souvent'),
      _pick('Almost always like me', 'ينطبق عليّ تقريباً دائماً', 'Me correspond presque toujours'),
    ];
    final dimension = emotionalDimensions.firstWhere((d) => d.id == q.dimension);
    return Scaffold(
      appBar: AppBar(
        title: Text(_pick('Emotional Intelligence', 'الذكاء العاطفي', 'Intelligence émotionnelle')),
        actions: [TextButton(onPressed: () => Navigator.of(context).maybePop(), child: Text(_pick('Exit', 'خروج', 'Quitter')))],
      ),
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 8, color: mindPurple, backgroundColor: mindSurfaceRaised))),
            const SizedBox(width: 12),
            Text('\${_index + 1}/30', style: const TextStyle(fontWeight: FontWeight.w800, color: mindLilac)),
          ]),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(color: mindPurple.withOpacity(.14), borderRadius: BorderRadius.circular(30), border: Border.all(color: mindPurple.withOpacity(.35))),
            child: Text(language == 'ar' ? dimension.titleAr : language == 'fr' ? dimension.titleFr : dimension.title,
              style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 20),
          Text(q.localized(language), style: const TextStyle(fontSize: 25, height: 1.35, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text(_pick('Think about what is usually true for you, not just one unusual day.',
            'فكر فيما ينطبق عليك عادةً، لا في يوم استثنائي واحد.',
            'Pense à ce qui est généralement vrai pour toi, pas à une journée inhabituelle.'),
            style: const TextStyle(color: mindMuted, height: 1.5)),
          const SizedBox(height: 22),
          Expanded(child: ListView.separated(
            itemCount: labels.length,
            separatorBuilder: (_, __) => const SizedBox(height: 11),
            itemBuilder: (context, index) {
              final active = selected == index;
              return InkWell(
                borderRadius: BorderRadius.circular(17),
                onTap: () => setState(() {
                  if (_answers.length > _index) {
                    _answers[_index] = index;
                  } else {
                    _answers.add(index);
                  }
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  decoration: BoxDecoration(
                    color: active ? mindPurple.withOpacity(.17) : mindSurface,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: active ? mindPurple : mindBorder, width: active ? 1.7 : 1),
                  ),
                  child: Row(children: [
                    Icon(active ? Icons.radio_button_checked : Icons.radio_button_off, color: active ? mindLilac : mindMuted),
                    const SizedBox(width: 13),
                    Expanded(child: Text(labels[index], style: TextStyle(fontWeight: active ? FontWeight.w800 : FontWeight.w600, height: 1.3))),
                  ]),
                ),
              );
            },
          )),
          SizedBox(width: double.infinity, height: 55, child: FilledButton(
            onPressed: selected < 0 ? null : _next,
            style: FilledButton.styleFrom(backgroundColor: mindPurple, foregroundColor: Colors.white),
            child: Text(_index == 29 ? _pick('VIEW MY REPORT', 'اعرض تقريري', 'VOIR MON RAPPORT') : _pick('CONTINUE', 'متابعة', 'CONTINUER'),
              style: const TextStyle(fontWeight: FontWeight.w900)),
          )),
        ]),
      )),
    );
  }
}

class EmotionalIntelligence30ReportScreen extends StatelessWidget {
  const EmotionalIntelligence30ReportScreen({super.key, required this.answers});
  final List<int> answers;

  String _pick(BuildContext context, String en, String ar, String fr) {
    final language = Localizations.localeOf(context).languageCode;
    return language == 'ar' ? ar : language == 'fr' ? fr : en;
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final result = assessEmotionalIntelligence30(answers);
    final strongest = emotionalDimensions.firstWhere((d) => d.id == result.strongestDimension);
    final growth = emotionalDimensions.firstWhere((d) => d.id == result.growthDimension);
    String title(EmotionalDimension d) => language == 'ar' ? d.titleAr : language == 'fr' ? d.titleFr : d.title;
    String description(EmotionalDimension d) => language == 'ar' ? d.descriptionAr : language == 'fr' ? d.descriptionFr : d.description;
    String strength(EmotionalDimension d) => language == 'ar' ? d.strengthAr : language == 'fr' ? d.strengthFr : d.strength;
    String growthText(EmotionalDimension d) => language == 'ar' ? d.growthAr : language == 'fr' ? d.growthFr : d.growth;
    String recommendation(EmotionalDimension d) => language == 'ar' ? d.recommendationAr : language == 'fr' ? d.recommendationFr : d.recommendation;
    return Scaffold(
      appBar: AppBar(title: Text(_pick(context, 'Your emotional insight', 'بصيرتك العاطفية', 'Ton aperçu émotionnel'))),
      body: SafeArea(child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF49305F), Color(0xFF211B31)]),
              border: Border.all(color: const Color(0xFF8E6CC1).withOpacity(.45)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_pick(context, 'YOUR REFLECTION SNAPSHOT', 'ملخص تأملك', 'TON APERÇU'), style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
              const SizedBox(height: 12),
              Text('\${result.overall}%', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900)),
              const SizedBox(height: 5),
              Text(_pick(context, 'An average across four skill areas — not a grade or diagnosis.',
                'متوسط لأربعة مجالات مهارية، وليس درجة نجاح أو تشخيصاً.',
                'Une moyenne de quatre domaines — ni une note ni un diagnostic.'),
                style: const TextStyle(color: Colors.white70, height: 1.5)),
            ]),
          ),
          const SizedBox(height: 26),
          Text(_pick(context, 'YOUR FOUR DIMENSIONS', 'أبعادك الأربعة', 'TES QUATRE DIMENSIONS'), style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: .8)),
          const SizedBox(height: 14),
          ...emotionalDimensions.map((dimension) {
            final score = result.dimensionPercentages[dimension.id]!;
            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Expanded(child: Text(title(dimension), style: const TextStyle(fontWeight: FontWeight.w800))), Text('$score%', style: const TextStyle(color: mindLilac, fontWeight: FontWeight.w900))]),
                const SizedBox(height: 5),
                Text(description(dimension), style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.4)),
                const SizedBox(height: 9),
                ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: score / 100, minHeight: 9, color: mindPurple, backgroundColor: mindSurfaceRaised)),
              ]),
            );
          }),
          const SizedBox(height: 8),
          _InsightCard(
            title: _pick(context, 'A strength to build on', 'نقطة قوة يمكنك البناء عليها', 'Une force à développer'),
            heading: title(strongest),
            body: strength(strongest),
            icon: Icons.auto_awesome_rounded,
          ),
          const SizedBox(height: 12),
          _InsightCard(
            title: _pick(context, 'A skill to practise', 'مهارة يمكنك التدرب عليها', 'Une compétence à pratiquer'),
            heading: title(growth),
            body: growthText(growth),
            icon: Icons.spa_rounded,
          ),
          const SizedBox(height: 22),
          Text(_pick(context, 'SMALL PRACTICAL STEPS', 'خطوات عملية صغيرة', 'PETITS PAS CONCRETS'), style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: .8)),
          const SizedBox(height: 12),
          ...emotionalDimensions.map((dimension) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(17), border: Border.all(color: mindBorder)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title(dimension), style: const TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 7),
              Text(recommendation(dimension), style: const TextStyle(color: mindMuted, height: 1.5, fontSize: 12)),
            ]),
          )),
          const SizedBox(height: 14),
          Text(_pick(context,
            'This original questionnaire is for self-reflection and skill-building. It is not a clinically validated measure, and scores can change with context and experience.',
            'هذا الاستبيان الأصلي مخصص للتأمل الذاتي وتطوير المهارات. لم يتم التحقق منه سريرياً، وقد تتغير النتائج باختلاف الظروف والتجارب.',
            'Ce questionnaire original sert à la réflexion personnelle et au développement des compétences. Il n’est pas validé cliniquement et les résultats peuvent varier selon le contexte et l’expérience.'),
            style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5)),
          const SizedBox(height: 22),
          SizedBox(height: 52, child: FilledButton(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            style: FilledButton.styleFrom(backgroundColor: mindPurple, foregroundColor: Colors.white),
            child: Text(_pick(context, 'BACK TO HOME', 'العودة للرئيسية', 'RETOUR À L’ACCUEIL'), style: const TextStyle(fontWeight: FontWeight.w900)),
          )),
        ],
      )),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.title, required this.heading, required this.body, required this.icon});
  final String title, heading, body;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(19), border: Border.all(color: mindBorder)),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: mindLilac, size: 22),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: mindMuted, fontSize: 10, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text(heading, style: const TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(body, style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.5)),
      ])),
    ]),
  );
}
