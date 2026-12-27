class MindMysteryCopy {
  const MindMysteryCopy({required this.en, required this.ar, required this.fr});

  final String en;
  final String ar;
  final String fr;

  String forLanguage(String language) =>
      language == 'ar' ? ar : language == 'fr' ? fr : en;
}

class MindMysteryPuzzle {
  const MindMysteryPuzzle({
    required this.id,
    required this.title,
    required this.prompt,
    required this.hint,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });

  final String id;
  final MindMysteryCopy title;
  final MindMysteryCopy prompt;
  final MindMysteryCopy hint;
  final List<MindMysteryCopy> options;
  final int answerIndex;
  final MindMysteryCopy explanation;
}

const mindMysteryPuzzles = <MindMysteryPuzzle>[
  MindMysteryPuzzle(
    id: 'number_pattern',
    title: MindMysteryCopy(en: 'The growing pattern', ar: 'النمط المتنامي', fr: 'La suite grandissante'),
    prompt: MindMysteryCopy(
      en: 'Which number comes next? 2, 6, 12, 20, 30, …',
      ar: 'ما العدد التالي في هذه السلسلة؟ 2، 6، 12، 20، 30، …',
      fr: 'Quel nombre vient ensuite ? 2, 6, 12, 20, 30, …',
    ),
    hint: MindMysteryCopy(
      en: 'Look at the differences between neighbouring numbers.',
      ar: 'لاحظ الفروق بين كل عدد والذي يليه.',
      fr: 'Observe les écarts entre deux nombres consécutifs.',
    ),
    options: [
      MindMysteryCopy(en: '36', ar: '36', fr: '36'),
      MindMysteryCopy(en: '40', ar: '40', fr: '40'),
      MindMysteryCopy(en: '42', ar: '42', fr: '42'),
      MindMysteryCopy(en: '44', ar: '44', fr: '44'),
    ],
    answerIndex: 2,
    explanation: MindMysteryCopy(
      en: 'The differences are 4, 6, 8 and 10. The next difference is 12, so 30 + 12 = 42.',
      ar: 'الفروق هي 4 ثم 6 ثم 8 ثم 10. الفرق التالي هو 12، لذلك 30 + 12 = 42.',
      fr: 'Les écarts sont 4, 6, 8 puis 10. Le suivant est 12 : 30 + 12 = 42.',
    ),
  ),
  MindMysteryPuzzle(
    id: 'map_riddle',
    title: MindMysteryCopy(en: 'A world without houses', ar: 'عالم بلا منازل', fr: 'Un monde sans maisons'),
    prompt: MindMysteryCopy(
      en: 'I have cities but no houses, forests but no trees, and rivers but no water. What am I?',
      ar: 'لدي مدن بلا منازل، وغابات بلا أشجار، وأنهار بلا ماء. ما أنا؟',
      fr: 'J’ai des villes sans maisons, des forêts sans arbres et des rivières sans eau. Qui suis-je ?',
    ),
    hint: MindMysteryCopy(
      en: 'You can fold me, unfold me, and use me to find a route.',
      ar: 'يمكنك طيّي وفتحي واستخدامي للعثور على طريق.',
      fr: 'On peut me plier, me déplier et m’utiliser pour trouver un chemin.',
    ),
    options: [
      MindMysteryCopy(en: 'A painting', ar: 'لوحة فنية', fr: 'Un tableau'),
      MindMysteryCopy(en: 'A map', ar: 'خريطة', fr: 'Une carte'),
      MindMysteryCopy(en: 'A storybook', ar: 'كتاب قصص', fr: 'Un livre d’histoires'),
      MindMysteryCopy(en: 'A globe lamp', ar: 'مصباح كروي', fr: 'Une lampe globe'),
    ],
    answerIndex: 1,
    explanation: MindMysteryCopy(
      en: 'A map represents cities, forests and rivers with symbols, but it does not contain the real places.',
      ar: 'الخريطة تمثل المدن والغابات والأنهار بالرموز، لكنها لا تحتوي على الأماكن الحقيقية نفسها.',
      fr: 'Une carte représente les villes, forêts et rivières avec des symboles, sans contenir les lieux réels.',
    ),
  ),
  MindMysteryPuzzle(
    id: 'footsteps',
    title: MindMysteryCopy(en: 'The trail you leave', ar: 'الأثر الذي تتركه', fr: 'La trace que tu laisses'),
    prompt: MindMysteryCopy(
      en: 'The more you take, the more you leave behind. What are they?',
      ar: 'كلما أخذت منها أكثر، تركت وراءك أكثر. ما هي؟',
      fr: 'Plus tu en prends, plus tu en laisses derrière toi. Que sont-elles ?',
    ),
    hint: MindMysteryCopy(
      en: 'Think about what appears as you walk.',
      ar: 'فكر فيما يظهر أثناء المشي.',
      fr: 'Pense à ce qui apparaît lorsque tu marches.',
    ),
    options: [
      MindMysteryCopy(en: 'Photographs', ar: 'الصور', fr: 'Des photos'),
      MindMysteryCopy(en: 'Footsteps', ar: 'خطوات الأقدام', fr: 'Des pas'),
      MindMysteryCopy(en: 'Coins', ar: 'العملات', fr: 'Des pièces'),
      MindMysteryCopy(en: 'Questions', ar: 'الأسئلة', fr: 'Des questions'),
    ],
    answerIndex: 1,
    explanation: MindMysteryCopy(
      en: 'Each step you take leaves another footprint or trace behind you.',
      ar: 'كل خطوة تخطوها تترك أثراً جديداً خلفك.',
      fr: 'Chaque pas que tu fais laisse une nouvelle empreinte derrière toi.',
    ),
  ),
  MindMysteryPuzzle(
    id: 'piano_keys',
    title: MindMysteryCopy(en: 'Keys without locks', ar: 'مفاتيح بلا أقفال', fr: 'Des touches sans serrures'),
    prompt: MindMysteryCopy(
      en: 'I have many keys but open no locks. I have space but no room. You can enter, but cannot go outside. What am I?',
      ar: 'لدي مفاتيح كثيرة لكنها لا تفتح أقفالاً، ومسافة لكنها ليست غرفة. يمكنك الضغط على Enter لكن لا يمكنك الخروج إلى الخارج. ما أنا؟',
      fr: 'J’ai beaucoup de touches mais aucune serrure à ouvrir. Il y a une touche Espace et une touche Entrée. Que suis-je ?',
    ),
    hint: MindMysteryCopy(
      en: 'You use me to write messages on a computer.',
      ar: 'تستخدمني لكتابة الرسائل على الحاسوب.',
      fr: 'Tu m’utilises pour écrire sur un ordinateur.',
    ),
    options: [
      MindMysteryCopy(en: 'A keyboard', ar: 'لوحة مفاتيح', fr: 'Un clavier'),
      MindMysteryCopy(en: 'A piano', ar: 'بيانو', fr: 'Un piano'),
      MindMysteryCopy(en: 'A library', ar: 'مكتبة', fr: 'Une bibliothèque'),
      MindMysteryCopy(en: 'A toolbox', ar: 'صندوق أدوات', fr: 'Une boîte à outils'),
    ],
    answerIndex: 0,
    explanation: MindMysteryCopy(
      en: 'A computer keyboard has keys, a Space bar and an Enter key, but none of them are physical doors.',
      ar: 'لوحة مفاتيح الحاسوب تحتوي على أزرار ومفتاح للمسافة وآخر للإدخال، لكنها لا تفتح أبواباً حقيقية.',
      fr: 'Un clavier possède des touches, une barre Espace et une touche Entrée, mais aucune porte réelle.',
    ),
  ),
  MindMysteryPuzzle(
    id: 'all_months',
    title: MindMysteryCopy(en: 'The shortest month?', ar: 'أقصر الشهور؟', fr: 'Le mois le plus court ?'),
    prompt: MindMysteryCopy(
      en: 'How many months in a year have at least 28 days?',
      ar: 'كم شهراً في السنة يحتوي على 28 يوماً على الأقل؟',
      fr: 'Combien de mois dans une année ont au moins 28 jours ?',
    ),
    hint: MindMysteryCopy(
      en: 'Read the words “at least” carefully.',
      ar: 'انتبه جيداً لعبارة «على الأقل».',
      fr: 'Lis attentivement les mots « au moins ».',
    ),
    options: [
      MindMysteryCopy(en: '1', ar: '1', fr: '1'),
      MindMysteryCopy(en: '2', ar: '2', fr: '2'),
      MindMysteryCopy(en: '6', ar: '6', fr: '6'),
      MindMysteryCopy(en: '12', ar: '12', fr: '12'),
    ],
    answerIndex: 3,
    explanation: MindMysteryCopy(
      en: 'Every month has at least 28 days. February has 28 or 29, and all other months have more.',
      ar: 'كل شهور السنة تحتوي على 28 يوماً على الأقل. فبراير 28 أو 29 يوماً، وبقية الشهور أطول.',
      fr: 'Tous les mois ont au moins 28 jours. Février en a 28 ou 29, les autres en ont davantage.',
    ),
  ),
];

MindMysteryPuzzle mindMysteryFor(DateTime date) {
  final dayNumber = DateTime.utc(date.year, date.month, date.day)
      .difference(DateTime.utc(2025, 1, 1))
      .inDays;
  final index = ((dayNumber % mindMysteryPuzzles.length) +
          mindMysteryPuzzles.length) %
      mindMysteryPuzzles.length;
  return mindMysteryPuzzles[index];
}
