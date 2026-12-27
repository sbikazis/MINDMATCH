/// MINDMATCH Emotional Intelligence reflection inventory.
/// This is an educational self-reflection tool, not a validated psychological test.
class EmotionalDimension {
  const EmotionalDimension({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.titleFr,
    required this.description,
    required this.descriptionAr,
    required this.descriptionFr,
    required this.strength,
    required this.strengthAr,
    required this.strengthFr,
    required this.growth,
    required this.growthAr,
    required this.growthFr,
    required this.recommendation,
    required this.recommendationAr,
    required this.recommendationFr,
  });
  final String id, title, titleAr, titleFr;
  final String description, descriptionAr, descriptionFr;
  final String strength, strengthAr, strengthFr;
  final String growth, growthAr, growthFr;
  final String recommendation, recommendationAr, recommendationFr;
}

class EmotionalQuestion {
  const EmotionalQuestion({
    required this.id,
    required this.dimension,
    required this.prompt,
    required this.promptAr,
    required this.promptFr,
    this.reverseScored = false,
  });
  final String id, dimension, prompt, promptAr, promptFr;
  final bool reverseScored;
  String localized(String language) =>
      language == 'ar' ? promptAr : language == 'fr' ? promptFr : prompt;
}

const emotionalDimensions = <EmotionalDimension>[
  EmotionalDimension(
    id: 'awareness',
    title: 'Emotional Awareness', titleAr: 'الوعي بالمشاعر', titleFr: 'Conscience émotionnelle',
    description: 'Noticing, naming and understanding what you feel.',
    descriptionAr: 'ملاحظة ما تشعر به وتسميته وفهم أسبابه.',
    descriptionFr: 'Remarquer, nommer et comprendre ce que tu ressens.',
    strength: 'You often notice emotional signals and can put feelings into words.',
    strengthAr: 'غالباً ما تلاحظ الإشارات العاطفية وتستطيع التعبير عما تشعر به.',
    strengthFr: 'Tu remarques souvent les signaux émotionnels et sais exprimer ce que tu ressens.',
    growth: 'Some feelings may need more time or clearer names before you understand them.',
    growthAr: 'قد تحتاج بعض المشاعر إلى وقت أو تسمية أوضح حتى تفهمها.',
    growthFr: 'Certaines émotions peuvent demander du temps ou des mots plus précis.',
    recommendation: 'Pause once or twice a day and name the feeling, its intensity and what may have triggered it.',
    recommendationAr: 'توقف مرة أو مرتين يومياً لتسمية الشعور وتحديد شدته وما قد يكون أثاره.',
    recommendationFr: 'Prends une pause une ou deux fois par jour pour nommer l’émotion, son intensité et son déclencheur possible.',
  ),
  EmotionalDimension(
    id: 'regulation',
    title: 'Emotional Regulation', titleAr: 'تنظيم المشاعر', titleFr: 'Régulation émotionnelle',
    description: 'Responding thoughtfully when emotions become intense.',
    descriptionAr: 'اختيار استجابة واعية عندما تصبح المشاعر قوية.',
    descriptionFr: 'Choisir une réponse réfléchie lorsque les émotions deviennent intenses.',
    strength: 'You show signs of being able to pause and choose how to respond.',
    strengthAr: 'تظهر إجاباتك قدرة على التمهل واختيار طريقة الاستجابة.',
    strengthFr: 'Tes réponses suggèrent une capacité à faire une pause et choisir ta réaction.',
    growth: 'Strong feelings may sometimes make it harder to pause before reacting.',
    growthAr: 'قد تجعل المشاعر القوية التمهل قبل التصرف أكثر صعوبة أحياناً.',
    growthFr: 'Les émotions fortes peuvent parfois rendre la pause avant la réaction plus difficile.',
    recommendation: 'Try a short pause: breathe slowly, describe the situation neutrally, then choose one helpful next step.',
    recommendationAr: 'جرّب وقفة قصيرة: تنفس بهدوء، وصف الموقف دون أحكام، ثم اختر خطوة مفيدة.',
    recommendationFr: 'Essaie une courte pause : respire lentement, décris la situation sans jugement, puis choisis une action utile.',
  ),
  EmotionalDimension(
    id: 'empathy',
    title: 'Empathy & Perspective', titleAr: 'التعاطف وفهم الآخرين', titleFr: 'Empathie et perspective',
    description: 'Considering other people’s feelings and viewpoints without assuming.',
    descriptionAr: 'مراعاة مشاعر الآخرين ووجهات نظرهم دون افتراض.',
    descriptionFr: 'Considérer les sentiments et points de vue des autres sans supposer.',
    strength: 'You often make room for other perspectives and emotional experiences.',
    strengthAr: 'غالباً ما تفسح مجالاً لوجهات النظر والتجارب العاطفية المختلفة.',
    strengthFr: 'Tu laisses souvent une place aux autres perspectives et expériences émotionnelles.',
    growth: 'It may help to check what another person feels instead of trying to guess.',
    growthAr: 'قد يفيدك سؤال الشخص عما يشعر به بدلاً من محاولة التخمين.',
    growthFr: 'Il peut être utile de demander à l’autre ce qu’il ressent plutôt que de deviner.',
    recommendation: 'Use a curious question such as “What was that like for you?” and listen before offering advice.',
    recommendationAr: 'استخدم سؤالاً فضولياً مثل «كيف كان ذلك بالنسبة إليك؟» واستمع قبل تقديم النصيحة.',
    recommendationFr: 'Pose une question ouverte comme « Comment l’as-tu vécu ? » et écoute avant de conseiller.',
  ),
  EmotionalDimension(
    id: 'communication',
    title: 'Emotional Communication', titleAr: 'التواصل العاطفي', titleFr: 'Communication émotionnelle',
    description: 'Expressing needs, listening and handling disagreement respectfully.',
    descriptionAr: 'التعبير عن الاحتياجات والاستماع والتعامل باحترام مع الاختلاف.',
    descriptionFr: 'Exprimer ses besoins, écouter et gérer les désaccords avec respect.',
    strength: 'You show useful habits for expressing needs and keeping conversations constructive.',
    strengthAr: 'تظهر إجاباتك عادات مفيدة للتعبير عن الاحتياجات والحفاظ على حوار بنّاء.',
    strengthFr: 'Tes réponses montrent des habitudes utiles pour exprimer tes besoins et garder un dialogue constructif.',
    growth: 'Clearer requests and more listening time may make difficult conversations easier.',
    growthAr: 'قد تجعل الطلبات الواضحة وإتاحة وقت أكبر للاستماع الحوارات الصعبة أسهل.',
    growthFr: 'Des demandes plus claires et davantage d’écoute peuvent faciliter les conversations difficiles.',
    recommendation: 'Try “I feel… when… because… and I would appreciate…” while leaving space for the other person.',
    recommendationAr: 'جرّب صيغة «أشعر بـ… عندما… لأن… وأقدّر لو…» مع ترك مساحة للطرف الآخر.',
    recommendationFr: 'Essaie « Je me sens… quand… parce que… et j’apprécierais… » en laissant aussi parler l’autre.',
  ),
];

const emotionalIntelligence30Questions = <EmotionalQuestion>[
  EmotionalQuestion(id:'ea01',dimension:'awareness',prompt:'I can usually identify what I am feeling while it is happening.',promptAr:'أستطيع غالباً تحديد ما أشعر به أثناء حدوثه.',promptFr:'Je peux généralement identifier ce que je ressens au moment où cela arrive.'),
  EmotionalQuestion(id:'ea02',dimension:'awareness',prompt:'I can tell the difference between feeling disappointed, worried and frustrated.',promptAr:'أستطيع التمييز بين خيبة الأمل والقلق والإحباط.',promptFr:'Je distingue la déception, l’inquiétude et la frustration.'),
  EmotionalQuestion(id:'ea03',dimension:'awareness',prompt:'I notice when my mood changes during the day.',promptAr:'ألاحظ تغير مزاجي خلال اليوم.',promptFr:'Je remarque les changements de mon humeur au cours de la journée.'),
  EmotionalQuestion(id:'ea04',dimension:'awareness',prompt:'I can often connect a feeling to something that happened or mattered to me.',promptAr:'أستطيع غالباً ربط شعور ما بحدث أو أمر مهم بالنسبة إلي.',promptFr:'Je peux souvent relier une émotion à un événement ou à quelque chose d’important pour moi.'),
  EmotionalQuestion(id:'ea05',dimension:'awareness',prompt:'I sometimes act on a feeling before I realise what it is.',promptAr:'أتصرف أحياناً بدافع شعور قبل أن أدرك ماهيته.',promptFr:'Il m’arrive d’agir sous le coup d’une émotion avant de comprendre ce que c’est.',reverseScored:true),
  EmotionalQuestion(id:'ea06',dimension:'awareness',prompt:'I can explain how a situation affected me emotionally.',promptAr:'أستطيع شرح التأثير العاطفي الذي تركه موقف ما عليّ.',promptFr:'Je peux expliquer l’effet émotionnel qu’une situation a eu sur moi.'),
  EmotionalQuestion(id:'ea07',dimension:'awareness',prompt:'I notice when I am masking a feeling instead of acknowledging it.',promptAr:'ألاحظ عندما أخفي شعوراً بدلاً من الاعتراف به.',promptFr:'Je remarque quand je cache une émotion au lieu de la reconnaître.'),
  EmotionalQuestion(id:'ea08',dimension:'awareness',prompt:'I find it difficult to describe my feelings in words.',promptAr:'أجد صعوبة في وصف مشاعري بالكلمات.',promptFr:'J’ai du mal à décrire mes émotions avec des mots.',reverseScored:true),

  EmotionalQuestion(id:'er01',dimension:'regulation',prompt:'When I feel upset, I can pause before deciding what to do.',promptAr:'عندما أنزعج، أستطيع التمهل قبل أن أقرر ما سأفعله.',promptFr:'Quand je suis contrarié, je peux faire une pause avant de décider quoi faire.'),
  EmotionalQuestion(id:'er02',dimension:'regulation',prompt:'I have a few healthy ways to settle myself when stress rises.',promptAr:'لدي بعض الطرق الصحية لتهدئة نفسي عندما يزداد التوتر.',promptFr:'J’ai quelques moyens sains de m’apaiser lorsque le stress augmente.'),
  EmotionalQuestion(id:'er03',dimension:'regulation',prompt:'A strong emotion usually controls my next action.',promptAr:'يسيطر شعور قوي عادةً على تصرفي التالي.',promptFr:'Une émotion forte contrôle généralement mon action suivante.',reverseScored:true),
  EmotionalQuestion(id:'er04',dimension:'regulation',prompt:'I can accept an uncomfortable feeling without needing to react immediately.',promptAr:'أستطيع تقبل شعور غير مريح دون الحاجة إلى التصرف فوراً.',promptFr:'Je peux accueillir une émotion inconfortable sans devoir réagir immédiatement.'),
  EmotionalQuestion(id:'er05',dimension:'regulation',prompt:'After a setback, I can gradually return my attention to what I can do next.',promptAr:'بعد تعثر ما، أستطيع تدريجياً إعادة تركيزي إلى ما يمكنني فعله لاحقاً.',promptFr:'Après un revers, je peux progressivement me recentrer sur ce que je peux faire ensuite.'),
  EmotionalQuestion(id:'er06',dimension:'regulation',prompt:'When I am frustrated, I find it hard to stop myself from reacting sharply.',promptAr:'عندما أشعر بالإحباط، يصعب عليّ منع نفسي من الرد بحدة.',promptFr:'Quand je suis frustré, j’ai du mal à éviter une réaction brusque.',reverseScored:true),
  EmotionalQuestion(id:'er07',dimension:'regulation',prompt:'I can change my approach when I notice that my current response is not helping.',promptAr:'أستطيع تغيير أسلوبي عندما ألاحظ أن استجابتي الحالية لا تساعد.',promptFr:'Je peux changer d’approche lorsque ma réaction actuelle ne m’aide pas.'),
  EmotionalQuestion(id:'er08',dimension:'regulation',prompt:'I give myself time to recover after an emotionally demanding moment.',promptAr:'أمنح نفسي وقتاً للتعافي بعد موقف مرهق عاطفياً.',promptFr:'Je me donne du temps pour récupérer après un moment émotionnellement éprouvant.'),

  EmotionalQuestion(id:'em01',dimension:'empathy',prompt:'I try to understand what might be behind another person’s reaction.',promptAr:'أحاول فهم ما قد يكون وراء رد فعل شخص آخر.',promptFr:'J’essaie de comprendre ce qui peut expliquer la réaction d’une autre personne.'),
  EmotionalQuestion(id:'em02',dimension:'empathy',prompt:'I can listen to someone’s experience even when it differs from mine.',promptAr:'أستطيع الاستماع إلى تجربة شخص حتى إن اختلفت عن تجربتي.',promptFr:'Je peux écouter l’expérience de quelqu’un même si elle diffère de la mienne.'),
  EmotionalQuestion(id:'em03',dimension:'empathy',prompt:'I check my assumptions instead of deciding that I know how someone feels.',promptAr:'أراجع افتراضاتي بدلاً من الجزم بأنني أعرف ما يشعر به الآخر.',promptFr:'Je vérifie mes suppositions au lieu de prétendre savoir ce que l’autre ressent.'),
  EmotionalQuestion(id:'em04',dimension:'empathy',prompt:'I sometimes dismiss another person’s feelings because I would react differently.',promptAr:'أتجاهل أحياناً مشاعر شخص آخر لأنني كنت سأتصرف بطريقة مختلفة.',promptFr:'Je minimise parfois les émotions d’autrui parce que j’aurais réagi autrement.',reverseScored:true),
  EmotionalQuestion(id:'em05',dimension:'empathy',prompt:'I can respect a feeling without agreeing with the choice someone made.',promptAr:'أستطيع احترام شعور شخص ما دون الموافقة على اختياره.',promptFr:'Je peux respecter une émotion sans approuver le choix de la personne.'),
  EmotionalQuestion(id:'em06',dimension:'empathy',prompt:'I notice when someone may need listening more than advice.',promptAr:'ألاحظ عندما يحتاج شخص إلى من يستمع إليه أكثر من حاجته إلى النصيحة.',promptFr:'Je remarque quand quelqu’un a davantage besoin d’écoute que de conseils.'),
  EmotionalQuestion(id:'em07',dimension:'empathy',prompt:'I make an effort to consider how my actions may affect others.',promptAr:'أحرص على التفكير في أثر أفعالي المحتمل على الآخرين.',promptFr:'Je fais l’effort de considérer l’effet possible de mes actes sur les autres.'),
  EmotionalQuestion(id:'em08',dimension:'empathy',prompt:'When someone disagrees with me, I struggle to imagine their point of view.',promptAr:'عندما يختلف معي شخص، أجد صعوبة في تخيل وجهة نظره.',promptFr:'Quand quelqu’un n’est pas d’accord avec moi, j’ai du mal à imaginer son point de vue.',reverseScored:true),

  EmotionalQuestion(id:'ec01',dimension:'communication',prompt:'I can express what I need without blaming the other person.',promptAr:'أستطيع التعبير عما أحتاج إليه دون إلقاء اللوم على الطرف الآخر.',promptFr:'Je peux exprimer mes besoins sans accuser l’autre personne.'),
  EmotionalQuestion(id:'ec02',dimension:'communication',prompt:'I listen to understand before preparing my reply.',promptAr:'أستمع كي أفهم قبل أن أجهز ردي.',promptFr:'J’écoute pour comprendre avant de préparer ma réponse.'),
  EmotionalQuestion(id:'ec03',dimension:'communication',prompt:'I can disagree while keeping my words respectful.',promptAr:'أستطيع الاختلاف مع الحفاظ على احترام كلماتي.',promptFr:'Je peux exprimer un désaccord tout en restant respectueux dans mes mots.'),
  EmotionalQuestion(id:'ec04',dimension:'communication',prompt:'I avoid important conversations because I worry they may become uncomfortable.',promptAr:'أتجنب الحوارات المهمة خوفاً من أن تصبح غير مريحة.',promptFr:'J’évite les conversations importantes par peur qu’elles deviennent inconfortables.',reverseScored:true),
  EmotionalQuestion(id:'ec05',dimension:'communication',prompt:'I can apologise for my part without taking responsibility for everything.',promptAr:'أستطيع الاعتذار عن دوري دون تحمل مسؤولية كل شيء.',promptFr:'Je peux m’excuser pour ma part sans porter toute la responsabilité.'),
  EmotionalQuestion(id:'ec06',dimension:'communication',prompt:'I ask questions when I am unsure what someone means.',promptAr:'أطرح أسئلة عندما لا أكون متأكداً مما يقصده شخص ما.',promptFr:'Je pose des questions lorsque je ne suis pas sûr de ce que quelqu’un veut dire.'),
  EmotionalQuestion(id:'ec07',dimension:'communication',prompt:'I can set a boundary clearly while remaining considerate.',promptAr:'أستطيع وضع حدود واضحة مع مراعاة مشاعر الآخرين.',promptFr:'Je peux poser une limite clairement tout en restant attentionné.'),
];

class EmotionalIntelligenceResult {
  const EmotionalIntelligenceResult(this.dimensionPercentages);
  final Map<String, int> dimensionPercentages;
  int get overall => (dimensionPercentages.values.reduce((a, b) => a + b) / dimensionPercentages.length).round();
  String get strongestDimension => dimensionPercentages.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  String get growthDimension => dimensionPercentages.entries.reduce((a, b) => a.value <= b.value ? a : b).key;
}

EmotionalIntelligenceResult assessEmotionalIntelligence30(List<int> answers) {
  if (answers.length != emotionalIntelligence30Questions.length ||
      answers.any((answer) => answer < 0 || answer > 3)) {
    throw ArgumentError('Expected 30 answers in the range 0..3.');
  }
  final scores = <String, List<int>>{
    for (final dimension in emotionalDimensions) dimension.id: <int>[],
  };
  for (var index = 0; index < answers.length; index++) {
    final question = emotionalIntelligence30Questions[index];
    final answer = question.reverseScored ? 3 - answers[index] : answers[index];
    scores[question.dimension]!.add(answer);
  }
  return EmotionalIntelligenceResult({
    for (final dimension in emotionalDimensions)
      dimension.id: ((scores[dimension.id]!.reduce((a, b) => a + b) /
                  (scores[dimension.id]!.length * 3)) *
              100)
          .round(),
  });
}
