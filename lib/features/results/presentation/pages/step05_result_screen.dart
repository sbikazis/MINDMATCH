import 'package:flutter/material.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/features/quiz/domain/models/step05_assessment_catalog.dart';

class Step05ResultScreen extends StatelessWidget {
  const Step05ResultScreen({super.key, required this.assessmentId, required this.answers, required this.questions});
  final String assessmentId;
  final List<int> answers;
  final List<QuizQuestion> questions;

  String _title(String language) {
    final ar = language == 'ar';
    final fr = language == 'fr';
    if (assessmentId == 'emotional_intelligence') return ar ? 'تقرير الذكاء العاطفي' : fr ? 'Rapport d’intelligence émotionnelle' : 'Emotional Intelligence Report';
    if (assessmentId == 'professional_interests') return ar ? 'تقرير الميول المهنية' : fr ? 'Rapport des intérêts professionnels' : 'Professional Interests Report';
    return ar ? 'تقرير الميول الفلسفية' : fr ? 'Rapport des tendances philosophiques' : 'Philosophy Reflection Report';
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final ar = language == 'ar';
    final fr = language == 'fr';
    final groups = <String, List<int>>{};
    for (var i = 0; i < questions.length && i < answers.length; i++) {
      groups.putIfAbsent(questions[i].category, () => []).add(answers[i]);
    }
    final labels = {
      'SELF_AWARENESS': ar ? 'الوعي بالذات' : fr ? 'Conscience de soi' : 'Self-awareness',
      'EMOTIONAL_REGULATION': ar ? 'تنظيم الانفعالات' : fr ? 'Régulation émotionnelle' : 'Emotional regulation',
      'EMPATHY': ar ? 'التعاطف وفهم الآخرين' : fr ? 'Empathie' : 'Empathy',
      'COMMUNICATION': ar ? 'التواصل' : fr ? 'Communication' : 'Communication',
      'RELATIONSHIPS': ar ? 'العلاقات والحدود' : fr ? 'Relations et limites' : 'Relationships & boundaries',
      'INVESTIGATIVE': ar ? 'الاستقصاء والتحليل' : fr ? 'Recherche et analyse' : 'Investigative interests',
      'CREATIVE': ar ? 'الإبداع والتصميم' : fr ? 'Créativité et conception' : 'Creative interests',
      'SOCIAL': ar ? 'المساعدة والتواصل' : fr ? 'Aide et relations' : 'Social interests',
      'ENTERPRISING': ar ? 'المبادرة والقيادة' : fr ? 'Initiative et leadership' : 'Enterprising interests',
      'ORGANIZING': ar ? 'التنظيم والتنفيذ' : fr ? 'Organisation et réalisation' : 'Organizing interests',
      'KNOWLEDGE': ar ? 'المعرفة والحقيقة' : fr ? 'Connaissance et vérité' : 'Knowledge & truth',
      'ETHICS': ar ? 'الأخلاق والقيم' : fr ? 'Éthique et valeurs' : 'Ethics & values',
      'MEANING': ar ? 'المعنى والغاية' : fr ? 'Sens et finalité' : 'Meaning & purpose',
      'SOCIETY': ar ? 'المجتمع والعدالة' : fr ? 'Société et justice' : 'Society & justice',
      'LIFE_PRACTICE': ar ? 'الحياة والتطبيق' : fr ? 'Vie et pratique' : 'Life in practice',
    };
    String insight(String key) {
      if (assessmentId == 'emotional_intelligence') {
        const tips = {
          'SELF_AWARENESS': 'Keep a short emotion-and-trigger journal; name the feeling before acting.',
          'EMOTIONAL_REGULATION': 'Practise a pause, slow breathing and choosing one manageable next step.',
          'EMPATHY': 'Ask an open question, listen without interrupting and reflect back what you heard.',
          'COMMUNICATION': 'Use clear “I” statements and check that your message was understood.',
          'RELATIONSHIPS': 'State boundaries kindly and agree on one practical repair after conflict.',
        };
        const arTips = {
          'SELF_AWARENESS': 'دوّن مشاعرك والمواقف المحفزة لها باختصار، وسمِّ الشعور قبل التصرف.',
          'EMOTIONAL_REGULATION': 'تدرّب على التوقف قليلاً والتنفس بهدوء واختيار خطوة واحدة قابلة للتنفيذ.',
          'EMPATHY': 'اطرح سؤالاً مفتوحاً، واستمع دون مقاطعة، ثم أعد صياغة ما فهمته.',
          'COMMUNICATION': 'استخدم عبارات واضحة تبدأ بـ«أنا»، وتأكد من أن رسالتك وصلت كما تقصد.',
          'RELATIONSHIPS': 'عبّر عن حدودك بلطف واتفق على خطوة عملية لإصلاح الخلاف.',
        };
        return ar ? arTips[key]! : tips[key]!;
      }
      if (assessmentId == 'professional_interests') {
        const tips = {
          'INVESTIGATIVE': 'Try a small research project: define a question, gather evidence and explain the result.',
          'CREATIVE': 'Build a tiny portfolio piece and iterate it using feedback.',
          'SOCIAL': 'Volunteer, tutor or contribute to a group activity to explore people-focused work.',
          'ENTERPRISING': 'Lead a small project with a clear goal, timeline and shared responsibilities.',
          'ORGANIZING': 'Plan and deliver a small event or workflow; track time, resources and outcomes.',
        };
        const arTips = {
          'INVESTIGATIVE': 'جرّب مشروع بحث صغيراً: حدّد سؤالاً، واجمع الأدلة، واشرح النتيجة.',
          'CREATIVE': 'أنجز عملاً إبداعياً صغيراً، ثم حسّنه بالاستفادة من الملاحظات.',
          'SOCIAL': 'استكشف الأعمال الموجهة للناس عبر التطوع أو التعليم أو نشاط جماعي.',
          'ENTERPRISING': 'قد مشروعاً صغيراً بهدف وموعد نهائي ومسؤوليات واضحة.',
          'ORGANIZING': 'نظّم فعالية أو سير عمل صغيراً وتابع الوقت والموارد والنتائج.',
        };
        return ar ? arTips[key]! : tips[key]!;
      }
      const tips = {
        'KNOWLEDGE': 'Compare sources, distinguish evidence from assumptions and stay willing to revise a belief.',
        'ETHICS': 'When facing a dilemma, compare duties, consequences, intentions and character.',
        'MEANING': 'Write down the values you want your choices to express, then test them in daily actions.',
        'SOCIETY': 'Consider who benefits, who carries the cost and whose voice is missing in a public decision.',
        'LIFE_PRACTICE': 'Turn reflection into one modest action and review what it teaches you.',
      };
      const arTips = {
        'KNOWLEDGE': 'قارن المصادر، وميّز الأدلة من الافتراضات، وابق مستعداً لمراجعة قناعاتك.',
        'ETHICS': 'عند المعضلات، قارن الواجبات والنتائج والنوايا والفضائل.',
        'MEANING': 'اكتب القيم التي تريد أن تعكسها اختياراتك، ثم اختبرها في أفعالك اليومية.',
        'SOCIETY': 'اسأل من يستفيد، ومن يتحمل التكلفة، وأي أصوات لم تُسمع في القرار.',
        'LIFE_PRACTICE': 'حوّل التأمل إلى فعل صغير، ثم راجع ما تعلمته منه.',
      };
      return ar ? arTips[key]! : tips[key]!;
    }
    double responseScore(List<int> values) => values.isEmpty
        ? 0
        : (values.reduce((a, b) => a + b) / (values.length * 3)).clamp(0.0, 1.0);
    return Scaffold(
      appBar: AppBar(title: Text(_title(language))),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Text(ar ? 'قراءة تأملية لإجاباتك' : fr ? 'Une lecture réflexive de tes réponses' : 'A reflective reading of your answers', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(ar ? 'هذه النتائج تصف ميولاً حالية وليست حكماً ثابتاً أو تشخيصاً.' : 'This report describes current tendencies, not a fixed label or diagnosis.'),
        const SizedBox(height: 18),
        for (final entry in groups.entries) ...[
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(labels[entry.key] ?? entry.key, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(ar
                ? 'مؤشر الاستجابة: ${(responseScore(entry.value) * 100).round()}٪'
                : fr
                    ? 'Tendance des réponses : ${(responseScore(entry.value) * 100).round()} %'
                    : 'Response tendency: ${(responseScore(entry.value) * 100).round()}%'),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: responseScore(entry.value),
                minHeight: 9,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 12),
            Text(insight(entry.key)),
          ]))),
        ],
        if (assessmentId == 'philosophy') ...[
          const SizedBox(height: 12),
          Text(ar ? 'خريطة التيارات الفلسفية ومفكريها' : 'Philosophical currents and thinkers', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(ar ? 'هذه مداخل للتعلم وليست نتيجة تصنيف نهائية؛ يمكن أن تتقاطع أفكارك مع أكثر من تيار.' : 'These are learning introductions, not a definitive classification; your views may overlap across traditions.'),
          for (final current in philosophyCurrents)
            Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ar ? current['ar']! : current['name']!, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 5),
              Text('${ar ? 'مفكرون: ' : 'Thinkers: '}${current['thinkers']}'),
              const SizedBox(height: 5),
              Text('${ar ? 'المبادئ: ' : 'Principles: '}${current['principles']}'),
            ]))),
        ],
        const SizedBox(height: 18),
        FilledButton(onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst), child: Text(ar ? 'العودة إلى الاختبارات' : fr ? 'Retour aux tests' : 'Back to assessments')),
      ]),
    );
  }
}
