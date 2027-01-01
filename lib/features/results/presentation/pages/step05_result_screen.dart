import 'package:flutter/material.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/features/assessment/domain/step05_assessment_scoring.dart';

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
    const labelsEn = {
      'SELF_AWARENESS': 'Self-awareness', 'EMOTIONAL_REGULATION': 'Emotional regulation',
      'EMPATHY': 'Empathy', 'COMMUNICATION': 'Communication', 'RELATIONSHIPS': 'Relationships & boundaries',
      'INVESTIGATIVE': 'Investigative interests', 'CREATIVE': 'Creative interests',
      'SOCIAL': 'Social interests', 'ENTERPRISING': 'Enterprising interests', 'ORGANIZING': 'Organizing interests',
      'KNOWLEDGE': 'Knowledge & truth', 'ETHICS': 'Ethics & values', 'MEANING': 'Meaning & purpose',
      'SOCIETY': 'Society & justice', 'LIFE_PRACTICE': 'Life in practice',
    };
    const labelsAr = {
      'SELF_AWARENESS': 'الوعي بالذات', 'EMOTIONAL_REGULATION': 'تنظيم الانفعالات',
      'EMPATHY': 'التعاطف وفهم الآخرين', 'COMMUNICATION': 'التواصل', 'RELATIONSHIPS': 'العلاقات والحدود',
      'INVESTIGATIVE': 'الاستقصاء والتحليل', 'CREATIVE': 'الإبداع والتصميم',
      'SOCIAL': 'المساعدة والتواصل', 'ENTERPRISING': 'المبادرة والقيادة', 'ORGANIZING': 'التنظيم والتنفيذ',
      'KNOWLEDGE': 'المعرفة والحقيقة', 'ETHICS': 'الأخلاق والقيم', 'MEANING': 'المعنى والغاية',
      'SOCIETY': 'المجتمع والعدالة', 'LIFE_PRACTICE': 'الحياة والتطبيق',
    };
    const labelsFr = {
      'SELF_AWARENESS': 'Conscience de soi', 'EMOTIONAL_REGULATION': 'Régulation émotionnelle',
      'EMPATHY': 'Empathie et compréhension', 'COMMUNICATION': 'Communication',
      'RELATIONSHIPS': 'Relations et limites', 'INVESTIGATIVE': 'Recherche et analyse',
      'CREATIVE': 'Créativité et conception', 'SOCIAL': 'Aide et relations',
      'ENTERPRISING': 'Initiative et leadership', 'ORGANIZING': 'Organisation et réalisation',
      'KNOWLEDGE': 'Connaissance et vérité', 'ETHICS': 'Éthique et valeurs',
      'MEANING': 'Sens et finalité', 'SOCIETY': 'Société et justice',
      'LIFE_PRACTICE': 'Vie et mise en pratique',
    };
    final labels = ar ? labelsAr : fr ? labelsFr : labelsEn;

    const tipsEn = {
      'SELF_AWARENESS': 'Keep a short emotion-and-trigger journal; name the feeling before acting.',
      'EMOTIONAL_REGULATION': 'Practise a pause, slow breathing and choosing one manageable next step.',
      'EMPATHY': 'Ask an open question, listen without interrupting and reflect back what you heard.',
      'COMMUNICATION': 'Use clear “I” statements and check that your message was understood.',
      'RELATIONSHIPS': 'State boundaries kindly and agree on one practical repair after conflict.',
      'INVESTIGATIVE': 'Try a small research project: define a question, gather evidence and explain the result.',
      'CREATIVE': 'Build a tiny portfolio piece and improve it using feedback.',
      'SOCIAL': 'Explore people-focused activities through volunteering, tutoring or group projects.',
      'ENTERPRISING': 'Lead a small project with a clear goal, timeline and shared responsibilities.',
      'ORGANIZING': 'Plan and deliver a small event or workflow; track time, resources and outcomes.',
      'KNOWLEDGE': 'Compare sources, distinguish evidence from assumptions and stay willing to revise a belief.',
      'ETHICS': 'When facing a dilemma, compare duties, consequences, intentions and character.',
      'MEANING': 'Write down the values you want your choices to express, then test them in daily actions.',
      'SOCIETY': 'Consider who benefits, who carries the cost and whose voice is missing in a public decision.',
      'LIFE_PRACTICE': 'Turn reflection into one modest action and review what it teaches you.',
    };
    const tipsAr = {
      'SELF_AWARENESS': 'دوّن مشاعرك والمواقف المحفزة لها باختصار، وسمِّ الشعور قبل التصرف.',
      'EMOTIONAL_REGULATION': 'تدرّب على التوقف قليلاً والتنفس بهدوء واختيار خطوة واحدة قابلة للتنفيذ.',
      'EMPATHY': 'اطرح سؤالاً مفتوحاً، واستمع دون مقاطعة، ثم أعد صياغة ما فهمته.',
      'COMMUNICATION': 'استخدم عبارات واضحة تبدأ بـ«أنا»، وتأكد من أن رسالتك وصلت كما تقصد.',
      'RELATIONSHIPS': 'عبّر عن حدودك بلطف واتفق على خطوة عملية لإصلاح الخلاف.',
      'INVESTIGATIVE': 'جرّب مشروع بحث صغيراً: حدّد سؤالاً، واجمع الأدلة، واشرح النتيجة.',
      'CREATIVE': 'أنجز عملاً إبداعياً صغيراً، ثم حسّنه بالاستفادة من الملاحظات.',
      'SOCIAL': 'استكشف الأنشطة الموجهة للناس عبر التطوع أو التعليم أو مشروع جماعي.',
      'ENTERPRISING': 'قد مشروعاً صغيراً بهدف وموعد نهائي ومسؤوليات واضحة.',
      'ORGANIZING': 'نظّم فعالية أو سير عمل صغيراً وتابع الوقت والموارد والنتائج.',
      'KNOWLEDGE': 'قارن المصادر، وميّز الأدلة من الافتراضات، وابق مستعداً لمراجعة قناعاتك.',
      'ETHICS': 'عند المعضلات، قارن الواجبات والنتائج والنوايا والفضائل.',
      'MEANING': 'اكتب القيم التي تريد أن تعكسها اختياراتك، ثم اختبرها في أفعالك اليومية.',
      'SOCIETY': 'اسأل من يستفيد، ومن يتحمل التكلفة، وأي أصوات لم تُسمع في القرار.',
      'LIFE_PRACTICE': 'حوّل التأمل إلى فعل صغير، ثم راجع ما تعلمته منه.',
    };
    const tipsFr = {
      'SELF_AWARENESS': 'Note brièvement tes émotions et leurs déclencheurs ; nomme ce que tu ressens avant d’agir.',
      'EMOTIONAL_REGULATION': 'Prends une pause, respire lentement et choisis une prochaine étape réaliste.',
      'EMPATHY': 'Pose une question ouverte, écoute sans interrompre et reformule ce que tu as compris.',
      'COMMUNICATION': 'Exprime clairement ton point de vue et vérifie que ton message a été compris.',
      'RELATIONSHIPS': 'Exprime tes limites avec bienveillance et définis une étape concrète pour réparer un désaccord.',
      'INVESTIGATIVE': 'Mène une petite recherche : formule une question, rassemble des éléments et explique le résultat.',
      'CREATIVE': 'Réalise un petit projet créatif puis améliore-le grâce aux retours reçus.',
      'SOCIAL': 'Explore les activités tournées vers les autres par le bénévolat, le tutorat ou un projet collectif.',
      'ENTERPRISING': 'Anime un petit projet avec un objectif, un calendrier et des responsabilités partagées.',
      'ORGANIZING': 'Organise une petite activité et suis le temps, les ressources et les résultats.',
      'KNOWLEDGE': 'Compare les sources, distingue les preuves des suppositions et reste prêt à réviser une idée.',
      'ETHICS': 'Face à un dilemme, compare les devoirs, les conséquences, les intentions et le caractère.',
      'MEANING': 'Note les valeurs que tu souhaites exprimer par tes choix, puis mets-les à l’épreuve au quotidien.',
      'SOCIETY': 'Demande-toi qui bénéficie d’une décision, qui en supporte le coût et quelles voix manquent.',
      'LIFE_PRACTICE': 'Transforme ta réflexion en une petite action, puis observe ce qu’elle t’apprend.',
    };
    final tips = ar ? tipsAr : fr ? tipsFr : tipsEn;

    const currents = [
      ['stoicism', 'Stoicism', 'الرواقية', 'Stoïcisme', 'Zeno of Citium, Epictetus, Seneca, Marcus Aurelius', 'زينون الرواقي، إبكتيتوس، سينيكا، ماركوس أوريليوس', 'Zénon de Kition, Épictète, Sénèque, Marc Aurèle', 'Focus on what is within your control; practise virtue, clear judgment and steadiness.', 'التركيز على ما يقع ضمن سيطرتك، وممارسة الفضيلة والحكم الواضح والثبات.', 'Se concentrer sur ce qui dépend de soi, cultiver la vertu, le discernement et la constance.'],
      ['existentialism', 'Existentialism', 'الوجودية', 'Existentialisme', 'Søren Kierkegaard, Jean-Paul Sartre, Simone de Beauvoir', 'سورين كيركغارد، جان بول سارتر، سيمون دو بوفوار', 'Søren Kierkegaard, Jean-Paul Sartre, Simone de Beauvoir', 'Freedom, responsibility, choice and the creation of meaning.', 'الحرية والمسؤولية والاختيار وصناعة المعنى.', 'Liberté, responsabilité, choix et construction du sens.'],
      ['utilitarianism', 'Utilitarianism', 'النفعية', 'Utilitarisme', 'Jeremy Bentham, John Stuart Mill', 'جيريمي بنثام، جون ستيوارت ميل', 'Jeremy Bentham, John Stuart Mill', 'Evaluate actions by their consequences for overall well-being.', 'تقييم الأفعال وفق آثارها على الرفاه العام.', 'Évaluer les actes selon leurs conséquences sur le bien-être collectif.'],
      ['virtue_ethics', 'Virtue Ethics', 'أخلاق الفضيلة', 'Éthique de la vertu', 'Aristotle, Alasdair MacIntyre', 'أرسطو، ألاسدير ماكنتاير', 'Aristote, Alasdair MacIntyre', 'Cultivate character and practical wisdom; ask what a virtuous person would do.', 'تنمية الخُلُق والحكمة العملية والسؤال عما يفعله الشخص الفاضل.', 'Cultiver le caractère et la sagesse pratique ; se demander ce qu’une personne vertueuse ferait.'],
      ['rationalism', 'Rationalism', 'العقلانية', 'Rationalisme', 'René Descartes, Baruch Spinoza, Gottfried Leibniz', 'رينيه ديكارت، باروخ سبينوزا، غوتفريد لايبنتس', 'René Descartes, Baruch Spinoza, Gottfried Leibniz', 'Reason plays a central role in gaining and organizing knowledge.', 'يؤدي العقل دوراً مركزياً في اكتساب المعرفة وتنظيمها.', 'La raison joue un rôle central dans l’acquisition et l’organisation des connaissances.'],
      ['empiricism', 'Empiricism', 'التجريبية', 'Empirisme', 'John Locke, George Berkeley, David Hume', 'جون لوك، جورج بيركلي، ديفيد هيوم', 'John Locke, George Berkeley, David Hume', 'Experience and observation are central sources of knowledge.', 'التجربة والملاحظة مصدران أساسيان للمعرفة.', 'L’expérience et l’observation sont des sources essentielles de connaissance.'],
      ['pragmatism', 'Pragmatism', 'الذرائعية', 'Pragmatisme', 'Charles S. Peirce, William James, John Dewey', 'تشارلز بيرس، ويليام جيمس، جون ديوي', 'Charles S. Peirce, William James, John Dewey', 'Explore ideas through their practical implications and consequences.', 'فهم الأفكار من خلال آثارها ونتائجها العملية.', 'Examiner les idées à travers leurs implications et conséquences pratiques.'],
      ['humanism', 'Humanism', 'الإنسانية', 'Humanisme', 'Erasmus, Pico della Mirandola and modern humanist thinkers', 'إيراسموس، بيكو ديلا ميراندولا ومفكرو الإنسانية المعاصرون', 'Érasme, Pic de la Mirandole et des penseurs humanistes modernes', 'Emphasize human dignity, agency, learning and shared responsibility.', 'التأكيد على كرامة الإنسان وقدرته على الفعل والتعلم والمسؤولية المشتركة.', 'Mettre en valeur la dignité humaine, la capacité d’agir, l’apprentissage et la responsabilité commune.'],
      ['confucianism', 'Confucianism', 'الكونفوشيوسية', 'Confucianisme', 'Confucius, Mencius, Xunzi', 'كونفوشيوس، منسيوس، شون تسي', 'Confucius, Mencius, Xunzi', 'Cultivate moral character, respect, learning and social harmony.', 'تنمية الأخلاق والاحترام والتعلم والانسجام الاجتماعي.', 'Cultiver le caractère moral, le respect, l’apprentissage et l’harmonie sociale.'],
      ['absurdism', 'Absurdism', 'العبثية', 'Absurdisme', 'Albert Camus', 'ألبير كامو', 'Albert Camus', 'Face the tension between the search for meaning and an uncertain universe with honesty and courage.', 'مواجهة التوتر بين البحث عن المعنى وعالم غير يقيني بصدق وشجاعة.', 'Affronter avec honnêteté et courage la tension entre la quête de sens et l’incertitude du monde.'],
    ];

    final scoring = scoreStep05Assessment(
      assessmentId: assessmentId,
      questions: questions,
      answers: answers,
    );
    return Scaffold(
      appBar: AppBar(title: Text(_title(language))),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Text(ar ? 'قراءة تأملية لإجاباتك' : fr ? 'Lecture réflexive de tes réponses' : 'A reflective reading of your answers', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(ar ? 'هذه النتائج تصف ميولاً حالية وليست حكماً ثابتاً أو تشخيصاً.' : fr ? 'Ces résultats décrivent des tendances actuelles, pas une étiquette fixe ni un diagnostic.' : 'This report describes current tendencies, not a fixed label or diagnosis.'),
        const SizedBox(height: 18),
        for (final entry in groups.entries) ...[
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(labels[entry.key] ?? entry.key, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(ar
                ? 'مؤشر الاستجابة: ${(scoring.dimensionScores[entry.key] ?? 0).round()}٪'
                : fr
                    ? 'Indicateur des réponses : ${(scoring.dimensionScores[entry.key] ?? 0).round()} %'
                    : 'Response tendency: ${(scoring.dimensionScores[entry.key] ?? 0).round()}%'),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (scoring.dimensionScores[entry.key] ?? 0) / 100,
                minHeight: 9,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 12),
            Text(tips[entry.key] ?? (ar ? 'راجع إجاباتك وفكر في مثال واقعي يوضح هذا الجانب.' : fr ? 'Reprends tes réponses et cherche un exemple concret qui illustre cette dimension.' : 'Review your answers and consider a real example that illustrates this dimension.')),
          ]))),
        ],
        if (assessmentId == 'philosophy') ...[
          const SizedBox(height: 12),
          Text(ar ? 'خريطة التيارات الفلسفية ومفكريها' : fr ? 'Courants philosophiques et penseurs' : 'Philosophical currents and thinkers', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(ar ? 'هذه مداخل للتعلم وليست نتيجة تصنيف نهائية؛ يمكن أن تتقاطع أفكارك مع أكثر من تيار.' : fr ? 'Ces repères sont des introductions, pas un classement définitif ; tes idées peuvent rejoindre plusieurs courants.' : 'These are learning introductions, not a definitive classification; your views may overlap across traditions.'),
          for (final current in currents)
            Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ar ? current[2] : fr ? current[3] : current[1], style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 5),
              Text('${ar ? 'المفكرون: ' : fr ? 'Penseurs : ' : 'Thinkers: '}${ar ? current[5] : fr ? current[6] : current[4]}'),
              const SizedBox(height: 5),
              Text('${ar ? 'المبادئ: ' : fr ? 'Principes : ' : 'Principles: '}${ar ? current[8] : fr ? current[9] : current[7]}'),
            ]))),
        ],
        const SizedBox(height: 18),
        FilledButton(onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst), child: Text(ar ? 'العودة إلى الاختبارات' : fr ? 'Retour aux tests' : 'Back to assessments')),
      ]),
    );
  }
}
