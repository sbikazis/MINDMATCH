import 'package:flutter/material.dart';
import 'package:mindmatch/core/assessment/assessment_record.dart';
import 'package:mindmatch/core/assessment/local_assessment_repository.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/quiz/domain/models/career_interest_30.dart';

class CareerInterest30Screen extends StatefulWidget {
  const CareerInterest30Screen({super.key});
  @override
  State<CareerInterest30Screen> createState() => _CareerInterest30ScreenState();
}

class _CareerInterest30ScreenState extends State<CareerInterest30Screen> {
  final List<int> _answers = [];
  int _index = 0;

  String _pick(String en, String ar, String fr) {
    final language = Localizations.localeOf(context).languageCode;
    return language == 'ar' ? ar : language == 'fr' ? fr : en;
  }

  Future<void> _next() async {
    if (_answers.length <= _index) return;
    if (_index < careerInterest30Questions.length - 1) {
      setState(() => _index++);
      return;
    }
    final result = assessCareerInterests30(_answers);
    final completedAt = DateTime.now();
    await LocalAssessmentRepository.instance.save(AssessmentRecord(
      id: 'career30:\${completedAt.microsecondsSinceEpoch}',
      assessmentId: 'career_interest_30',
      completedAt: completedAt,
      questionIds: careerInterest30Questions.map((q) => q.id).toList(growable: false),
      answers: List<int>.unmodifiable(_answers),
      reportData: <String, Object?>{
        'dimensions': result.dimensionPercentages,
        'topThree': result.topThree,
      },
    ));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => CareerInterest30ReportScreen(answers: List<int>.unmodifiable(_answers)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final rtl = language == 'ar';
    final q = careerInterest30Questions[_index];
    final selected = _answers.length > _index ? _answers[_index] : -1;
    final progress = (_index + 1) / careerInterest30Questions.length;
    final dimension = careerInterestDimensions.firstWhere((d) => d.id == q.dimension);
    final labels = [
      _pick('Not interested', 'غير مهتم', 'Pas intéressé'),
      _pick('A little interested', 'مهتم قليلاً', 'Un peu intéressé'),
      _pick('Interested', 'مهتم', 'Intéressé'),
      _pick('Very interested', 'مهتم جداً', 'Très intéressé'),
    ];
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: mindBackground,
        appBar: AppBar(
          backgroundColor: mindBackground,
          title: Text(_pick('CAREER EXPLORER', 'استكشاف الميول المهنية', 'EXPLORER LES MÉTIERS'),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: .8)),
          actions: [TextButton(onPressed: () => Navigator.of(context).maybePop(),
            child: Text(_pick('Exit', 'خروج', 'Quitter')))],
        ),
        body: SafeArea(child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(value: progress, minHeight: 8,
                  color: const Color(0xFFFFB86C), backgroundColor: mindSurfaceRaised))),
              const SizedBox(width: 12),
              Text('\${_index + 1}/30', style: const TextStyle(color: Color(0xFFFFC58A), fontWeight: FontWeight.w900)),
            ]),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(colors: [Color(0xFF493321), Color(0xFF241B1A)]),
                border: Border.all(color: const Color(0xFFFFC58A).withOpacity(.35)),
              ),
              child: Row(children: [
                Container(width: 42, height: 42,
                  decoration: BoxDecoration(color: const Color(0xFFFFC58A).withOpacity(.15), borderRadius: BorderRadius.circular(13)),
                  child: const Icon(Icons.explore_rounded, color: Color(0xFFFFC58A))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(language == 'ar' ? dimension.titleAr : language == 'fr' ? dimension.titleFr : dimension.title,
                    style: const TextStyle(color: Color(0xFFFFD6A8), fontSize: 12, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(_pick('Interest area', 'مجال اهتمام', 'Domaine d’intérêt'),
                    style: const TextStyle(color: mindMuted, fontSize: 10)),
                ])),
                Text(dimension.code, style: const TextStyle(color: Color(0xFFFFC58A), fontSize: 20, fontWeight: FontWeight.w900)),
              ]),
            ),
            const SizedBox(height: 24),
            Text(q.localized(language), style: const TextStyle(fontSize: 25, height: 1.35, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text(_pick('Choose how much this activity interests you. Think about curiosity, not current ability.',
              'اختر مدى اهتمامك بهذا النشاط. فكّر في فضولك تجاهه، لا في مهارتك الحالية.',
              'Indique à quel point cette activité t’intéresse. Pense à ta curiosité, pas à ton niveau actuel.'),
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
                      color: active ? const Color(0xFF493321) : mindSurface,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: active ? const Color(0xFFFFC58A) : mindBorder, width: active ? 1.7 : 1),
                    ),
                    child: Row(children: [
                      Icon(active ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: active ? const Color(0xFFFFC58A) : mindMuted),
                      const SizedBox(width: 13),
                      Expanded(child: Text(labels[index],
                        style: TextStyle(fontWeight: active ? FontWeight.w800 : FontWeight.w600))),
                    ]),
                  ),
                );
              },
            )),
            SizedBox(width: double.infinity, height: 55, child: FilledButton(
              onPressed: selected < 0 ? null : _next,
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFFC58A), foregroundColor: const Color(0xFF24170E)),
              child: Text(_index == 29 ? _pick('EXPLORE MY RESULTS', 'اكتشف نتائجي', 'VOIR MES RÉSULTATS')
                : _pick('CONTINUE', 'متابعة', 'CONTINUER'),
                style: const TextStyle(fontWeight: FontWeight.w900)),
            )),
          ]),
        )),
      ),
    );
  }
}

class CareerInterest30ReportScreen extends StatelessWidget {
  const CareerInterest30ReportScreen({super.key, required this.answers});
  final List<int> answers;

  String _pick(BuildContext context, String en, String ar, String fr) {
    final language = Localizations.localeOf(context).languageCode;
    return language == 'ar' ? ar : language == 'fr' ? fr : en;
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final rtl = language == 'ar';
    final result = assessCareerInterests30(answers);
    String title(CareerInterestDimension d) => language == 'ar' ? d.titleAr : language == 'fr' ? d.titleFr : d.title;
    String description(CareerInterestDimension d) => language == 'ar' ? d.descriptionAr : language == 'fr' ? d.descriptionFr : d.description;
    List<String> fields(CareerInterestDimension d) => language == 'ar' ? d.fieldsAr : language == 'fr' ? d.fieldsFr : d.fields;
    List<String> roles(CareerInterestDimension d) => language == 'ar' ? d.rolesAr : language == 'fr' ? d.rolesFr : d.roles;
    List<String> learning(CareerInterestDimension d) => language == 'ar' ? d.learningAr : language == 'fr' ? d.learningFr : d.learning;
    List<String> explore(CareerInterestDimension d) => language == 'ar' ? d.exploreAr : language == 'fr' ? d.exploreFr : d.explore;
    final top = result.topThree.map((id) => careerInterestDimensions.firstWhere((d) => d.id == id)).toList();
    final palette = [const Color(0xFFFFC58A), const Color(0xFFB99AFF), const Color(0xFF85D8CE)];
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: mindBackground,
        appBar: AppBar(backgroundColor: mindBackground,
          title: Text(_pick(context, 'YOUR CAREER INTERESTS', 'خريطة ميولك المهنية', 'TES INTÉRÊTS PROFESSIONNELS'),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900))),
        body: SafeArea(child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Color(0xFF654322), Color(0xFF2C211C), Color(0xFF19151F)]),
                border: Border.all(color: const Color(0xFFFFC58A).withOpacity(.4)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.explore_rounded, color: Color(0xFFFFC58A), size: 34),
                const SizedBox(height: 13),
                Text(_pick(context, 'YOUR INTEREST MAP', 'خريطة اهتماماتك', 'TA CARTE D’INTÉRÊTS'),
                  style: const TextStyle(color: Color(0xFFFFD6A8), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                const SizedBox(height: 8),
                Text(_pick(context, 'Three directions to explore', 'ثلاثة اتجاهات للاستكشاف', 'Trois pistes à explorer'),
                  style: const TextStyle(fontSize: 25, height: 1.2, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Text(_pick(context, 'Your strongest interest areas are starting points, not job assignments. A mix of interests can be valuable.',
                  'مجالات اهتمامك الأبرز هي نقاط بداية وليست وظائف مفروضة عليك. وقد يكون الجمع بين اهتمامات مختلفة ميزة.',
                  'Tes domaines d’intérêt dominants sont des points de départ, pas des métiers imposés. La combinaison de plusieurs intérêts peut être précieuse.'),
                  style: const TextStyle(color: Colors.white70, height: 1.5)),
              ]),
            ),
            const SizedBox(height: 25),
            Text(_pick(context, 'YOUR SIX INTEREST AREAS', 'مجالات اهتمامك الستة', 'TES SIX DOMAINES'),
              style: const TextStyle(color: Color(0xFFFFC58A), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: .8)),
            const SizedBox(height: 15),
            ...result.rankedDimensions.map((entry) {
              final d = careerInterestDimensions.firstWhere((item) => item.id == entry.key);
              final rank = result.rankedDimensions.indexOf(entry);
              final color = palette[rank.clamp(0, 2)];
              return Padding(padding: const EdgeInsets.only(bottom: 15), child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(title(d), style: const TextStyle(fontWeight: FontWeight.w800))),
                    Text('\${entry.value}%', style: TextStyle(color: color, fontWeight: FontWeight.w900)),
                  ]),
                  const SizedBox(height: 7),
                  ClipRRect(borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(value: entry.value / 100, minHeight: 9,
                      color: color, backgroundColor: mindSurfaceRaised)),
                ],
              ));
            }),
            const SizedBox(height: 12),
            Text(_pick(context, 'YOUR TOP THREE DIRECTIONS', 'أبرز ثلاثة اتجاهات لديك', 'TES TROIS PISTES PRINCIPALES'),
              style: const TextStyle(color: Color(0xFFFFC58A), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: .8)),
            const SizedBox(height: 13),
            ...List.generate(top.length, (index) {
              final d = top[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: palette[index].withOpacity(.35))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(width: 34, height: 34, alignment: Alignment.center,
                      decoration: BoxDecoration(color: palette[index].withOpacity(.15), borderRadius: BorderRadius.circular(11)),
                      child: Text(d.code, style: TextStyle(color: palette[index], fontWeight: FontWeight.w900))),
                    const SizedBox(width: 10),
                    Expanded(child: Text(title(d), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
                    Text('\${result.dimensionPercentages[d.id]}%', style: TextStyle(color: palette[index], fontWeight: FontWeight.w900)),
                  ]),
                  const SizedBox(height: 10),
                  Text(description(d), style: const TextStyle(color: mindMuted, height: 1.5, fontSize: 12)),
                  const SizedBox(height: 13),
                  Text(_pick(context, 'FIELDS TO EXPLORE', 'مجالات للاستكشاف', 'DOMAINES À EXPLORER'),
                    style: TextStyle(color: palette[index], fontSize: 10, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 7),
                  Wrap(spacing: 7, runSpacing: 7, children: fields(d).map((field) => Chip(
                    label: Text(field, style: const TextStyle(fontSize: 10)),
                    backgroundColor: mindSurfaceRaised, side: BorderSide(color: palette[index].withOpacity(.2)),
                  )).toList()),
                  const SizedBox(height: 12),
                  Text(_pick(context, 'EXAMPLE ROLES', 'أمثلة على أدوار مهنية', 'EXEMPLES DE RÔLES'),
                    style: TextStyle(color: palette[index], fontSize: 10, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 7),
                  ...roles(d).map((role) => Padding(padding: const EdgeInsets.only(bottom: 5),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.arrow_forward_rounded, size: 13, color: palette[index]),
                      const SizedBox(width: 7),
                      Expanded(child: Text(role, style: const TextStyle(fontSize: 11, height: 1.4))),
                    ]))),
                  const SizedBox(height: 12),
                  Text(_pick(context, 'LEARNING STARTERS', 'بدايات لمسار التعلم', 'POUR COMMENCER À APPRENDRE'),
                    style: TextStyle(color: palette[index], fontSize: 10, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 7),
                  ...learning(d).map((item) => _CareerBullet(text: item)),
                  const SizedBox(height: 12),
                  Text(_pick(context, 'TRY THIS NEXT', 'جرّب هذه الخطوة', 'À ESSAYER ENSUITE'),
                    style: TextStyle(color: palette[index], fontSize: 10, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 7),
                  ...explore(d).map((item) => _CareerBullet(text: item)),
                ]),
              );
            }),
            const SizedBox(height: 8),
            Text(_pick(context,
              'This questionnaire is inspired by the six broad RIASEC interest areas. It is an educational reflection tool, not a validated career test. It does not measure ability, predict success or choose a profession for you. Explore options, check local study requirements and talk with trusted teachers or career advisers.',
              'يستلهم هذا الاستبيان مجالات الاهتمام الستة المعروفة بنموذج RIASEC. وهو أداة تعليمية للتأمل، وليس اختباراً مهنياً معتمداً. لا يقيس القدرة ولا يتنبأ بالنجاح ولا يختار مهنة نيابة عنك. استكشف الخيارات وتحقق من شروط الدراسة المحلية وتحدث مع مدرسين موثوقين أو مستشار مهني.',
              'Ce questionnaire s’inspire des six domaines d’intérêt RIASEC. C’est un outil éducatif de réflexion, pas un test d’orientation validé. Il ne mesure pas les capacités, ne prédit pas la réussite et ne choisit pas un métier à ta place. Explore les options, vérifie les conditions locales d’études et échange avec des enseignants ou conseillers de confiance.'),
              style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.55)),
            const SizedBox(height: 22),
            SizedBox(height: 52, child: FilledButton(
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFFC58A), foregroundColor: const Color(0xFF24170E)),
              child: Text(_pick(context, 'BACK TO HOME', 'العودة للرئيسية', 'RETOUR À L’ACCUEIL'),
                style: const TextStyle(fontWeight: FontWeight.w900)),
            )),
          ],
        )),
      ),
    );
  }
}

class _CareerBullet extends StatelessWidget {
  const _CareerBullet({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.check_rounded, color: Color(0xFFFFC58A), size: 15),
      const SizedBox(width: 7),
      Expanded(child: Text(text, style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45))),
    ]),
  );
}
