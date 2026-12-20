import 'dart:async';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/assessment/domain/assessment_engine.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_identity_profiles.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

class PersonalityResultScreen extends StatefulWidget {
  const PersonalityResultScreen({
    super.key,
    required this.assessmentId,
    required this.answers,
    required this.questions,
    this.saveToHistory = true,
  });

  final String assessmentId;
  final List<int> answers;
  final List<QuizQuestion> questions;
  final bool saveToHistory;

  @override
  State<PersonalityResultScreen> createState() => _PersonalityResultScreenState();
}

class _PersonalityResultScreenState extends State<PersonalityResultScreen>
    with SingleTickerProviderStateMixin {
  late final PersonalityAssessmentOutcome outcome;
  late final AssessmentResult assessmentReport;
  late final AnimationController _entrance;

  @override
  void initState() {
    super.initState();
    outcome = assessPersonalityLab(widget.assessmentId, widget.answers);
    assessmentReport = _buildAssessmentReport();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
    if (widget.saveToHistory) {
      unawaited(MindMatchHistory.instance.record(
        answers: widget.answers,
        questionIds: widget.questions.map((question) => question.id).toList(growable: false),
        assessmentId: widget.assessmentId,
        assessmentTitle: _assessmentTitle,
        overallScore: widget.assessmentId == 'personality' ? null : assessmentReport.overallScore,
        dimensionScores: {
          for (final dimension in assessmentReport.dimensions)
            dimension.key: dimension.score,
        },
        assessmentReport: assessmentReport.toJson(),
      ));
    }
  }

  String get _assessmentTitle => switch (widget.assessmentId) {
        'personality' => 'Personality Profile',
        'thinking' => 'Thinking Style',
        'emotional' => 'Emotional Reflection',
        'logic' => 'Logic Puzzles',
        'creative' => 'Creative Approach',
        'hobbies' => 'Hobbies Discovery',
        'reading' => 'Reading Discovery',
        _ => 'Assessment',
      };

  AssessmentResult _buildAssessmentReport() {
    final dimensionByQuestionId = <String, String>{};
    final scoresByQuestionId = <String, Map<int, double>>{};
    if (widget.assessmentId == 'personality') {
      const dimensionKeys = ['energy', 'information', 'decisions', 'structure'];
      const firstPoles = ['E', 'S', 'T', 'J'];
      for (var index = 0; index < widget.questions.length; index++) {
        final dimensionIndex = index ~/ 20;
        if (dimensionIndex >= dimensionKeys.length) continue;
        final key = dimensionKeys[dimensionIndex];
        dimensionByQuestionId[widget.questions[index].id] = key;
        final prefersFirstPole = outcome.dimensions[dimensionIndex].preferredCode == firstPoles[dimensionIndex];
        scoresByQuestionId[widget.questions[index].id] = {
          for (var option = 0; option < 4; option++)
            option: prefersFirstPole
                ? (3 - option) / 3 * 100
                : option / 3 * 100,
        };
      }
    } else if (widget.assessmentId == 'logic') {
      const correctById = {
        'l_sequence': 2,
        'l_deduction': 1,
        'l_math': 2,
        'l_order': 2,
        'l_letters': 1,
        'l_probability': 1,
        'l_machines': 0,
      };
      for (final question in widget.questions) {
        dimensionByQuestionId[question.id] = 'puzzle_accuracy';
        final correct = correctById[question.id];
        if (correct != null) {
          scoresByQuestionId[question.id] = {
            for (var option = 0; option < question.options.length; option++)
              option: option == correct ? 100 : 0,
          };
        }
      }
    } else {
      final expectedQuestions = widget.questions.length;
      if (expectedQuestions > 0) {
        for (final question in widget.questions) {
          dimensionByQuestionId[question.id] = widget.assessmentId;
          scoresByQuestionId[question.id] = {
            for (var option = 0; option < question.options.length; option++)
              option: question.options.length <= 1
                  ? 0
                  : option / (question.options.length - 1) * 100,
          };
        }
      }
    }
    return AssessmentEngine.evaluateLegacyChoices(
      assessmentId: widget.assessmentId,
      title: _assessmentTitle,
      questions: widget.questions,
      answers: widget.answers,
      dimensionByQuestionId: dimensionByQuestionId,
      optionScoresByQuestionId: scoresByQuestionId,
    );
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  String _t(String en, String ar, String fr, String language) =>
      language == 'ar' ? ar : language == 'fr' ? fr : en;

  Map<String, String> _dimension(PersonalityDimensionOutcome dimension, String language) {
    switch (dimension.key) {
      case 'energy':
        return {
          'title': _t('Social energy', 'الطاقة الاجتماعية', 'Énergie sociale', language),
          'first': _t('Extraversion', 'الانبساط', 'Extraversion', language),
          'second': _t('Introversion', 'الانطواء', 'Introversion', language),
          'detail': dimension.preferredCode == 'E'
              ? _t('You often gain momentum by exchanging ideas and experiences with people.', 'تستمد حماسك غالباً من تبادل الأفكار والتجارب مع الآخرين.', 'Les échanges et les expériences partagées te donnent souvent de l’élan.', language)
              : _t('You often think best with space to reflect and choose meaningful conversations.', 'تفكر بأفضل صورة عندما تملك مساحة للتأمل وتفضّل الحوارات ذات المعنى.', 'Tu réfléchis souvent mieux avec du recul et des conversations choisies.', language),
        };
      case 'information':
        return {
          'title': _t('How you notice the world', 'كيف تلاحظ العالم', 'Ta façon de percevoir', language),
          'first': _t('Concrete details', 'التفاصيل الواقعية', 'Détails concrets', language),
          'second': _t('Patterns & possibilities', 'الأنماط والاحتمالات', 'Motifs et possibilités', language),
          'detail': dimension.preferredCode == 'S'
              ? _t('You tend to trust what you can observe, verify and put into practice.', 'تميل إلى الثقة بما يمكنك ملاحظته والتحقق منه وتطبيقه.', 'Tu fais volontiers confiance à ce que tu peux observer, vérifier et appliquer.', language)
              : _t('You tend to connect ideas, spot patterns and imagine what could come next.', 'تميل إلى ربط الأفكار وملاحظة الأنماط وتخيّل ما يمكن أن يحدث لاحقاً.', 'Tu relies les idées, repères des motifs et imagines ce qui pourrait suivre.', language),
        };
      case 'decisions':
        return {
          'title': _t('How you make decisions', 'كيف تتخذ قراراتك', 'Ta façon de décider', language),
          'first': _t('Principles & logic', 'المبادئ والمنطق', 'Logique et principes', language),
          'second': _t('Values & impact', 'القيم والأثر', 'Valeurs et impact', language),
          'detail': dimension.preferredCode == 'T'
              ? _t('You often look for consistency, clear reasons and fair criteria.', 'تبحث غالباً عن الاتساق والأسباب الواضحة والمعايير العادلة.', 'Tu recherches souvent la cohérence, des raisons claires et des critères équitables.', language)
              : _t('You often weigh people’s needs, personal values and the human impact of a choice.', 'تراعي غالباً احتياجات الناس والقيم الشخصية والأثر الإنساني للقرار.', 'Tu prends souvent en compte les besoins, les valeurs et l’impact humain d’un choix.', language),
        };
      default:
        return {
          'title': _t('Your approach to plans', 'أسلوبك مع الخطط', 'Ton rapport aux plans', language),
          'first': _t('Structure', 'التنظيم', 'Structure', language),
          'second': _t('Flexibility', 'المرونة', 'Flexibilité', language),
          'detail': dimension.preferredCode == 'J'
              ? _t('You often feel comfortable when priorities and next steps are clear.', 'تشعر غالباً بالراحة عندما تكون الأولويات والخطوات التالية واضحة.', 'Tu te sens souvent à l’aise lorsque les priorités et les étapes sont claires.', language)
              : _t('You often prefer room to adapt, explore and respond as things unfold.', 'تفضّل غالباً ترك مساحة للتكيف والاستكشاف والتفاعل مع المستجدات.', 'Tu préfères souvent garder de la marge pour t’adapter et explorer.', language),
        };
    }
  }

  String _trait(String letter, String language) {
    const en = {
      'E': 'You bring energy through connection and shared momentum.',
      'I': 'You bring depth through reflection and focused attention.',
      'S': 'You make ideas tangible through observation and practical detail.',
      'N': 'You open new directions by connecting patterns and possibilities.',
      'T': 'You help clarify choices with consistency and reason.',
      'F': 'You notice the human side of choices and what matters to people.',
      'J': 'You create momentum by turning intentions into clear next steps.',
      'P': 'You stay responsive and make room for unexpected opportunities.',
    };
    const ar = {
      'E': 'تضيف طاقة للمواقف من خلال التواصل والعمل المشترك.',
      'I': 'تضيف عمقاً من خلال التأمل والتركيز والانتباه للتفاصيل.',
      'S': 'تحوّل الأفكار إلى خطوات واقعية عبر الملاحظة والتفاصيل العملية.',
      'N': 'تفتح مسارات جديدة عبر ربط الأنماط والاحتمالات.',
      'T': 'تساعد على توضيح الخيارات بالمنطق والاتساق.',
      'F': 'تلاحظ الجانب الإنساني للقرارات وما يهم الناس.',
      'J': 'تحوّل النوايا إلى خطوات واضحة وتساعد على التقدم.',
      'P': 'تتفاعل بمرونة وتترك مجالاً للفرص غير المتوقعة.',
    };
    const fr = {
      'E': 'Tu apportes de l’énergie grâce aux échanges et à l’élan collectif.',
      'I': 'Tu apportes de la profondeur par la réflexion et l’attention.',
      'S': 'Tu rends les idées concrètes grâce à l’observation et aux détails.',
      'N': 'Tu ouvres de nouvelles pistes en reliant motifs et possibilités.',
      'T': 'Tu clarifies les choix grâce à la cohérence et au raisonnement.',
      'F': 'Tu remarques la dimension humaine des choix et ce qui compte pour chacun.',
      'J': 'Tu transformes les intentions en étapes claires.',
      'P': 'Tu restes réactif et laisses de la place aux possibilités inattendues.',
    };
    return (language == 'ar' ? ar : language == 'fr' ? fr : en)[letter]!;
  }

  String _growth(String letter, String language) {
    const en = {
      'E': 'Make a little quiet space before committing to every new idea.',
      'I': 'Let people hear your thinking before you have perfected it.',
      'S': 'Leave room for possibilities that are not obvious yet.',
      'N': 'Turn promising ideas into one small, testable next step.',
      'T': 'Check how a technically sound choice may affect the people involved.',
      'F': 'Give your own needs the same consideration you give others.',
      'J': 'Keep a little flexibility when new information appears.',
      'P': 'Use a simple priority to keep exciting options from becoming overload.',
    };
    const ar = {
      'E': 'اترك لنفسك وقتاً هادئاً قبل الالتزام بكل فكرة جديدة.',
      'I': 'شارك الآخرين طريقة تفكيرك حتى قبل أن تصبح الفكرة مثالية.',
      'S': 'اترك مساحة لاحتمالات لم تتضح بعد.',
      'N': 'حوّل الأفكار الواعدة إلى خطوة صغيرة قابلة للتجربة.',
      'T': 'فكّر في أثر القرار المنطقي على الأشخاص المعنيين أيضاً.',
      'F': 'امنح احتياجاتك الاهتمام نفسه الذي تمنحه للآخرين.',
      'J': 'اترك هامشاً للمرونة عندما تظهر معلومات جديدة.',
      'P': 'اختر أولوية بسيطة حتى لا تتحول الخيارات الممتعة إلى تشتت.',
    };
    const fr = {
      'E': 'Garde un moment de calme avant de dire oui à chaque nouvelle idée.',
      'I': 'Partage ta réflexion avant même de l’avoir parfaitement formulée.',
      'S': 'Laisse une place aux possibilités qui ne sont pas encore évidentes.',
      'N': 'Transforme une idée prometteuse en petite étape à tester.',
      'T': 'Pense aussi à l’effet humain d’une décision pourtant logique.',
      'F': 'Accorde à tes propres besoins autant d’attention qu’à ceux des autres.',
      'J': 'Garde une marge de souplesse lorsque de nouvelles informations arrivent.',
      'P': 'Choisis une priorité simple pour éviter de te disperser.',
    };
    return (language == 'ar' ? ar : language == 'fr' ? fr : en)[letter]!;
  }

  List<Widget> _focusedInsights(String language) {
    final List<List<String>> items;
    switch (widget.assessmentId) {
      case 'thinking':
        items = [
          [_t('How you approach a problem', 'كيف تقترب من المشكلة', 'Ta façon d’aborder un problème', language),
            _t('Your choices show which problem-solving approaches you reach for first. Try combining careful evidence with one small experiment.', 'تكشف اختياراتك أساليب حل المشكلات التي تلجأ إليها أولاً. جرّب الجمع بين الدليل الواضح وتجربة صغيرة.', 'Tes choix montrent les approches que tu privilégies. Combine des preuves solides avec une petite expérimentation.', language)],
          [_t('What sparks your curiosity', 'ما الذي يثير فضولك', 'Ce qui éveille ta curiosité', language),
            _t('Notice whether examples, patterns, new angles or discussion help you understand a subject. Different topics may bring out different approaches.', 'لاحظ ما إذا كانت الأمثلة أو الأنماط أو الزوايا الجديدة أو النقاش تساعدك على فهم الموضوع. قد تختلف طريقتك من مجال لآخر.', 'Observe si les exemples, les motifs, les angles nouveaux ou la discussion t’aident à comprendre. Cela peut varier selon le sujet.', language)],
          [_t('A useful experiment', 'تجربة مفيدة', 'Une expérience utile', language),
            _t('Choose one unfamiliar topic and try learning it in a different way this week. Compare what helped you remember and apply it.', 'اختر موضوعاً جديداً وجرب تعلمه بطريقة مختلفة هذا الأسبوع، ثم لاحظ ما ساعدك على الفهم والتطبيق.', 'Choisis un sujet nouveau et essaie une autre méthode d’apprentissage cette semaine.', language)],
        ];
      case 'emotional':
        items = [
          [_t('How you notice feelings', 'كيف تلاحظ المشاعر', 'Comment tu remarques les émotions', language),
            _t('Your answers offer clues about how you notice feelings and respond to people. They are not a measure of emotional intelligence.', 'تعطي إجاباتك إشارات حول ملاحظتك للمشاعر واستجابتك للآخرين، لكنها ليست مقياساً للذكاء العاطفي.', 'Tes réponses donnent des pistes sur ta façon de remarquer les émotions, pas une mesure de l’intelligence émotionnelle.', language)],
          [_t('How you handle disagreement', 'كيف تتعامل مع الاختلاف', 'Ta façon de gérer les désaccords', language),
            _t('Pausing, listening and clarifying can all help a conversation. The best choice depends on the situation and everyone’s boundaries.', 'التوقف قليلاً والإصغاء والتوضيح كلها أمور قد تساعد الحوار. الاختيار الأنسب يعتمد على الموقف وحدود الجميع.', 'Faire une pause, écouter et clarifier peuvent aider. Le bon choix dépend du contexte et des limites de chacun.', language)],
          [_t('A useful reflection', 'تأمل مفيد', 'Une réflexion utile', language),
            _t('Think of one recent conversation: what helped you feel heard, and what could you communicate more clearly next time?', 'تذكر حواراً حديثاً: ما الذي جعلك تشعر بأنك مسموع؟ وما الذي يمكنك التعبير عنه بوضوح أكبر في المرة القادمة؟', 'Pense à une conversation récente : qu’est-ce qui t’a aidé à te sentir écouté ?', language)],
        ];
      case 'hobbies':
        return _discoveryInsights(language, reading: false);
      case 'reading':
        return _discoveryInsights(language, reading: true);
      case 'logic':
        items = [
          [_t('Your puzzle-solving approach', 'أسلوبك في حل الألغاز', 'Ta façon de résoudre les énigmes', language),
            _t('This round reflects how you approached these particular puzzles, not a measure of your intelligence or potential.', 'تعكس هذه الجولة طريقة تعاملك مع هذه الألغاز تحديداً، ولا تقيس ذكاءك أو إمكاناتك.', 'Cette partie reflète ta façon d’aborder ces énigmes, pas ton intelligence ni ton potentiel.', language)],
          [_t('What to practise next', 'ما الذي يمكنك التدرب عليه', 'Que pratiquer ensuite', language),
            _t('Try explaining the reasoning behind each answer. Understanding the steps is more useful than memorizing a result.', 'جرّب شرح خطوات التفكير وراء كل إجابة؛ فهم الطريقة أنفع من حفظ النتيجة.', 'Essaie d’expliquer le raisonnement derrière chaque réponse. Comprendre les étapes est plus utile que mémoriser.', language)],
          [_t('Keep exploring', 'واصل الاستكشاف', 'Continue à explorer', language),
            _t('Try a different puzzle style next time. Familiarity, attention and the wording of a question can all affect a single round.', 'جرّب نوعاً مختلفاً من الألغاز لاحقاً؛ فالخبرة والانتباه وصياغة السؤال قد تؤثر كلها في نتيجة جولة واحدة.', 'Essaie un autre type d’énigme. L’habitude, l’attention et la formulation peuvent influencer une partie.', language)],
        ];
      default:
        items = [
          [_t('How you begin creating', 'كيف تبدأ الإبداع', 'Comment tu commences à créer', language),
            _t('Your answers suggest which creative starting points appeal to you. They describe preferences, not a fixed talent label.', 'تقترح إجاباتك نقاط البداية الإبداعية التي تجذبك، وهي تفضيلات وليست حكماً ثابتاً على موهبتك.', 'Tes réponses indiquent les débuts créatifs qui t’attirent, pas une étiquette de talent.', language)],
          [_t('How ideas grow', 'كيف تتطور الأفكار', 'Comment les idées évoluent', language),
            _t('You can develop an idea by experimenting, collaborating, collecting references or setting a small constraint.', 'يمكنك تطوير الفكرة بالتجربة أو التعاون أو جمع المراجع أو وضع تحدٍ صغير لنفسك.', 'Tu peux développer une idée en expérimentant, collaborant ou en te donnant une petite contrainte.', language)],
          [_t('A creative challenge', 'تحدٍ إبداعي', 'Un défi créatif', language),
            _t('Make something small in twenty minutes without aiming for perfection. Afterwards, note which part you enjoyed most.', 'اصنع شيئاً بسيطاً خلال عشرين دقيقة دون السعي إلى الكمال، ثم لاحظ الجزء الذي استمتعت به أكثر.', 'Crée quelque chose de simple en vingt minutes sans viser la perfection, puis note ce que tu as préféré.', language)],
        ];
    }
    return items.map((item) => _insightTile(
      icon: Icons.auto_awesome_rounded,
      title: item[0],
      body: item[1],
    )).toList(growable: false);
  }

  List<Widget> _discoveryInsights(String language, {required bool reading}) {
    final indices = reading ? const [7, 9, 12] : const [7, 9, 13];
    final titles = reading
        ? [
            _t('Ideas you may enjoy', 'أفكار قد تستمتع بها', 'Des idées qui pourraient te plaire', language),
            _t('A reading direction to explore', 'مسار قرائي لاستكشافه', 'Une piste de lecture à explorer', language),
            _t('A small discovery challenge', 'تحدٍ صغير للاكتشاف', 'Un petit défi découverte', language),
          ]
        : [
            _t('Activities that caught your interest', 'أنشطة لفتت اهتمامك', 'Activités qui ont attiré ton attention', language),
            _t('A way to explore your hobbies', 'طريقة لاستكشاف هواياتك', 'Une façon d’explorer tes loisirs', language),
            _t('A playful challenge', 'تحدٍ ممتع', 'Un défi ludique', language),
          ];
    final suggestions = reading
        ? [
            [
              _t('Try a short collection of essays or stories around a topic you are curious about.', 'جرّب مجموعة قصيرة من المقالات أو القصص حول موضوع يثير فضولك.', 'Essaie un recueil court d’essais ou de récits sur un sujet qui t’intrigue.', language),
              _t('Explore a beginner-friendly introduction, then follow the questions it raises.', 'ابدأ بكتاب تمهيدي سهل، ثم تتبع الأسئلة التي يثيرها.', 'Commence par une introduction accessible, puis suis les questions qu’elle soulève.', language),
              _t('Choose a book that connects two subjects you already enjoy.', 'اختر كتاباً يربط بين مجالين تستمتع بهما بالفعل.', 'Choisis un livre qui relie deux sujets que tu apprécies déjà.', language),
              _t('Try a thought-provoking novel and note the choices you would make in the characters’ place.', 'جرّب رواية تثير التفكير، ولاحظ القرارات التي كنت ستتخذها مكان الشخصيات.', 'Essaie un roman stimulant et imagine les choix que tu ferais à la place des personnages.', language),
            ],
            [
              _t('Follow one question across two different sources and compare their perspectives.', 'تتبع سؤالاً واحداً في مصدرين مختلفين وقارن بين وجهتي النظر.', 'Suis une question dans deux sources différentes et compare leurs points de vue.', language),
              _t('Read a practical guide and test one idea from it in a small project.', 'اقرأ دليلاً عملياً وجرّب فكرة واحدة منه في مشروع صغير.', 'Lis un guide pratique et teste une de ses idées dans un petit projet.', language),
              _t('Explore a biography to see how a person’s ideas changed over time.', 'استكشف سيرة ذاتية لترى كيف تطورت أفكار شخص ما مع الوقت.', 'Explore une biographie pour voir comment les idées d’une personne ont évolué.', language),
              _t('Pick a book outside your usual genre and give it a few chapters.', 'اختر كتاباً خارج نوعك المعتاد وامنحه فرصة لبضعة فصول.', 'Choisis un livre hors de ton genre habituel et lis-en quelques chapitres.', language),
            ],
            [
              _t('Write down three questions you hope a book will help you explore.', 'اكتب ثلاثة أسئلة تأمل أن يساعدك كتاب على استكشافها.', 'Note trois questions que tu aimerais explorer dans un livre.', language),
              _t('Ask someone you trust for a recommendation, then compare it with your own interests.', 'اطلب ترشيحاً من شخص تثق به، ثم قارنه باهتماماتك.', 'Demande une recommandation à quelqu’un de confiance et compare-la à tes intérêts.', language),
              _t('Read ten pages from a new subject and note one idea worth discussing.', 'اقرأ عشر صفحات في موضوع جديد وسجل فكرة تستحق النقاش.', 'Lis dix pages sur un nouveau sujet et note une idée à discuter.', language),
              _t('Choose a story and imagine an alternative ending, then explain why.', 'اختر قصة وتخيل لها نهاية بديلة، ثم اشرح السبب.', 'Choisis une histoire, imagine une autre fin et explique pourquoi.', language),
            ],
          ]
        : [
            [
              _t('Try a small creative session and save the result, even if it is only a first draft.', 'جرّب جلسة إبداع قصيرة واحتفظ بالنتيجة حتى لو كانت مسودة أولى.', 'Essaie une courte session créative et garde le résultat, même à l’état de brouillon.', language),
              _t('Plan a relaxed outing around one place or activity you have not tried.', 'خطط لنزهة بسيطة حول مكان أو نشاط لم تجربه من قبل.', 'Prévois une sortie tranquille autour d’un lieu ou d’une activité inconnue.', language),
              _t('Make a playlist for a mood, activity or story and share the idea with a friend.', 'أنشئ قائمة موسيقية لمزاج أو نشاط أو قصة وشارك فكرتها مع صديق.', 'Crée une playlist pour une humeur, une activité ou une histoire et partage-la.', language),
              _t('Try a hands-on project using materials you already have.', 'جرّب مشروعاً عملياً باستخدام مواد متوفرة لديك.', 'Essaie un projet manuel avec les matériaux que tu as déjà.', language),
            ],
            [
              _t('Give one new activity twenty minutes before deciding whether it is for you.', 'امنح نشاطاً جديداً عشرين دقيقة قبل أن تقرر إن كان يناسبك.', 'Consacre vingt minutes à une nouvelle activité avant de décider si elle te plaît.', language),
              _t('Invite a friend to try a shared activity and compare what each of you enjoyed.', 'ادعُ صديقاً لتجربة نشاط مشترك وقارنا ما استمتع به كل منكما.', 'Invite un ami à essayer une activité et comparez ce que chacun a aimé.', language),
              _t('Keep a short list of things you would like to learn or make.', 'احتفظ بقائمة قصيرة بأشياء تود تعلمها أو صنعها.', 'Garde une petite liste de choses que tu aimerais apprendre ou créer.', language),
              _t('Turn a familiar routine into a small experiment by changing one detail.', 'حوّل عادة مألوفة إلى تجربة صغيرة بتغيير تفصيل واحد.', 'Transforme une habitude en petite expérience en changeant un détail.', language),
            ],
            [
              _t('Choose one hobby to explore this week and make the first step very small.', 'اختر هواية واحدة لاستكشافها هذا الأسبوع واجعل الخطوة الأولى بسيطة جداً.', 'Choisis un loisir à explorer cette semaine et commence par une toute petite étape.', language),
              _t('Collect three inspirations and combine them into something of your own.', 'اجمع ثلاثة مصادر إلهام وادمجها في شيء من ابتكارك.', 'Rassemble trois inspirations et combine-les pour créer quelque chose à toi.', language),
              _t('Try the same activity in a new setting or with a different person.', 'جرّب النشاط نفسه في مكان جديد أو مع شخص مختلف.', 'Essaie la même activité dans un nouveau lieu ou avec une autre personne.', language),
              _t('Share a small creation or discovery with someone who may enjoy it too.', 'شارك ابتكاراً أو اكتشافاً صغيراً مع شخص قد يستمتع به أيضاً.', 'Partage une petite création ou découverte avec quelqu’un qui pourrait l’aimer.', language),
            ],
          ];
    final cards = List<Widget>.generate(indices.length, (i) {
      final index = indices[i] < widget.questions.length ? indices[i] : widget.questions.length - 1;
      final question = reading
          ? localizedPersonalityLabQuestion(widget.questions[index], language)
          : localizedQuestion(widget.questions[index], language);
      final answerIndex = index < widget.answers.length ? widget.answers[index].clamp(0, question.options.length - 1).toInt() : 0;
      final selected = question.options[answerIndex];
      return _insightTile(
        icon: reading ? Icons.menu_book_rounded : Icons.auto_awesome_rounded,
        title: titles[i],
        body: '$selected. ${suggestions[i][answerIndex]}',
      );
    });
    if (reading) {
      final genreAnswer = widget.answers.length > 7 ? widget.answers[7].clamp(0, 3).toInt() : 0;
      const books = [
        ('The Westing Game', 'Ellen Raskin'),
        ('The Little Prince', 'Antoine de Saint-Exupéry'),
        ('The Boy Who Harnessed the Wind', 'William Kamkwamba and Bryan Mealer'),
        ('The Wild Robot', 'Peter Brown'),
      ];
      const reasons = [
        ['A clue-filled mystery for a reader who enjoys solving puzzles.', 'رواية غموض مليئة بالأدلة لمن يستمتع بحل الألغاز.', 'Un mystère riche en indices pour les lecteurs qui aiment résoudre des énigmes.'],
        ['A thoughtful story about friendship, perspective and what matters.', 'قصة تأملية عن الصداقة ووجهات النظر وما يستحق الاهتمام.', 'Un récit réfléchi sur l’amitié, les points de vue et ce qui compte.'],
        ['A true story about curiosity, learning and building an idea into reality.', 'قصة حقيقية عن الفضول والتعلم وتحويل فكرة إلى واقع.', 'Une histoire vraie de curiosité, d’apprentissage et d’idée devenue réalité.'],
        ['An imaginative adventure that explores nature, belonging and adaptation.', 'مغامرة خيالية تستكشف الطبيعة والانتماء والتكيف.', 'Une aventure imaginative sur la nature, l’appartenance et l’adaptation.'],
      ];
      cards.add(_insightTile(
        icon: Icons.auto_stories_rounded,
        title: _t('A book to explore next', 'كتاب قد تستمتع باستكشافه', 'Un livre à découvrir ensuite', language),
        body: '${books[genreAnswer].$1} — ${books[genreAnswer].$2}. ${reasons[genreAnswer][language == 'ar' ? 1 : language == 'fr' ? 2 : 0]}',
      ));
    }
    return cards;
  }

  String _reportText(String language) {
    final code = outcome.typeCode ?? '';
    final lines = outcome.dimensions.map((dimension) {
      final detail = _dimension(dimension, language);
      return '${detail['title']}: ${dimension.preferredCode} — ${dimension.preferredPercent}%';
    }).join('\n');
    final title = code.isNotEmpty
        ? _t('My pattern', 'نمط اختياراتي', 'Mon profil', language)
        : AppStrings.of(context).t(outcome.titleKey);
    final description = code.isNotEmpty
        ? lines
        : AppStrings.of(context).t(outcome.descriptionKey);
    return 'MINDMATCH — $title\n$code\n$description\n\n${_t('Based on ${widget.answers.length} answers. For self-reflection and entertainment only; not a validated psychological assessment.', 'مبني على ${widget.answers.length} إجابة. للتأمل الذاتي والترفيه فقط، وليس تقييماً نفسياً مثبتاً.', 'Basé sur ${widget.answers.length} réponses. Pour la réflexion et le divertissement, pas une évaluation psychologique validée.', language)}';
  }

  Future<void> _share() async {
    final language = AppStrings.of(context).languageCode;
    await Share.share(_reportText(language), subject: 'MINDMATCH — personal pattern');
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final language = s.languageCode;
    final code = outcome.typeCode ?? '';
    final identity = personalityIdentityFor(code);
    const firstCodes = ['E', 'S', 'T', 'J'];

    return Scaffold(
      appBar: AppBar(
        title: Text(_t('YOUR MIND PROFILE', 'ملف نمطك', 'TON PROFIL MENTAL', language),
            style: const TextStyle(fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
            tooltip: _t('Close', 'إغلاق', 'Fermer', language),
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
          children: [
            AnimatedBuilder(
              animation: _entrance,
              builder: (context, child) => Opacity(
                opacity: _entrance.value,
                child: Transform.translate(
                  offset: Offset(0, 18 * (1 - _entrance.value)),
                  child: child,
                ),
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 25, 20, 22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF58407D), Color(0xFF272039), Color(0xFF171421)],
                  ),
                  border: Border.all(color: const Color(0xFF9276C2).withOpacity(.75)),
                  boxShadow: [BoxShadow(color: mindPurple.withOpacity(.2), blurRadius: 32, offset: const Offset(0, 14))],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: mindGold.withOpacity(.12),
                        border: Border.all(color: mindGold.withOpacity(.45)),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: mindGold, size: 28),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      code.isNotEmpty
                          ? _t('YOUR PERSONALITY PATTERN', 'نمط شخصيتك', 'TON PROFIL DE PERSONNALITÉ', language)
                          : s.t(outcome.titleKey),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 13),
                    if (code.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: code.split('').map((letter) => Container(
                          width: 50,
                          height: 60,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.075),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: mindLilac.withOpacity(.3)),
                          ),
                          child: Text(letter, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white)),
                        )).toList(),
                      ),
                    const SizedBox(height: 14),
                    Text(
                      code.isNotEmpty
                          ? _t('A snapshot of your preferences — not a box you have to fit into.', 'هذه لمحة عن تفضيلاتك، وليست قالباً يجب أن تنحصر فيه.', 'Un aperçu de tes préférences, pas une case dans laquelle te ranger.', language)
                          : s.t(outcome.descriptionKey),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFE1D9EC), fontSize: 12, height: 1.6),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),
            if (identity != null) ...[
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(identity.color).withOpacity(.34),
                      mindSurface,
                      mindSurfaceRaised,
                    ],
                  ),
                  border: Border.all(color: Color(identity.color).withOpacity(.72)),
                  boxShadow: [
                    BoxShadow(color: Color(identity.color).withOpacity(.12), blurRadius: 24, offset: const Offset(0, 10)),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 66,
                      height: 66,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(identity.color).withOpacity(.22),
                        border: Border.all(color: Color(identity.color).withOpacity(.8), width: 1.4),
                      ),
                      child: Icon(identity.icon, color: Colors.white, size: 31),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_t('YOUR IDENTITY', 'هويتك', 'TON IDENTITÉ', language),
                              style: TextStyle(color: Color(identity.color), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
                          const SizedBox(height: 5),
                          Text(identity.name(language),
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 5),
                          Text(identity.tagline(language),
                              style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              _sectionTitle(_t('YOUR STRENGTHS', 'نقاط قوتك', 'TES FORCES', language)),
              const SizedBox(height: 9),
              _insightTile(icon: Icons.stars_rounded,
                title: _t('What you bring', 'ما الذي تضيفه', 'Ce que tu apportes', language),
                body: identity.strength(language)),
              const SizedBox(height: 7),
              _sectionTitle(_t('POSSIBLE CHALLENGES', 'تحديات محتملة', 'DÉFIS POSSIBLES', language)),
              const SizedBox(height: 9),
              _insightTile(icon: Icons.balance_rounded,
                title: _t('A tendency to watch', 'ميل يستحق الانتباه', 'Un point à surveiller', language),
                body: identity.challenge(language)),
              const SizedBox(height: 7),
              _sectionTitle(_t('A PRACTICAL RECOMMENDATION', 'توصية عملية', 'UNE RECOMMANDATION PRATIQUE', language)),
              const SizedBox(height: 9),
              _insightTile(icon: Icons.route_rounded,
                title: _t('One useful next step', 'خطوة تالية مفيدة', 'Une prochaine étape utile', language),
                body: identity.recommendation(language)),
              const SizedBox(height: 14),
            ],
            if (outcome.dimensions.isNotEmpty) ...[
              _sectionTitle(_t('FOUR SIGNALS BEHIND YOUR RESULT', 'أربع إشارات وراء نتيجتك', 'LES QUATRE DIMENSIONS DE TON PROFIL', language)),
              const SizedBox(height: 12),
            ...outcome.dimensions.asMap().entries.map((entry) {
              final dimension = entry.value;
              final detail = _dimension(dimension, language);
              final isFirst = dimension.preferredCode == firstCodes[entry.key];
              final preferredLabel = isFirst ? detail['first']! : detail['second']!;
              return Container(
                margin: const EdgeInsets.only(bottom: 11),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: mindSurface,
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(color: mindBorder),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(detail['title']!, style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900))),
                    Text('${dimension.preferredPercent}%', style: const TextStyle(color: mindGold, fontSize: 12, fontWeight: FontWeight.w900)),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: Text(preferredLabel, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(color: mindPurple.withOpacity(.18), borderRadius: BorderRadius.circular(20)),
                      child: Text(dimension.preferredCode, style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900)),
                    ),
                  ]),
                  const SizedBox(height: 9),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: dimension.preferredPercent / 100),
                      duration: Duration(milliseconds: 650 + entry.key * 110),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 8,
                        backgroundColor: mindSurfaceRaised,
                        color: mindLilac,
                      ),
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(detail['detail']!, style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5)),
                ]),
              );
            }),
            ],
            if (outcome.facets.isNotEmpty) ...[
              const SizedBox(height: 7),
              _sectionTitle(_t('EIGHT FACETS IN YOUR ANSWERS', 'ثمانية جوانب في إجاباتك', 'HUIT FACETTES DE TES RÉPONSES', language)),
              const SizedBox(height: 11),
              ...outcome.facets.map((facet) {
                final title = _facetTitle(facet.key, language);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                  decoration: BoxDecoration(
                    color: mindSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: mindBorder),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800))),
                      Text('${facet.preferredCode} · ${facet.preferredPercent}%',
                          style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900)),
                    ]),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: facet.preferredPercent / 100,
                        minHeight: 6,
                        backgroundColor: mindSurfaceRaised,
                        color: mindCyan,
                      ),
                    ),
                  ]),
                );
              }),
            ],
            if (outcome.dimensions.isEmpty) ...[
              _sectionTitle(_t('THREE CLUES IN YOUR ANSWERS', 'ثلاث إشارات من إجاباتك', 'TROIS INDICES DANS TES RÉPONSES', language)),
              const SizedBox(height: 12),
              ..._focusedInsights(language),
            ],
            if (code.isNotEmpty) ...[
            const SizedBox(height: 13),
            _sectionTitle(_t('WHAT YOU BRING', 'ما الذي تضيفه', 'CE QUE TU APPORTES', language)),
            const SizedBox(height: 11),
            ...code.split('').map((letter) => _insightTile(
              icon: Icons.stars_rounded,
              title: _t('A natural strength', 'نقطة قوة طبيعية', 'Une force naturelle', language),
              body: _trait(letter, language),
            )),
            const SizedBox(height: 13),
            _sectionTitle(_t('A USEFUL NEXT STEP', 'خطوة مفيدة للتطور', 'UNE PISTE POUR PROGRESSER', language)),
            const SizedBox(height: 11),
            ...code.split('').map((letter) => _insightTile(
              icon: Icons.trending_up_rounded,
              title: _t('Try balancing this tendency', 'جرّب موازنة هذا الميل', 'Pour équilibrer cette tendance', language),
              body: _growth(letter, language),
            )),
            ],
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: mindSurface,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: const Color(0xFF8065B4).withOpacity(.5)),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.info_outline_rounded, color: mindGold, size: 19),
                const SizedBox(width: 10),
                Expanded(child: Text(_t(
                  'This is a reflection based on ${widget.answers.length} answers. It is not a diagnosis, a validated personality test, or a complete description of you. Your preferences can change with context and time.',
                  'هذه قراءة تأملية مبنية على ${widget.answers.length} إجابة. ليست تشخيصاً ولا اختبار شخصية معتمداً ولا وصفاً كاملاً لك. قد تتغير تفضيلاتك حسب الظروف والوقت.',
                  'Cette lecture légère repose sur ${widget.answers.length} réponses. Ce n’est ni un diagnostic, ni un test validé, ni une description complète de toi. Tes préférences peuvent évoluer selon le contexte.',
                  language,
                ), style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.55))),
              ]),
            ),
            const SizedBox(height: 18),
            SizedBox(height: 54, child: FilledButton.icon(
              onPressed: _share,
              icon: const Icon(Icons.ios_share_rounded),
              label: Text(_t('SHARE MY PROFILE', 'شارك ملفي', 'PARTAGER MON PROFIL', language)),
            )),
            const SizedBox(height: 10),
            SizedBox(height: 50, child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              icon: const Icon(Icons.explore_rounded),
              label: Text(_t('EXPLORE ANOTHER TEST', 'اكتشف اختباراً آخر', 'DÉCOUVRIR UN AUTRE TEST', language)),
            )),
          ],
        ),
      ),
    );
  }

  String _facetTitle(String key, String language) {
    const titles = {
      'expression': ['Expression', 'التعبير الاجتماعي', 'Expression'],
      'communication': ['Communication', 'التواصل', 'Communication'],
      'observation': ['Observation', 'الملاحظة الواقعية', 'Observation'],
      'patterns': ['Patterns & possibilities', 'الأنماط والاحتمالات', 'Motifs et possibilités'],
      'analysis': ['Principles & analysis', 'المبادئ والتحليل', 'Principes et analyse'],
      'empathy': ['Empathy & collaboration', 'التعاطف والتعاون', 'Empathie et coopération'],
      'planning': ['Planning & closure', 'التخطيط والحسم', 'Planification et conclusion'],
      'adaptability': ['Adaptability & exploration', 'التكيف والاستكشاف', 'Adaptation et exploration'],
    };
    final values = titles[key]!;
    return language == 'ar' ? values[1] : language == 'fr' ? values[2] : values[0];
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: const TextStyle(color: mindLilac, fontSize: 9, letterSpacing: 1.25, fontWeight: FontWeight.w900),
  );

  Widget _insightTile({required IconData icon, required String title, required String body}) =>
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: child,
          ),
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: mindSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: mindBorder),
            boxShadow: [BoxShadow(color: mindPurple.withOpacity(.07), blurRadius: 16, offset: const Offset(0, 6))],
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [mindPurple.withOpacity(.28), mindLilac.withOpacity(.09)],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: mindLilac.withOpacity(.2)),
              ),
              child: Icon(icon, color: mindGold, size: 19),
            ),
            const SizedBox(width: 11),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
              const SizedBox(height: 5),
              Text(body, style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.55)),
            ])),
          ]),
        ),
      );
}
