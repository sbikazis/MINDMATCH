import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';

const personalityLabQuestions = <QuizQuestion>[
  QuizQuestion(id:'p_social1',category:'PERSONALITY · ENERGY',prompt:'After a busy week, what restores you most?',options:['A lively evening with friends','A shared activity with a small group','Quiet time on my own','A calm day with one close person']),
  QuizQuestion(id:'p_social2',category:'PERSONALITY · ENERGY',prompt:'In a new group, you usually…',options:['Start conversations naturally','Join in once there is a topic','Observe before speaking','Prefer one-to-one conversations']),
  QuizQuestion(id:'p_focus1',category:'PERSONALITY · INFORMATION',prompt:'When learning something, you prefer…',options:['Clear facts and real examples','A practical demonstration','The big idea behind it','Exploring possibilities and connections']),
  QuizQuestion(id:'p_focus2',category:'PERSONALITY · INFORMATION',prompt:'Which description feels more natural?',options:['I notice details others miss','I trust what I can verify','I look for patterns and meaning','I imagine what could happen next']),
  QuizQuestion(id:'p_decide1',category:'PERSONALITY · DECISIONS',prompt:'When making a difficult decision, you lean on…',options:['Consistency and clear logic','Evidence and fair criteria',"People's needs and values",'How the choice affects relationships']),
  QuizQuestion(id:'p_decide2',category:'PERSONALITY · DECISIONS',prompt:'A friend asks for honest feedback. You focus on…',options:['What is accurate, even if direct','A practical way to improve','How to be honest and considerate','Encouraging them while being truthful']),
  QuizQuestion(id:'p_plan1',category:'PERSONALITY · STRUCTURE',prompt:'Your ideal approach to a project is…',['Set milestones and follow a plan','Organize the steps before starting','Explore first, then decide','Keep options open as ideas evolve']),
  QuizQuestion(id:'p_plan2',category:'PERSONALITY · STRUCTURE',prompt:'When plans suddenly change, you…',['Prefer to quickly restore a clear plan','Reorganize and set new priorities','Adapt as new options appear','Enjoy the freedom to improvise']),
  QuizQuestion(id:'t_problem',category:'THINKING · STRATEGY',prompt:'A problem has no obvious answer. Your first move?',['Break it into smaller parts','Look for reliable examples','Try an unusual angle','Ask someone to challenge my assumptions']),
  QuizQuestion(id:'t_evidence',category:'THINKING · STRATEGY',prompt:'Which clue do you trust most?',['A result I can reproduce','Several sources agreeing','A pattern across different cases','A fresh possibility worth testing']),
  QuizQuestion(id:'t_pattern',category:'THINKING · STRATEGY',prompt:'You have to learn a complex topic. You…',['Build a step-by-step model','Study a worked example','Connect it to ideas I already know','Experiment until it makes sense']),
  QuizQuestion(id:'t_idea',category:'THINKING · STRATEGY',prompt:'Your team is stuck. What helps unlock progress?',['Define the exact problem','Compare the strongest evidence','Generate several unconventional ideas','Combine viewpoints into a new approach']),
  QuizQuestion(id:'t_decision',category:'THINKING · STRATEGY',prompt:'Two solutions both seem promising. You…',['Choose the one with clearer proof','Test both on a small scale','Choose the one with more potential','Ask what each option might change later']),
  QuizQuestion(id:'t_learning',category:'THINKING · STRATEGY',prompt:'What kind of challenge feels most satisfying?',['A precise logic puzzle','Finding why something works','Inventing a new solution','Seeing a difficult idea from a new angle']),
  QuizQuestion(id:'t_unknown',category:'THINKING · STRATEGY',prompt:'You encounter an unfamiliar subject. You prefer to…',['Start with the fundamentals','Find a trusted guide','Explore freely and make connections','Discuss it and compare perspectives']),
  QuizQuestion(id:'e_friend',category:'EMOTIONAL · AWARENESS',prompt:'A friend seems upset but says nothing. You…',['Assume they will tell me if they need something','Give them room but stay available','Gently check in and listen','Ask what kind of support would feel helpful']),
  QuizQuestion(id:'e_conflict',category:'EMOTIONAL · CONFLICT',prompt:'A disagreement gets heated. Your best next step is…',['Defend my point immediately','Pause so everyone can cool down','Clarify what each person meant','Name feelings without blame and look for common ground']),
  QuizQuestion(id:'e_stress',category:'EMOTIONAL · REGULATION',prompt:'When stress builds up, what helps you reset?',['Ignore it and keep pushing','Step away and breathe','Sort what I can control','Talk it through or choose a healthy reset']),
  QuizQuestion(id:'e_boundary',category:'EMOTIONAL · BOUNDARIES',prompt:'Someone asks for more than you can give. You…',['Agree even when I cannot manage it','Avoid the request without explaining','Explain my limit clearly','Offer what I realistically can and say no kindly']),
  QuizQuestion(id:'e_feedback',category:'EMOTIONAL · EMPATHY',prompt:'You receive criticism that feels unfair. You…',['Defend myself straight away','Take time before responding','Ask for a specific example','Listen for a useful point and explain calmly how it landed']),
  QuizQuestion(id:'e_support',category:'EMOTIONAL · SUPPORT',prompt:'A friend shares a difficult experience. You…',['Jump straight into giving advice','Ask what would help right now','Listen without rushing to fix it','Listen and offer practical support if they want it']),
  QuizQuestion(id:'e_apology',category:'EMOTIONAL · REPAIR',prompt:'You realize your words hurt someone. You…',['Explain why I said it','Wait for the moment to pass','Acknowledge it and apologize directly','Ask about the impact and make a concrete effort to repair it']),
];

const _labTranslations = <String, Map<String, List<String>>>{
'p_social1': {'ar':['الشخصية · الطاقة','بعد أسبوع مزدحم، ما الذي يعيد إليك نشاطك؟','أمسية مليئة بالحيوية مع الأصدقاء','نشاط مشترك مع مجموعة صغيرة','وقت هادئ أقضيه وحدي','يوم هادئ مع شخص مقرّب'],'fr':['PERSONNALITÉ · ÉNERGIE','Après une semaine chargée, qu’est-ce qui te ressource ?','Une soirée animée entre amis','Une activité avec un petit groupe','Du temps calme seul','Une journée tranquille avec un proche']},
'p_social2': {'ar':['الشخصية · الطاقة','في مجموعة جديدة، غالباً ما…','أبدأ الحديث بشكل طبيعي','أشارك عندما يظهر موضوع مناسب','أراقب قبل أن أتكلم','أفضل الحديث مع شخص واحد'],'fr':['PERSONNALITÉ · ÉNERGIE','Dans un nouveau groupe, tu…','Lances naturellement la conversation','Participes quand un sujet apparaît','Observes avant de parler','Préfères discuter en tête-à-tête']},
'p_focus1': {'ar':['الشخصية · المعلومات','عندما تتعلم شيئاً جديداً، تفضل…','حقائق واضحة وأمثلة واقعية','شرحاً عملياً أو تجربة مباشرة','الفكرة العامة التي تقف وراءه','استكشاف الاحتمالات والروابط'],'fr':['PERSONNALITÉ · INFORMATION','Pour apprendre quelque chose, tu préfères…','Des faits clairs et des exemples concrets','Une démonstration pratique','L’idée générale qui se cache derrière','Explorer les possibilités et les liens']},
'p_focus2': {'ar':['الشخصية · المعلومات','أي وصف يبدو أقرب إلى طبيعتك؟','ألاحظ تفاصيل لا ينتبه إليها الآخرون','أثق بما يمكن التحقق منه','أبحث عن الأنماط والمعاني','أتخيل ما الذي قد يحدث لاحقاً'],'fr':['PERSONNALITÉ · INFORMATION','Quelle description te ressemble le plus ?','Je remarque des détails que d’autres ratent','Je fais confiance à ce que je peux vérifier','Je cherche des motifs et du sens','J’imagine ce qui pourrait arriver ensuite']},
'p_decide1': {'ar':['الشخصية · القرارات','عند اتخاذ قرار صعب، تعتمد أكثر على…','الاتساق والمنطق الواضح','الأدلة والمعايير العادلة','احتياجات الناس وقيمهم','تأثير القرار على العلاقات'],'fr':['PERSONNALITÉ · DÉCISIONS','Pour une décision difficile, tu t’appuies surtout sur…','La cohérence et la logique','Les preuves et des critères équitables','Les besoins et les valeurs des personnes','L’impact sur les relations']},
'p_decide2': {'ar':['الشخصية · القرارات','يطلب منك صديق رأياً صريحاً. تركز على…','الدقة حتى لو كان الكلام مباشراً','طريقة عملية للتحسن','الصراحة مع مراعاة المشاعر','تشجيعه مع قول الحقيقة'],'fr':['PERSONNALITÉ · DÉCISIONS','Un ami te demande un avis honnête. Tu privilégies…','La précision, même directe','Une piste concrète pour progresser','L’honnêteté avec tact','L’encouragement sans cacher la vérité']},
'p_plan1': {'ar':['الشخصية · التنظيم','أسلوبك المثالي في مشروع هو…','تحديد مراحل واتباع خطة','تنظيم الخطوات قبل البدء','الاستكشاف أولاً ثم اتخاذ القرار','ترك الخيارات مفتوحة مع تطور الأفكار'],'fr':['PERSONNALITÉ · ORGANISATION','Ton approche idéale d’un projet…','Fixer des étapes et suivre un plan','Organiser les étapes avant de commencer','Explorer puis décider','Garder les options ouvertes']},
'p_plan2': {'ar':['الشخصية · التنظيم','عندما تتغير الخطط فجأة، أنت…','أفضل إعادة وضع خطة واضحة بسرعة','أعيد تنظيم الأولويات','أتكيف مع الخيارات الجديدة','أستمتع بحرية الارتجال'],'fr':['PERSONNALITÉ · ORGANISATION','Quand les plans changent soudainement, tu…','Rétablis vite un plan clair','Réorganises les priorités','T’adaptes aux nouvelles options','Apprécies la liberté d’improviser']},
't_problem': {'ar':['التفكير · الاستراتيجية','مشكلة بلا إجابة واضحة. ما أول خطوة؟','تقسيمها إلى أجزاء أصغر','البحث عن أمثلة موثوقة','تجربة زاوية غير مألوفة','طلب رأي يتحدى افتراضاتي'],'fr':['PENSÉE · STRATÉGIE','Un problème n’a pas de réponse évidente. Tu commences par…','Le diviser en petites parties','Chercher des exemples fiables','Essayer un angle inhabituel','Demander à quelqu’un de challenger mes idées']},
't_evidence': {'ar':['التفكير · الاستراتيجية','أي دليل تثق به أكثر؟','نتيجة يمكنني إعادة اختبارها','توافق عدة مصادر','نمط يظهر في حالات مختلفة','احتمال جديد يستحق التجربة'],'fr':['PENSÉE · STRATÉGIE','Quel indice te semble le plus fiable ?','Un résultat reproductible','Plusieurs sources concordantes','Un motif dans différents cas','Une nouvelle piste à tester']},
't_pattern': {'ar':['التفكير · الاستراتيجية','عليك تعلم موضوع معقد. ماذا تفعل؟','بناء نموذج خطوة بخطوة','دراسة مثال محلول','ربطه بأفكار أعرفها','التجربة حتى أفهمه'],'fr':['PENSÉE · STRATÉGIE','Tu dois apprendre un sujet complexe. Tu…','Construis un modèle étape par étape','Étudies un exemple résolu','Le relies à des idées connues','Expérimentes jusqu’à comprendre']},
't_idea': {'ar':['التفكير · الاستراتيجية','فريقك عالق. ما الذي يساعد على التقدم؟','تحديد المشكلة بدقة','مقارنة أقوى الأدلة','ابتكار عدة أفكار غير تقليدية','دمج وجهات النظر في حل جديد'],'fr':['PENSÉE · STRATÉGIE','Ton équipe est bloquée. Qu’est-ce qui débloque la situation ?','Définir précisément le problème','Comparer les meilleures preuves','Générer des idées originales','Combiner les points de vue']},
't_decision': {'ar':['التفكير · الاستراتيجية','حلّان يبدوان واعدين. أنت…','تختار ما تدعمه أدلة أوضح','تختبر كليهما على نطاق صغير','تختار ما يحمل إمكانات أكبر','تفكر في أثر كل خيار مستقبلاً'],'fr':['PENSÉE · STRATÉGIE','Deux solutions semblent prometteuses. Tu…','Choisis celle qui a les preuves les plus claires','Testes les deux à petite échelle','Choisis celle au plus grand potentiel','Penses à leurs effets futurs']},
't_learning': {'ar':['التفكير · الاستراتيجية','أي تحدٍ يمنحك أكبر شعور بالإنجاز؟','لغز منطقي دقيق','اكتشاف سبب عمل شيء ما','ابتكار حل جديد','رؤية فكرة صعبة من زاوية جديدة'],'fr':['PENSÉE · STRATÉGIE','Quel défi est le plus satisfaisant ?','Une énigme logique précise','Comprendre pourquoi quelque chose fonctionne','Inventer une nouvelle solution','Voir une idée difficile autrement']},
't_unknown': {'ar':['التفكير · الاستراتيجية','تواجه موضوعاً لا تعرفه. تفضل أن…','تبدأ بالأساسيات','تبحث عن مرجع موثوق','تستكشف بحرية وتربط الأفكار','تناقشه وتقارن وجهات النظر'],'fr':['PENSÉE · STRATÉGIE','Tu découvres un sujet inconnu. Tu préfères…','Commencer par les bases','Trouver une source fiable','Explorer librement et relier les idées','En discuter et comparer les points de vue']},
'e_friend': {'ar':['العاطفة · الوعي','يبدو صديقك منزعجاً لكنه لا يتكلم. أنت…','تفترض أنه سيخبرني إن احتاج شيئاً','تمنحه مساحة مع البقاء متاحاً','تطمئن عليه بلطف وتستمع إليه','تسأله عن نوع الدعم الذي يناسبه'],'fr':['ÉMOTION · CONSCIENCE','Un ami semble contrarié mais ne dit rien. Tu…','Supposes qu’il te le dira s’il a besoin','Lui laisses de l’espace tout en restant disponible','Prends doucement de ses nouvelles et écoutes','Demandes quel soutien lui serait utile']},
'e_conflict': {'ar':['العاطفة · الخلاف','احتدّ نقاش بين أشخاص. أفضل خطوة تالية هي…','الدفاع عن رأيي فوراً','التوقف قليلاً حتى يهدأ الجميع','توضيح ما قصده كل طرف','التعبير عن المشاعر دون لوم والبحث عن نقطة مشتركة'],'fr':['ÉMOTION · CONFLIT','Un désaccord s’envenime. La meilleure étape suivante…','Défendre immédiatement mon point de vue','Faire une pause pour retrouver le calme','Clarifier ce que chacun voulait dire','Exprimer les émotions sans accuser et chercher un terrain d’entente']},
'e_stress': {'ar':['العاطفة · التنظيم','عندما يتراكم التوتر، ما الذي يساعدك؟','تجاهله ومواصلة الضغط على نفسي','الابتعاد قليلاً والتنفس','ترتيب الأمور التي أستطيع التحكم بها','التحدث مع شخص أو اختيار طريقة صحية لاستعادة التوازن'],'fr':['ÉMOTION · RÉGULATION','Quand le stress monte, qu’est-ce qui t’aide ?','L’ignorer et continuer à forcer','Prendre du recul et respirer','Trier ce que je peux contrôler','En parler ou choisir une façon saine de souffler']},
'e_boundary': {'ar':['العاطفة · الحدود','طلب منك شخص أكثر مما تستطيع تقديمه. أنت…','توافق رغم أنك لا تستطيع الالتزام','تتجنب الطلب دون توضيح','تشرح حدودك بوضوح','تقدم ما تستطيع فعله وترفض بلطف عند الحاجة'],'fr':['ÉMOTION · LIMITES','Quelqu’un te demande plus que tu ne peux donner. Tu…','Acceptes même si tu ne peux pas assurer','Évites la demande sans expliquer','Expliques clairement ta limite','Proposes ce que tu peux et refuses gentiment si nécessaire']},
'e_feedback': {'ar':['العاطفة · التعاطف','تلقيت نقداً تشعر أنه غير منصف. أنت…','تدافع عن نفسك فوراً','تأخذ وقتاً قبل الرد','تطلب مثالاً محدداً','تبحث عن نقطة مفيدة وتشرح بهدوء أثر الكلام عليك'],'fr':['ÉMOTION · EMPATHIE','Tu reçois une critique qui te semble injuste. Tu…','Te défends immédiatement','Prends du temps avant de répondre','Demandes un exemple précis','Cherches un point utile et expliques calmement son effet']},
'e_support': {'ar':['العاطفة · الدعم','يشاركك صديق تجربة صعبة. أنت…','تبدأ بإعطاء النصائح مباشرة','تسأل عما قد يساعده الآن','تستمع دون التسرع في الحلول','تستمع وتعرض مساعدة عملية إن أراد'],'fr':['ÉMOTION · SOUTIEN','Un ami te confie une expérience difficile. Tu…','Donnes tout de suite des conseils','Demandes ce qui l’aiderait maintenant','Écoutes sans chercher tout de suite à résoudre','Écoutes et proposes une aide concrète s’il le souhaite']},
'e_apology': {'ar':['العاطفة · الإصلاح','أدركت أن كلامك جرح شخصاً. أنت…','تشرح سبب قولك ذلك','تنتظر حتى يمر الموقف','تعترف بذلك وتعتذر مباشرة','تسأل عن الأثر وتبذل جهداً عملياً للإصلاح'],'fr':['ÉMOTION · RÉPARATION','Tu réalises que tes paroles ont blessé quelqu’un. Tu…','Expliques pourquoi tu as dit cela','Attends que le moment passe','Le reconnais et présentes tes excuses','Demandes quel impact cela a eu et fais un effort pour réparer']}
};

QuizQuestion localizedPersonalityLabQuestion(QuizQuestion question, String languageCode) {
  final data = _labTranslations[question.id]?[languageCode];
  if (data == null) return question;
  return QuizQuestion(id:question.id,category:data[0],prompt:data[1],options:data.sublist(2));
}

class PersonalityAssessmentOutcome {
  const PersonalityAssessmentOutcome({required this.titleKey,required this.descriptionKey,this.typeCode});
  final String titleKey;
  final String descriptionKey;
  final String? typeCode;
}

PersonalityAssessmentOutcome assessPersonalityLab(String assessmentId, List<int> answers) {
  if (assessmentId == 'personality') {
    if (answers.length != 8) throw ArgumentError('Personality assessment requires eight answers.');
    final dimensions = <String>[];
    for (var pair = 0; pair < 4; pair++) {
      final left = answers[pair * 2] < 2 ? 1 : 0;
      final right = answers[pair * 2 + 1] < 2 ? 1 : 0;
      final leftTotal = left + right;
      dimensions.add(switch (pair) {
        0 => leftTotal >= 1 ? 'E' : 'I',
        1 => leftTotal >= 1 ? 'S' : 'N',
        2 => leftTotal >= 1 ? 'T' : 'F',
        _ => leftTotal >= 1 ? 'J' : 'P',
      });
    }
    return PersonalityAssessmentOutcome(titleKey:'labPersonalityResult',descriptionKey:'labPersonalityDescription',typeCode:dimensions.join());
  }
  if (answers.length != 7 || answers.any((answer) => answer < 0 || answer > 3)) {
    throw ArgumentError('This assessment requires seven valid answers.');
  }
  final score = answers.fold<int>(0,(sum,answer)=>sum+answer);
  if (assessmentId == 'thinking') {
    return score < 8
      ? const PersonalityAssessmentOutcome(titleKey:'labThinkingAnalyst',descriptionKey:'labThinkingAnalystDesc')
      : score < 15
        ? const PersonalityAssessmentOutcome(titleKey:'labThinkingExplorer',descriptionKey:'labThinkingExplorerDesc')
        : const PersonalityAssessmentOutcome(titleKey:'labThinkingInnovator',descriptionKey:'labThinkingInnovatorDesc');
  }
  if (assessmentId == 'emotional') {
    return score < 8
      ? const PersonalityAssessmentOutcome(titleKey:'labEmotionalBuilder',descriptionKey:'labEmotionalBuilderDesc')
      : score < 15
        ? const PersonalityAssessmentOutcome(titleKey:'labEmotionalAware',descriptionKey:'labEmotionalAwareDesc')
        : const PersonalityAssessmentOutcome(titleKey:'labEmotionalAttuned',descriptionKey:'labEmotionalAttunedDesc');
  }
  throw ArgumentError.value(assessmentId,'assessmentId','Unknown Personality Lab assessment');
}
