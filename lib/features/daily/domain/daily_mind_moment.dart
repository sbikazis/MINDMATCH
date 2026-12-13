enum DailyMindStyle { explorer, observer, connector, architect, mixed }

class DailyMindCopy {
  const DailyMindCopy({required this.en, required this.ar, required this.fr});

  final String en;
  final String ar;
  final String fr;

  String forLanguage(String language) =>
      language == 'ar' ? ar : language == 'fr' ? fr : en;
}

class DailyMindMomentScenario {
  const DailyMindMomentScenario({
    required this.id,
    required this.title,
    required this.setup,
    required this.symbol,
  });

  final String id;
  final DailyMindCopy title;
  final DailyMindCopy setup;
  final String symbol;
}

class DailyMindMomentPrompt {
  const DailyMindMomentPrompt({
    required this.prompt,
    required this.options,
  });

  final DailyMindCopy prompt;
  final List<DailyMindCopy> options;
}

class DailyMindMomentProfile {
  const DailyMindMomentProfile({
    required this.title,
    required this.description,
    required this.reflection,
    required this.experiment,
  });

  final DailyMindCopy title;
  final DailyMindCopy description;
  final DailyMindCopy reflection;
  final DailyMindCopy experiment;
}

class DailyMindMomentOutcome {
  const DailyMindMomentOutcome({
    required this.style,
    required this.counts,
    required this.evidence,
  });

  final DailyMindStyle style;
  final List<int> counts;
  final List<int> evidence;

  bool get isMixed => style == DailyMindStyle.mixed;
}

const dailyMindMomentScenarios = <DailyMindMomentScenario>[
  DailyMindMomentScenario(
    id: 'mystery_invitation',
    symbol: '✦',
    title: DailyMindCopy(
      en: 'The invitation with no details',
      ar: 'دعوة بلا تفاصيل',
      fr: 'L’invitation mystérieuse',
    ),
    setup: DailyMindCopy(
      en: 'A friend invites you to a one-night event. The location is unfamiliar, the details are sealed, and the only clue says: “Come curious.”',
      ar: 'يدعوك صديق إلى حدث يقام لليلة واحدة. المكان غير مألوف، والتفاصيل مخفية، وكل ما تعرفه هو عبارة: «تعال بفضولك».',
      fr: 'Un ami t’invite à un événement d’une seule soirée. Le lieu est inconnu, les détails sont cachés et le seul indice dit : « Viens avec ta curiosité. »',
    ),
  ),
  DailyMindMomentScenario(
    id: 'folded_map',
    symbol: '⌖',
    title: DailyMindCopy(
      en: 'The map with one mark',
      ar: 'الخريطة ذات العلامة الواحدة',
      fr: 'La carte au repère unique',
    ),
    setup: DailyMindCopy(
      en: 'You find an old city map with one place circled. There is no name, no explanation, and sunset is getting closer.',
      ar: 'تعثر على خريطة قديمة للمدينة وعليها مكان محدد بدائرة. لا اسم ولا تفسير، والشمس تقترب من الغروب.',
      fr: 'Tu trouves une vieille carte de la ville avec un seul lieu entouré. Aucun nom, aucune explication, et le soleil se couche bientôt.',
    ),
  ),
  DailyMindMomentScenario(
    id: 'after_hours_studio',
    symbol: '✧',
    title: DailyMindCopy(
      en: 'The studio after hours',
      ar: 'المرسم بعد الإغلاق',
      fr: 'L’atelier après la fermeture',
    ),
    setup: DailyMindCopy(
      en: 'A creative studio opens its doors for one unexpected evening. One unfinished project is waiting, and you can take it in any direction.',
      ar: 'يفتح مرسم إبداعي أبوابه في أمسية غير متوقعة. هناك مشروع غير مكتمل ينتظرك، ويمكنك أن تأخذه في أي اتجاه.',
      fr: 'Un atelier créatif ouvre exceptionnellement pour une soirée. Un projet inachevé t’attend et tu peux lui donner la direction que tu veux.',
    ),
  ),
  DailyMindMomentScenario(
    id: 'midnight_train',
    symbol: '↗',
    title: DailyMindCopy(
      en: 'The train that changed its route',
      ar: 'القطار الذي غيّر مساره',
      fr: 'Le train qui change de voie',
    ),
    setup: DailyMindCopy(
      en: 'Your train stops at an unfamiliar station. A new route is announced, a few passengers are making plans, and you have time to choose.',
      ar: 'يتوقف قطارك في محطة لا تعرفها. يُعلن عن مسار جديد، وبعض المسافرين يضعون خططاً، وما زال لديك وقت للاختيار.',
      fr: 'Ton train s’arrête dans une gare inconnue. Un nouvel itinéraire est annoncé, quelques voyageurs s’organisent et tu as le temps de choisir.',
    ),
  ),
  DailyMindMomentScenario(
    id: 'neighbourhood_project',
    symbol: '⌘',
    title: DailyMindCopy(
      en: 'The neighbourhood project',
      ar: 'مشروع الحيّ',
      fr: 'Le projet du quartier',
    ),
    setup: DailyMindCopy(
      en: 'A neighbourhood is preparing a small festival. The plan is unfinished, people have different ideas, and one helpful decision could bring it together.',
      ar: 'يستعد الحي لتنظيم مهرجان صغير. الخطة لم تكتمل، والناس لديهم أفكار مختلفة، وقد يساعد قرار واحد في جمعها.',
      fr: 'Un quartier prépare un petit festival. Le plan est incomplet, les idées divergent et une bonne décision pourrait rassembler tout le monde.',
    ),
  ),
  DailyMindMomentScenario(
    id: 'museum_room',
    symbol: '◇',
    title: DailyMindCopy(
      en: 'One room after closing',
      ar: 'قاعة واحدة بعد الإغلاق',
      fr: 'Une salle après la fermeture',
    ),
    setup: DailyMindCopy(
      en: 'A museum offers you a quiet visit after closing, but only one room can stay open. You get to choose what kind of experience it becomes.',
      ar: 'يمنحك متحف فرصة لزيارة هادئة بعد الإغلاق، لكن يمكن إبقاء قاعة واحدة فقط مفتوحة. أنت من يختار طبيعة التجربة.',
      fr: 'Un musée te propose une visite tranquille après la fermeture, mais une seule salle peut rester ouverte. À toi de choisir l’expérience.',
    ),
  ),
  DailyMindMomentScenario(
    id: 'island_signal',
    symbol: '⌁',
    title: DailyMindCopy(
      en: 'A signal from the shore',
      ar: 'إشارة من الشاطئ',
      fr: 'Un signal depuis la rive',
    ),
    setup: DailyMindCopy(
      en: 'During a calm boat trip, you notice a signal from a small island. The group has time for one detour, but everyone sees a different possibility.',
      ar: 'خلال رحلة بحرية هادئة، تلاحظ إشارة من جزيرة صغيرة. لدى المجموعة وقت لتوقف واحد، لكن لكل شخص تصور مختلف.',
      fr: 'Pendant une sortie en bateau, tu remarques un signal venant d’une petite île. Le groupe peut faire un seul détour, mais chacun imagine autre chose.',
    ),
  ),
];

const dailyMindMomentPrompts = <DailyMindMomentPrompt>[
  DailyMindMomentPrompt(
    prompt: DailyMindCopy(
      en: 'As the moment begins, what pulls your attention first?',
      ar: 'مع بداية الموقف، ما أول ما يجذب انتباهك؟',
      fr: 'Au début de cette aventure, qu’est-ce qui attire ton attention ?',
    ),
    options: [
      DailyMindCopy(en: 'The clue that could open a new path.', ar: 'الإشارة التي قد تفتح طريقاً جديداً.', fr: 'L’indice qui pourrait ouvrir une nouvelle piste.'),
      DailyMindCopy(en: 'The small details others might miss.', ar: 'التفاصيل الصغيرة التي قد لا يلاحظها الآخرون.', fr: 'Les petits détails que les autres pourraient manquer.'),
      DailyMindCopy(en: 'The people and the mood around me.', ar: 'الأشخاص والأجواء من حولي.', fr: 'Les personnes et l’ambiance autour de moi.'),
      DailyMindCopy(en: 'How the pieces fit and where to begin.', ar: 'كيف ترتبط الأمور ومن أين أبدأ.', fr: 'Comment les éléments s’assemblent et par où commencer.'),
    ],
  ),
  DailyMindMomentPrompt(
    prompt: DailyMindCopy(
      en: 'A surprise changes the plan. What is your next move?',
      ar: 'تغيّر مفاجأةٌ الخطة. ما خطوتك التالية؟',
      fr: 'Un imprévu change le plan. Quelle est ta prochaine étape ?',
    ),
    options: [
      DailyMindCopy(en: 'Follow the unexpected lead and see where it goes.', ar: 'أتبع المسار المفاجئ وأرى إلى أين يقودني.', fr: 'Je suis cette piste inattendue pour voir où elle mène.'),
      DailyMindCopy(en: 'Pause, look closer, and understand what changed.', ar: 'أتوقف قليلاً، وألاحظ ما تغيّر لأفهمه.', fr: 'Je fais une pause pour observer et comprendre le changement.'),
      DailyMindCopy(en: 'Check how everyone else feels about the change.', ar: 'أعرف كيف ينظر الآخرون إلى هذا التغيير.', fr: 'Je demande aux autres ce qu’ils pensent de ce changement.'),
      DailyMindCopy(en: 'Rework the plan so the next step is clear.', ar: 'أعيد ترتيب الخطة كي تصبح الخطوة التالية واضحة.', fr: 'Je réorganise le plan pour clarifier la prochaine étape.'),
    ],
  ),
  DailyMindMomentPrompt(
    prompt: DailyMindCopy(
      en: 'When the moment ends, what would make it feel worthwhile?',
      ar: 'عندما ينتهي الموقف، ما الذي سيجعله تجربة تستحق؟',
      fr: 'À la fin, qu’est-ce qui rendrait cette expérience mémorable ?',
    ),
    options: [
      DailyMindCopy(en: 'Discovering something I did not expect.', ar: 'اكتشاف شيء لم أكن أتوقعه.', fr: 'Découvrir quelque chose que je n’attendais pas.'),
      DailyMindCopy(en: 'Understanding what was really happening.', ar: 'فهم ما كان يحدث بالفعل.', fr: 'Comprendre ce qui se passait réellement.'),
      DailyMindCopy(en: 'Sharing a moment that brings people closer.', ar: 'مشاركة لحظة تقرّب الناس من بعضهم.', fr: 'Partager un moment qui rapproche les gens.'),
      DailyMindCopy(en: 'Turning an idea into something that happened.', ar: 'تحويل فكرة إلى شيء تحقق فعلاً.', fr: 'Transformer une idée en quelque chose de concret.'),
    ],
  ),
];

const dailyMindMomentProfiles = <DailyMindStyle, DailyMindMomentProfile>{
  DailyMindStyle.explorer: DailyMindMomentProfile(
    title: DailyMindCopy(en: 'The Curious Explorer', ar: 'المستكشف الفضولي', fr: 'L’explorateur curieux'),
    description: DailyMindCopy(
      en: 'In this story, you leaned toward possibility. New clues and unexpected paths seemed more inviting than staying with the original plan. Your choices suggest that discovery was a big part of what made this moment interesting.',
      ar: 'في هذه القصة، مِلت إلى الاحتمالات. بدت لك الإشارات الجديدة والطرق غير المتوقعة أكثر جاذبية من الالتزام بالخطة الأولى. توحي اختياراتك بأن الاكتشاف كان جزءاً مهماً مما جعل الموقف ممتعاً.',
      fr: 'Dans cette histoire, tu t’es tourné vers les possibilités. Les nouveaux indices et les chemins inattendus semblaient plus attirants que le plan initial. Tes choix suggèrent que la découverte a rendu ce moment intéressant.',
    ),
    reflection: DailyMindCopy(en: 'What would you explore if you allowed yourself to begin without knowing the ending?', ar: 'ما الشيء الذي قد تستكشفه لو سمحت لنفسك بالبدء دون معرفة النهاية؟', fr: 'Qu’explorerais-tu si tu acceptais de commencer sans connaître la fin ?'),
    experiment: DailyMindCopy(en: 'Choose one unfamiliar idea, place, or activity and give it fifteen curious minutes.', ar: 'اختر فكرة أو مكاناً أو نشاطاً غير مألوف، وامنحه خمس عشرة دقيقة من الفضول.', fr: 'Choisis une idée, un lieu ou une activité inconnue et consacre-lui quinze minutes de curiosité.'),
  ),
  DailyMindStyle.observer: DailyMindMomentProfile(
    title: DailyMindCopy(en: 'The Thoughtful Observer', ar: 'الملاحظ المتأمل', fr: 'L’observateur attentif'),
    description: DailyMindCopy(
      en: 'In this story, you leaned toward understanding before acting. Details, context, and a clearer picture mattered to your choices. That can be useful when a situation is unfamiliar or changing quickly.',
      ar: 'في هذه القصة، مِلت إلى الفهم قبل التصرف. كانت التفاصيل والسياق وتكوين صورة أوضح عناصر مهمة في اختياراتك. وقد يكون هذا مفيداً عندما يكون الموقف جديداً أو سريع التغير.',
      fr: 'Dans cette histoire, tu as privilégié la compréhension avant l’action. Les détails, le contexte et une vision plus claire ont compté dans tes choix. Cela peut être utile face à une situation nouvelle ou changeante.',
    ),
    reflection: DailyMindCopy(en: 'When does taking a closer look help you, and when might it be worth trying before everything is clear?', ar: 'متى يساعدك التمهل والملاحظة، ومتى قد يكون من المفيد أن تجرب قبل أن تتضح كل الأمور؟', fr: 'Quand prendre le temps d’observer t’aide-t-il, et quand pourrais-tu essayer avant que tout soit clair ?'),
    experiment: DailyMindCopy(en: 'Notice one small detail today, then turn it into a question or a tiny experiment.', ar: 'لاحظ تفصيلاً صغيراً اليوم، ثم حوّله إلى سؤال أو تجربة بسيطة.', fr: 'Remarque un petit détail aujourd’hui, puis transforme-le en question ou en petite expérience.'),
  ),
  DailyMindStyle.connector: DailyMindMomentProfile(
    title: DailyMindCopy(en: 'The People Connector', ar: 'صانع الروابط', fr: 'Le créateur de liens'),
    description: DailyMindCopy(
      en: 'In this story, you paid attention to the people sharing the moment. Their perspectives and the feeling of doing something together influenced your choices. The experience mattered as much as the destination.',
      ar: 'في هذه القصة، انتبهت إلى الأشخاص الذين يشاركونك الموقف. أثرت وجهات نظرهم والشعور بإنجاز شيء معاً في اختياراتك. بدت التجربة المشتركة مهمة بقدر أهمية النتيجة.',
      fr: 'Dans cette histoire, tu as prêté attention aux personnes qui partageaient ce moment. Leurs points de vue et le plaisir d’agir ensemble ont influencé tes choix. L’expérience comptait autant que le résultat.',
    ),
    reflection: DailyMindCopy(en: 'Who might see this situation differently, and what could you learn by hearing their view?', ar: 'من قد يرى هذا الموقف بطريقة مختلفة، وماذا يمكنك أن تتعلم من الاستماع إلى وجهة نظره؟', fr: 'Qui pourrait voir cette situation autrement, et qu’apprendrais-tu en écoutant son point de vue ?'),
    experiment: DailyMindCopy(en: 'Invite someone into a small decision today and compare what each of you noticed.', ar: 'أشرك شخصاً في قرار بسيط اليوم، ثم قارنا ما لاحظه كل منكما.', fr: 'Invite quelqu’un à participer à une petite décision aujourd’hui et comparez vos observations.'),
  ),
  DailyMindStyle.architect: DailyMindMomentProfile(
    title: DailyMindCopy(en: 'The Calm Architect', ar: 'المخطط الهادئ', fr: 'L’architecte posé'),
    description: DailyMindCopy(
      en: 'In this story, you leaned toward creating a workable path. Organizing the moving pieces and making the next step clear seemed satisfying. You helped the moment move from possibility toward action.',
      ar: 'في هذه القصة، مِلت إلى بناء مسار قابل للتنفيذ. بدا تنظيم العناصر المتغيرة وتوضيح الخطوة التالية أمراً مُرضياً. لقد ساعدت الموقف على الانتقال من الاحتمالات إلى الفعل.',
      fr: 'Dans cette histoire, tu as privilégié la construction d’un chemin concret. Organiser les éléments et clarifier la prochaine étape semblait satisfaisant. Tu as aidé le moment à passer des possibilités à l’action.',
    ),
    reflection: DailyMindCopy(en: 'What small plan could help an idea you care about become real?', ar: 'ما الخطة الصغيرة التي قد تساعد فكرة تهمك على أن تصبح واقعاً؟', fr: 'Quel petit plan pourrait aider une idée qui te tient à cœur à devenir réelle ?'),
    experiment: DailyMindCopy(en: 'Pick one idea and define only its next clear, manageable step.', ar: 'اختر فكرة واحدة وحدد لها خطوة تالية واضحة ويمكن تنفيذها.', fr: 'Choisis une idée et définis seulement sa prochaine étape, claire et réalisable.'),
  ),
  DailyMindStyle.mixed: DailyMindMomentProfile(
    title: DailyMindCopy(en: 'The Flexible Pathfinder', ar: 'المستكشف المرن', fr: 'Le parcours flexible'),
    description: DailyMindCopy(
      en: 'Your choices moved between different approaches instead of following one route. You may have been responding to each part of the story on its own terms. That variety is the most interesting signal in this round.',
      ar: 'تنقلت اختياراتك بين أساليب مختلفة بدلاً من اتباع مسار واحد. ربما كنت تتعامل مع كل جزء من القصة بحسب ما يتطلبه. وهذا التنوع هو أكثر ما يميز اختياراتك في هذه الجولة.',
      fr: 'Tes choix ont alterné entre plusieurs approches au lieu de suivre une seule voie. Tu as peut-être répondu à chaque étape selon son contexte. Cette variété est le signal le plus intéressant de cette partie.',
    ),
    reflection: DailyMindCopy(en: 'Which of these approaches would you like to use more often in a real situation?', ar: 'أيّ من هذه الأساليب تود استخدامه أكثر في موقف واقعي؟', fr: 'Laquelle de ces approches aimerais-tu utiliser davantage dans une situation réelle ?'),
    experiment: DailyMindCopy(en: 'Try approaching one familiar task in a different way just to see what changes.', ar: 'جرّب التعامل مع مهمة مألوفة بطريقة مختلفة، ولاحظ ما الذي يتغير.', fr: 'Essaie d’aborder une tâche familière autrement et observe ce qui change.'),
  ),
};

DailyMindMomentScenario dailyMindMomentFor(DateTime date) {
  final day = DateTime.utc(date.year, date.month, date.day)
      .difference(DateTime.utc(2024, 1, 1))
      .inDays;
  final index = ((day % dailyMindMomentScenarios.length) +
          dailyMindMomentScenarios.length) %
      dailyMindMomentScenarios.length;
  return dailyMindMomentScenarios[index];
}

DailyMindMomentOutcome assessDailyMindMoment(List<int> answers) {
  if (answers.length != dailyMindMomentPrompts.length ||
      answers.any((answer) => answer < 0 || answer > 3)) {
    throw ArgumentError('A daily moment requires exactly three valid choices.');
  }
  final counts = List<int>.filled(4, 0);
  for (final answer in answers) {
    counts[answer]++;
  }
  final highest = counts.reduce((a, b) => a > b ? a : b);
  final style = highest >= 2
      ? DailyMindStyle.values[counts.indexOf(highest)]
      : DailyMindStyle.mixed;
  return DailyMindMomentOutcome(
    style: style,
    counts: List<int>.unmodifiable(counts),
    evidence: List<int>.unmodifiable(answers),
  );
}

DailyMindMomentProfile dailyMindMomentProfile(DailyMindStyle style) =>
    dailyMindMomentProfiles[style]!;
