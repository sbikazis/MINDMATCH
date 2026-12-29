import 'dart:convert';

enum StorySignal { curiosity, courage, care }

extension StorySignalId on StorySignal {
  String get id => name;

  static StorySignal? fromId(String? value) {
    for (final signal in StorySignal.values) {
      if (signal.id == value) return signal;
    }
    return null;
  }
}

class StoryCopy {
  const StoryCopy(this.en, this.ar, this.fr);

  final String en;
  final String ar;
  final String fr;

  String resolve(String language) => switch (language) {
    'ar' => ar,
    'fr' => fr,
    _ => en,
  };
}

class StorySeed {
  const StorySeed({
    required this.id,
    required this.title,
    required this.premise,
    required this.world,
    required this.mystery,
    required this.companion,
    required this.goal,
  });

  final String id;
  final StoryCopy title;
  final StoryCopy premise;
  final StoryCopy world;
  final StoryCopy mystery;
  final StoryCopy companion;
  final StoryCopy goal;
}

class StoryChoice {
  const StoryChoice({
    required this.id,
    required this.signal,
    required this.title,
    required this.description,
  });

  final String id;
  final StorySignal signal;
  final String title;
  final String description;
}

class StoryScene {
  const StoryScene({
    required this.index,
    required this.title,
    required this.narrative,
    required this.imageAsset,
    required this.choices,
  });

  final int index;
  final String title;
  final String narrative;
  final String imageAsset;
  final List<StoryChoice> choices;
}

class StoryBeat {
  const StoryBeat({required this.title, required this.narrative});

  final StoryCopy title;
  final StoryCopy narrative;
}

const storyDecisionBeats = <StoryBeat>[
  StoryBeat(
    title: StoryCopy('The first signal', 'الإشارة الأولى', 'Le premier signal'),
    narrative: StoryCopy(
      'A signal interrupts the quiet of {world}. It carries a detail connected to {mystery}, and you realise that ignoring it will not make it disappear.',
      'تقطع إشارة غريبة هدوء {world}. تحمل تفصيلاً مرتبطاً بـ{mystery}، وتدرك أن تجاهلها لن يجعلها تختفي.',
      'Un signal trouble le calme de {world}. Il contient un indice lié à {mystery}, et tu comprends que l’ignorer ne le fera pas disparaître.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('A detail out of place', 'تفصيل في غير مكانه', 'Un détail déplacé'),
    narrative: StoryCopy(
      'A familiar object has been moved. Its position challenges the first explanation you heard, while the next clue seems to point toward {goal}.',
      'انتقل شيء مألوف من مكانه. موضعه يناقض التفسير الأول الذي سمعته، بينما يبدو أن الدليل التالي يقود نحو {goal}.',
      'Un objet familier a changé de place. Sa position contredit la première explication entendue, tandis que le prochain indice semble mener vers {goal}.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('An unexpected witness', 'شاهد غير متوقع', 'Un témoin inattendu'),
    narrative: StoryCopy(
      '{companion} appears with a version of events that nobody has mentioned. Their account may help, but it also raises a difficult question about trust.',
      'يظهر {companion} برواية لم يذكرها أحد من قبل. قد تساعدك شهادته، لكنها تثير سؤالاً صعباً حول الثقة.',
      '{companion} arrive avec une version des faits que personne n’a évoquée. Son témoignage peut aider, mais soulève une question délicate sur la confiance.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('Two conflicting accounts', 'روايتان متعارضتان', 'Deux récits contradictoires'),
    narrative: StoryCopy(
      'Two pieces of evidence cannot both be true. You have to decide what deserves another look before the disagreement spreads through {world}.',
      'لا يمكن أن يكون الدليلان صحيحين معاً. عليك أن تقرر ما يستحق إعادة الفحص قبل أن ينتشر الخلاف في {world}.',
      'Deux éléments de preuve ne peuvent pas être vrais en même temps. Tu dois choisir ce qui mérite un nouvel examen avant que le désaccord ne se répande dans {world}.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('The cost of waiting', 'ثمن الانتظار', 'Le prix de l’attente'),
    narrative: StoryCopy(
      'The situation changes while you think. A small delay puts {goal} at risk, but a rushed move could close another door for good.',
      'يتغير الموقف أثناء تفكيرك. يعرّض التأخير {goal} للخطر، لكن التسرع قد يغلق باباً آخر إلى الأبد.',
      'La situation évolue pendant que tu réfléchis. Un léger retard menace {goal}, mais une décision précipitée pourrait fermer une autre porte définitivement.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('A door left open', 'باب تُرك مفتوحاً', 'Une porte restée ouverte'),
    narrative: StoryCopy(
      'You discover a route that was deliberately left available. It leads deeper into {world}, where the truth about {mystery} may be waiting.',
      'تكتشف طريقاً تُرك مفتوحاً عن قصد. يقودك إلى أعماق {world}، حيث قد تنتظرك حقيقة {mystery}.',
      'Tu découvres un passage laissé ouvert volontairement. Il mène plus loin dans {world}, où la vérité sur {mystery} t’attend peut-être.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('A fragile clue', 'دليل هش', 'Un indice fragile'),
    narrative: StoryCopy(
      'The next clue could be lost if handled carelessly. {companion} asks you to slow down, while the clock gives you a reason not to.',
      'قد يضيع الدليل التالي إذا تعاملت معه بلا حذر. يطلب منك {companion} التمهل، بينما يمنحك الوقت سبباً للتسرع.',
      'Le prochain indice risque de disparaître s’il est manipulé sans précaution. {companion} te demande de ralentir, mais le temps te pousse à agir.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('A promise under pressure', 'وعد تحت الضغط', 'Une promesse sous pression'),
    narrative: StoryCopy(
      'Someone reminds you of a promise made before this journey began. Keeping it may change your route, but breaking it could cost more than time.',
      'يذكّرك أحدهم بوعد قطعته قبل بداية هذه الرحلة. الوفاء به قد يغيّر طريقك، لكن التخلي عنه قد يكلّفك أكثر من الوقت.',
      'Quelqu’un te rappelle une promesse faite avant le début du voyage. La tenir peut changer ton itinéraire, mais la rompre pourrait coûter bien plus que du temps.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('The wrong shortcut', 'الطريق المختصر الخاطئ', 'Le mauvais raccourci'),
    narrative: StoryCopy(
      'A shortcut appears to solve everything. Then you notice what it leaves behind: a missing detail, an unheard voice, or a risk nobody has accepted.',
      'يبدو أن طريقاً مختصراً سيحل كل شيء. ثم تلاحظ ما يتركه خلفه: تفصيلاً مفقوداً، أو صوتاً لم يُسمع، أو مخاطرة لم يقبلها أحد.',
      'Un raccourci semble tout résoudre. Puis tu remarques ce qu’il laisse derrière lui : un détail manquant, une voix ignorée ou un risque que personne n’a accepté.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('A truth withheld', 'حقيقة مخفية', 'Une vérité retenue'),
    narrative: StoryCopy(
      '{companion} finally admits that part of the story has been hidden. The missing piece changes how you understand {mystery}, but not everyone is ready to hear it.',
      'يعترف {companion} أخيراً بأن جزءاً من الحكاية ظل مخفياً. تغيّر الحقيقة الناقصة فهمك لـ{mystery}، لكن ليس الجميع مستعداً لسماعها.',
      '{companion} avoue enfin qu’une partie de l’histoire a été cachée. Cet élément change ta compréhension de {mystery}, mais tout le monde n’est pas prêt à l’entendre.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('An unexpected ally', 'حليف غير متوقع', 'Un allié inattendu'),
    narrative: StoryCopy(
      'A person you barely noticed offers help. Their knowledge could bring you closer to {goal}, but accepting it means sharing responsibility.',
      'يعرض شخص لم تنتبه إليه كثيراً مساعدته. قد تقرّبك خبرته من {goal}، لكن قبولها يعني تقاسم المسؤولية.',
      'Une personne que tu avais à peine remarquée propose son aide. Son savoir peut te rapprocher de {goal}, mais l’accepter signifie partager la responsabilité.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('A difficult trade', 'مقايضة صعبة', 'Un échange difficile'),
    narrative: StoryCopy(
      'There is not enough time or information to protect every possibility. Whatever you choose to preserve will shape what remains of the journey.',
      'لا يوجد وقت أو معلومات كافية لحماية كل الاحتمالات. ما ستختار الحفاظ عليه سيحدد ما تبقى من الرحلة.',
      'Il n’y a ni assez de temps ni assez d’informations pour préserver toutes les possibilités. Ce que tu choisiras de protéger façonnera la suite du voyage.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('The moment of doubt', 'لحظة شك', 'Le moment du doute'),
    narrative: StoryCopy(
      'Your strongest assumption begins to weaken. The answer may be simpler than you thought, or more complicated than you hoped.',
      'يبدأ أقوى افتراضاتك في التراجع. قد تكون الإجابة أبسط مما توقعت، أو أعقد مما تمنيت.',
      'Ton hypothèse la plus solide commence à vaciller. La réponse est peut-être plus simple que tu ne le pensais, ou plus complexe que tu ne l’espérais.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('A pattern emerges', 'ظهور نمط', 'Un schéma se dessine'),
    narrative: StoryCopy(
      'Separate moments begin to connect. You can now see how {mystery}, {companion}, and the first signal may belong to the same story.',
      'تبدأ اللحظات المتفرقة في الترابط. تستطيع الآن رؤية كيف قد تكون {mystery} و{companion} والإشارة الأولى أجزاءً من الحكاية نفسها.',
      'Des moments isolés commencent à se relier. Tu vois maintenant comment {mystery}, {companion} et le premier signal pourraient appartenir à la même histoire.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('The last safe option', 'آخر خيار آمن', 'La dernière option sûre'),
    narrative: StoryCopy(
      'A safe exit is still possible, but it would leave the central question unanswered. Staying means accepting that the next decision may change everything.',
      'ما زال الخروج بأمان ممكناً، لكنه سيترك السؤال الأساسي بلا جواب. البقاء يعني قبول أن القرار التالي قد يغيّر كل شيء.',
      'Une sortie sans danger reste possible, mais elle laisserait la question centrale sans réponse. Rester signifie accepter que la prochaine décision puisse tout changer.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('A choice with consequences', 'اختيار له عواقب', 'Un choix aux conséquences réelles'),
    narrative: StoryCopy(
      'The people around you respond to the path you have taken. Some trust you more; others need proof that your next move will not leave them behind.',
      'يتفاعل من حولك مع الطريق الذي اخترته. يثق بك بعضهم أكثر، بينما يحتاج آخرون إلى دليل على أن خطوتك التالية لن تتركهم خلفك.',
      'Les personnes autour de toi réagissent au chemin suivi. Certaines te font davantage confiance ; d’autres veulent la preuve que ton prochain choix ne les abandonnera pas.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('The final approach', 'الاقتراب الأخير', 'L’approche finale'),
    narrative: StoryCopy(
      'You reach the place where the pieces of {mystery} come together. There is one final obstacle between you and {goal}.',
      'تصل إلى المكان الذي تلتقي فيه خيوط {mystery}. بقي عائق أخير يفصلك عن {goal}.',
      'Tu arrives à l’endroit où les éléments de {mystery} se rejoignent. Un dernier obstacle te sépare de {goal}.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('The hidden truth', 'الحقيقة المستترة', 'La vérité cachée'),
    narrative: StoryCopy(
      'The hidden truth is finally visible. It is not quite the answer you expected, and it asks you to reconsider what matters most.',
      'أصبحت الحقيقة المخفية واضحة أخيراً. إنها ليست الإجابة التي توقعتها تماماً، وتدعوك إلى إعادة التفكير فيما يهم حقاً.',
      'La vérité cachée apparaît enfin. Elle ne correspond pas tout à fait à ce que tu attendais et t’invite à revoir ce qui compte vraiment.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('One last chance', 'فرصة أخيرة', 'Une dernière chance'),
    narrative: StoryCopy(
      'There is time for one more action before the moment passes. {companion} looks to you, not for certainty, but for a decision you can stand behind.',
      'تبقت فرصة واحدة قبل أن تضيع اللحظة. ينظر إليك {companion}، لا بحثاً عن اليقين، بل عن قرار تستطيع تحمّل مسؤوليته.',
      'Il reste une seule action possible avant que l’instant ne passe. {companion} se tourne vers toi, non pour obtenir une certitude, mais une décision que tu pourras assumer.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('The defining decision', 'القرار الحاسم', 'La décision décisive'),
    narrative: StoryCopy(
      'Everything you noticed, protected, and dared to do has led here. Decide what kind of ending {world} will remember.',
      'كل ما لاحظته وحميته وجرؤت على فعله قادك إلى هنا. قرر أي نهاية ستتذكرها {world}.',
      'Tout ce que tu as remarqué, protégé et osé faire t’a conduit ici. Décide quelle fin {world} gardera en mémoire.',
    ),
  ),
  StoryBeat(
    title: StoryCopy('The remembered path', 'المسار الذي سيُتذكّر', 'Le chemin qui restera'),
    narrative: StoryCopy(
      'The journey ends, but the consequences remain. {companion} asks what you want {world} to remember about the choice you made.',
      'تنتهي الرحلة، لكن تبقى عواقبها. يسأل {companion} ماذا تريد لـ{world} أن تتذكره عن اختيارك.',
      'Le voyage prend fin, mais les conséquences demeurent. {companion} te demande ce que tu veux que {world} retienne de ton choix.',
    ),
  ),
];

const _curiosityChoiceTitle = StoryCopy('Investigate the clue', 'تحرَّ عن الدليل', 'Examiner l’indice');
const _courageChoiceTitle = StoryCopy('Take the bold step', 'اتخذ الخطوة الجريئة', 'Oser franchir le pas');
const _careChoiceTitle = StoryCopy('Look after the people involved', 'اعتنِ بمن حولك', 'Prendre soin des personnes concernées');

const _curiosityChoiceDescription = StoryCopy(
  'Look for evidence about {mystery} before committing to an answer.',
  'ابحث عن أدلة حول {mystery} قبل أن تحسم قرارك.',
  'Cherche des preuves sur {mystery} avant de trancher.',
);
const _courageChoiceDescription = StoryCopy(
  'Move directly toward {goal}, even though the outcome is uncertain.',
  'تقدم مباشرة نحو {goal} رغم أن النتيجة غير مضمونة.',
  'Avance vers {goal}, même si le résultat reste incertain.',
);
const _careChoiceDescription = StoryCopy(
  'Consider what {companion} and the others need before deciding.',
  'فكّر فيما يحتاج إليه {companion} والآخرون قبل أن تقرر.',
  'Pense aux besoins de {companion} et des autres avant de décider.',
);

const _curiosityEcho = StoryCopy(
  'Because you followed the evidence, a new detail becomes visible in the next moment.',
  'لأنك اتبعت الأدلة، يظهر تفصيل جديد في اللحظة التالية.',
  'Parce que tu as suivi les indices, un nouveau détail apparaît dans la scène suivante.',
);
const _courageEcho = StoryCopy(
  'Your decisive move changes the pace; the next moment now carries the consequences of your action.',
  'غيّرت خطوتك الحاسمة إيقاع الأحداث؛ وتحمل اللحظة التالية نتائج قرارك.',
  'Ton geste décisif change le rythme ; la scène suivante porte désormais les conséquences de ton action.',
);
const _careEcho = StoryCopy(
  'The trust you protected opens a different door; someone is now willing to stand beside you.',
  'الثقة التي حافظت عليها تفتح باباً مختلفاً؛ فأصبح هناك من يرغب في الوقوف إلى جانبك.',
  'La confiance que tu as préservée ouvre une autre porte ; quelqu’un accepte désormais de rester à tes côtés.',
);

const storySeeds = <StorySeed>[
  StorySeed(
    id: 'last-train',
    title: StoryCopy('The Last Train', 'القطار الأخير', 'Le dernier train'),
    premise: StoryCopy('A train with no destination appears at a coastal station. Its passengers seem to know a part of your past.', 'يظهر قطار بلا وجهة في محطة ساحلية، ويبدو أن ركابه يعرفون جزءاً من ماضيك.', 'Un train sans destination apparaît dans une gare côtière. Ses passagers semblent connaître une partie de ton passé.'),
    world: StoryCopy('a quiet coastal station after midnight', 'محطة ساحلية هادئة بعد منتصف الليل', 'une gare côtière silencieuse après minuit'),
    mystery: StoryCopy('the train with no listed destination', 'القطار الذي لا تظهر له وجهة', 'le train sans destination affichée'),
    companion: StoryCopy('the guarded conductor', 'مراقب القطار المتحفظ', 'le contrôleur réservé'),
    goal: StoryCopy('discovering who the train is waiting for', 'اكتشاف الشخص الذي ينتظره القطار', 'découvrir qui le train attend'),
  ),
  StorySeed(
    id: 'glass_orchard',
    title: StoryCopy('The Glass Orchard', 'بستان الزجاج', 'Le verger de verre'),
    premise: StoryCopy('A greenhouse of crystal trees begins losing its colour, and one fruit contains a voice that should be impossible.', 'يفقد بيت زجاجي مليء بالأشجار البلورية ألوانه، وتحمل ثمرة واحدة صوتاً يستحيل وجوده.', 'Un jardin de verre rempli d’arbres cristallins perd ses couleurs, et un fruit contient une voix impossible.'),
    world: StoryCopy('a greenhouse of crystal trees', 'بيت زجاجي من أشجار بلورية', 'une serre aux arbres de cristal'),
    mystery: StoryCopy('the voice hidden inside the final glass fruit', 'الصوت المختبئ داخل آخر ثمرة زجاجية', 'la voix cachée dans le dernier fruit de verre'),
    companion: StoryCopy('the young orchard keeper', 'حارس البستان الشاب', 'le jeune gardien du verger'),
    goal: StoryCopy('restoring the orchard before the final bloom fades', 'إنقاذ البستان قبل أن تذبل الزهرة الأخيرة', 'restaurer le verger avant que la dernière fleur ne se fane'),
  ),
  StorySeed(
    id: 'city_beneath_tide',
    title: StoryCopy('The City Beneath the Tide', 'المدينة تحت المدّ', 'La ville sous la marée'),
    premise: StoryCopy('At low tide, a forgotten city appears beneath the harbour. Its streets are dry, but its bells are ringing.', 'عند انحسار المدّ تظهر مدينة منسية تحت الميناء. شوارعها جافة، لكن أجراسها تدق.', 'À marée basse, une ville oubliée apparaît sous le port. Ses rues sont sèches, mais ses cloches sonnent.'),
    world: StoryCopy('a harbour that reveals a buried city at low tide', 'ميناء يكشف مدينة مدفونة عند انحسار المدّ', 'un port qui révèle une ville enfouie à marée basse'),
    mystery: StoryCopy('the bells ringing beneath the sea', 'الأجراس التي تدق تحت البحر', 'les cloches qui sonnent sous la mer'),
    companion: StoryCopy('a diver who refuses to enter the old square', 'غواص يرفض دخول الساحة القديمة', 'un plongeur qui refuse d’entrer sur la vieille place'),
    goal: StoryCopy('finding why the city vanished before the tide returns', 'اكتشاف سبب اختفاء المدينة قبل عودة المدّ', 'découvrir pourquoi la ville a disparu avant le retour de la marée'),
  ),
  StorySeed(
    id: 'clockmakers_secret',
    title: StoryCopy('The Clockmaker’s Secret', 'سرّ صانع الساعات', 'Le secret de l’horloger'),
    premise: StoryCopy('Every clock in the district stops at a different hour, except one that counts down to tomorrow.', 'تتوقف كل ساعات الحي عند وقت مختلف، باستثناء ساعة واحدة تعدّ تنازلياً حتى الغد.', 'Toutes les horloges du quartier s’arrêtent à une heure différente, sauf une qui compte jusqu’à demain.'),
    world: StoryCopy('a workshop filled with clocks that disagree', 'ورشة مليئة بساعات لا تتفق', 'un atelier rempli d’horloges qui se contredisent'),
    mystery: StoryCopy('the clock that counts down to an unknown tomorrow', 'الساعة التي تعدّ تنازلياً إلى غد مجهول', 'l’horloge qui compte jusqu’à un lendemain inconnu'),
    companion: StoryCopy('the clockmaker’s apprentice', 'متدرّب صانع الساعات', 'l’apprenti horloger'),
    goal: StoryCopy('discovering what must happen before midnight', 'اكتشاف ما يجب أن يحدث قبل منتصف الليل', 'découvrir ce qui doit arriver avant minuit'),
  ),
  StorySeed(
    id: 'silent_orchestra',
    title: StoryCopy('The Silent Orchestra', 'الأوركسترا الصامتة', 'L’orchestre silencieux'),
    premise: StoryCopy('A concert hall fills with musicians who can no longer hear their instruments, yet the audience remembers a melody.', 'تمتلئ قاعة الحفل بموسيقيين لم يعودوا يسمعون آلاتهم، بينما يتذكر الجمهور لحناً واحداً.', 'Une salle de concert se remplit de musiciens qui n’entendent plus leurs instruments, mais le public se souvient d’une mélodie.'),
    world: StoryCopy('an old concert hall before its final performance', 'قاعة حفلات قديمة قبل عرضها الأخير', 'une ancienne salle de concert avant sa dernière représentation'),
    mystery: StoryCopy('the melody nobody can hear but everyone remembers', 'اللحن الذي لا يسمعه أحد لكن الجميع يتذكره', 'la mélodie que personne n’entend mais dont tous se souviennent'),
    companion: StoryCopy('the orchestra’s youngest musician', 'أصغر عازف في الأوركسترا', 'le plus jeune musicien de l’orchestre'),
    goal: StoryCopy('bringing the final performance back to life', 'إعادة الحياة إلى العرض الأخير', 'redonner vie à la dernière représentation'),
  ),
  StorySeed(
    id: 'paper_kingdom',
    title: StoryCopy('The Paper Kingdom', 'مملكة الورق', 'Le royaume de papier'),
    premise: StoryCopy('A paper kingdom is being erased one street at a time. The map changes whenever someone tells the truth.', 'تُمحى مملكة ورقية شارعاً بعد شارع، وتتغير خريطتها كلما قال أحدهم الحقيقة.', 'Un royaume de papier s’efface rue après rue. Sa carte change chaque fois que quelqu’un dit la vérité.'),
    world: StoryCopy('a fragile kingdom folded from thousands of paper streets', 'مملكة هشة مطوية من آلاف الشوارع الورقية', 'un royaume fragile plié à partir de milliers de rues en papier'),
    mystery: StoryCopy('the missing page at the centre of the kingdom', 'الصفحة المفقودة في قلب المملكة', 'la page manquante au cœur du royaume'),
    companion: StoryCopy('a courier who carries blank letters', 'ساعي بريد يحمل رسائل فارغة', 'un messager qui transporte des lettres vierges'),
    goal: StoryCopy('saving the last page without erasing its people', 'إنقاذ الصفحة الأخيرة دون محو سكانها', 'sauver la dernière page sans effacer ses habitants'),
  ),
  StorySeed(
    id: 'mapmakers_promise',
    title: StoryCopy('The Mapmaker’s Promise', 'وعد رسّام الخرائط', 'La promesse du cartographe'),
    premise: StoryCopy('An unfinished map appears in your room. Each new line reveals a place that someone has tried to forget.', 'تظهر خريطة غير مكتملة في غرفتك. يكشف كل خط جديد مكاناً حاول شخص ما نسيانه.', 'Une carte inachevée apparaît dans ta chambre. Chaque nouvelle ligne révèle un lieu que quelqu’un a tenté d’oublier.'),
    world: StoryCopy('a map room where coastlines redraw themselves at dawn', 'غرفة خرائط تعيد فيها السواحل رسم نفسها عند الفجر', 'une salle de cartes où les côtes se redessinent à l’aube'),
    mystery: StoryCopy('the blank region no mapmaker has ever crossed', 'المنطقة الفارغة التي لم يعبرها رسّام خرائط', 'la région blanche qu’aucun cartographe n’a jamais traversée'),
    companion: StoryCopy('an apprentice mapmaker guarding an old promise', 'متدرّب خرائط يحرس وعداً قديماً', 'un apprenti cartographe qui protège une ancienne promesse'),
    goal: StoryCopy('finishing the map without losing the people it represents', 'إكمال الخريطة دون فقدان الأشخاص الذين تمثلهم', 'achever la carte sans perdre les personnes qu’elle représente'),
  ),
  StorySeed(
    id: 'lighthouse_oath',
    title: StoryCopy('The Lighthouse Keeper’s Oath', 'قسم حارس المنارة', 'Le serment du gardien du phare'),
    premise: StoryCopy('A lighthouse shines inland instead of out to sea. Ships follow the beam toward a coastline that is not there.', 'تضيء منارة نحو اليابسة بدلاً من البحر. تتبع السفن شعاعها نحو ساحل غير موجود.', 'Un phare éclaire les terres au lieu de la mer. Les navires suivent son faisceau vers une côte qui n’existe pas.'),
    world: StoryCopy('a storm-battered lighthouse above a restless sea', 'منارة تضربها العواصف فوق بحر مضطرب', 'un phare battu par les tempêtes au-dessus d’une mer agitée'),
    mystery: StoryCopy('the beam that points toward a vanished coastline', 'الشعاع الذي يشير إلى ساحل اختفى', 'le faisceau qui indique une côte disparue'),
    companion: StoryCopy('the keeper who has not left the tower in years', 'حارس لم يغادر البرج منذ سنوات', 'le gardien qui n’a pas quitté la tour depuis des années'),
    goal: StoryCopy('guiding the lost ships home before the storm returns', 'إعادة السفن التائهة إلى موطنها قبل عودة العاصفة', 'ramener les navires perdus avant le retour de la tempête'),
  ),
  StorySeed(
    id: 'memory_market',
    title: StoryCopy('The Market of Memories', 'سوق الذكريات', 'Le marché des souvenirs'),
    premise: StoryCopy('In a night market, memories can be traded. One stall is selling a memory that belongs to you.', 'في سوق ليلي يمكن مبادلة الذكريات. يعرض أحد الأكشاك ذكرى تخصك أنت.', 'Dans un marché nocturne, les souvenirs s’échangent. Un étal vend un souvenir qui t’appartient.'),
    world: StoryCopy('a night market where memories are displayed like lanterns', 'سوق ليلي تُعرض فيه الذكريات مثل الفوانيس', 'un marché nocturne où les souvenirs sont exposés comme des lanternes'),
    mystery: StoryCopy('the memory that was taken from you', 'الذكرى التي انتُزعت منك', 'le souvenir qui t’a été retiré'),
    companion: StoryCopy('a vendor who remembers every customer except themself', 'بائع يتذكر كل زبائنه إلا نفسه', 'un marchand qui se souvient de tous ses clients sauf de lui-même'),
    goal: StoryCopy('recovering the truth without taking someone else’s memory', 'استعادة الحقيقة دون أخذ ذكرى شخص آخر', 'retrouver la vérité sans prendre le souvenir de quelqu’un d’autre'),
  ),
  StorySeed(
    id: 'winter_signal',
    title: StoryCopy('The Winter Signal', 'إشارة الشتاء', 'Le signal d’hiver'),
    premise: StoryCopy('A radio signal arrives from a research station that was abandoned before it was built.', 'تصل إشارة لاسلكية من محطة أبحاث هُجرت قبل أن تُبنى أصلاً.', 'Un signal radio provient d’une station de recherche abandonnée avant même sa construction.'),
    world: StoryCopy('a snowbound research outpost at the edge of the map', 'محطة أبحاث محاصرة بالثلوج عند حافة الخريطة', 'un poste de recherche enseveli sous la neige au bord de la carte'),
    mystery: StoryCopy('the message sent from a station that should not exist', 'الرسالة القادمة من محطة لا يفترض وجودها', 'le message envoyé depuis une station qui ne devrait pas exister'),
    companion: StoryCopy('the radio operator who answers in your own voice', 'مشغّل اللاسلكي الذي يجيب بصوتك أنت', 'l’opérateur radio qui répond avec ta propre voix'),
    goal: StoryCopy('finding the source before the last transmission fades', 'العثور على المصدر قبل اختفاء الإرسال الأخير', 'trouver la source avant que la dernière transmission ne s’éteigne'),
  ),
  StorySeed(
    id: 'garden_echoes',
    title: StoryCopy('The Garden of Echoes', 'حديقة الأصداء', 'Le jardin des échos'),
    premise: StoryCopy('A garden repeats conversations from the future. One echo warns that a friendship is about to break.', 'تكرر حديقة أحاديث من المستقبل. ويحذر صدى واحد من أن صداقة على وشك الانهيار.', 'Un jardin répète des conversations du futur. Un écho avertit qu’une amitié est sur le point de se briser.'),
    world: StoryCopy('a garden where every tree repeats a different voice', 'حديقة تكرر فيها كل شجرة صوتاً مختلفاً', 'un jardin où chaque arbre répète une voix différente'),
    mystery: StoryCopy('the future conversation that has not happened yet', 'المحادثة المستقبلية التي لم تحدث بعد', 'la conversation future qui n’a pas encore eu lieu'),
    companion: StoryCopy('a childhood friend who recognises the voice', 'صديق طفولة يتعرف على الصوت', 'un ami d’enfance qui reconnaît la voix'),
    goal: StoryCopy('changing the future without silencing the truth', 'تغيير المستقبل دون إسكات الحقيقة', 'changer l’avenir sans faire taire la vérité'),
  ),
  StorySeed(
    id: 'hidden_observatory',
    title: StoryCopy('The Hidden Observatory', 'المرصد المخفي', 'L’observatoire caché'),
    premise: StoryCopy('A new star appears only when nobody is looking directly at the sky. Its light reveals a locked observatory.', 'يظهر نجم جديد فقط عندما لا ينظر أحد مباشرة إلى السماء. ويكشف ضوؤه مرصداً مغلقاً.', 'Une nouvelle étoile apparaît uniquement lorsque personne ne regarde directement le ciel. Sa lumière révèle un observatoire fermé.'),
    world: StoryCopy('a mountain observatory hidden above the clouds', 'مرصد جبلي مخفي فوق الغيوم', 'un observatoire de montagne caché au-dessus des nuages'),
    mystery: StoryCopy('the star that appears only in the corner of your eye', 'النجم الذي يظهر فقط بطرف عينك', 'l’étoile qui n’apparaît que du coin de l’œil'),
    companion: StoryCopy('an astronomer who stopped recording discoveries', 'عالِم فلك توقف عن تسجيل اكتشافاته', 'un astronome qui a cessé de noter ses découvertes'),
    goal: StoryCopy('opening the observatory and understanding the new star', 'فتح المرصد وفهم النجم الجديد', 'ouvrir l’observatoire et comprendre la nouvelle étoile'),
  ),
  StorySeed(
    id: 'midnight_museum',
    title: StoryCopy('The Museum After Midnight', 'المتحف بعد منتصف الليل', 'Le musée après minuit'),
    premise: StoryCopy('Every exhibit changes after closing time. Tonight, one portrait has your face and a date from tomorrow.', 'يتغير كل معروض بعد إغلاق المتحف. الليلة تحمل لوحة واحدة وجهك وتاريخ الغد.', 'Chaque œuvre change après la fermeture. Ce soir, un portrait porte ton visage et une date de demain.'),
    world: StoryCopy('a museum whose exhibits move after midnight', 'متحف تتحرك معروضاته بعد منتصف الليل', 'un musée dont les œuvres bougent après minuit'),
    mystery: StoryCopy('the portrait showing a moment that has not happened', 'اللوحة التي تعرض لحظة لم تحدث بعد', 'le portrait qui montre un instant qui n’a pas encore eu lieu'),
    companion: StoryCopy('the night guard who knows every painting by name', 'حارس الليل الذي يعرف كل لوحة باسمها', 'le gardien de nuit qui connaît chaque tableau par son nom'),
    goal: StoryCopy('discovering why the museum is rewriting its own history', 'اكتشاف سبب إعادة المتحف كتابة تاريخه', 'découvrir pourquoi le musée réécrit sa propre histoire'),
  ),
  StorySeed(
    id: 'river_between',
    title: StoryCopy('The River Between', 'النهر الفاصل', 'La rivière entre nous'),
    premise: StoryCopy('A river appears between two neighbouring villages overnight. It carries messages that were never sent.', 'يظهر نهر بين قريتين متجاورتين خلال ليلة واحدة. ويحمل رسائل لم تُرسل قط.', 'Une rivière apparaît pendant la nuit entre deux villages voisins. Elle transporte des messages qui n’ont jamais été envoyés.'),
    world: StoryCopy('two villages separated by a river that appeared overnight', 'قريتين يفصل بينهما نهر ظهر فجأة', 'deux villages séparés par une rivière apparue pendant la nuit'),
    mystery: StoryCopy('the unsent messages carried by the current', 'الرسائل التي لم تُرسل ويحملها التيار', 'les messages jamais envoyés que transporte le courant'),
    companion: StoryCopy('a ferryperson who knows both sides', 'ملاح يعرف ضفتي النهر', 'un passeur qui connaît les deux rives'),
    goal: StoryCopy('reconnecting the villages without hiding what divided them', 'إعادة وصل القريتين دون إخفاء ما فرّقهما', 'réunir les villages sans cacher ce qui les a divisés'),
  ),
  StorySeed(
    id: 'atlas_tomorrow',
    title: StoryCopy('The Atlas of Tomorrow', 'أطلس الغد', 'L’atlas de demain'),
    premise: StoryCopy('An atlas updates itself with places that do not exist yet. One page shows a future shaped by your next decision.', 'يحدّث أطلس نفسه بأماكن لم توجد بعد. وتعرض إحدى صفحاته مستقبلاً تصنعه خطوتك التالية.', 'Un atlas se met à jour avec des lieux qui n’existent pas encore. Une page montre un avenir façonné par ta prochaine décision.'),
    world: StoryCopy('a cartography archive where maps redraw the future', 'أرشيف خرائط تعيد فيه الخرائط رسم المستقبل', 'une archive cartographique où les cartes redessinent l’avenir'),
    mystery: StoryCopy('the blank map that changes after every decision', 'الخريطة الفارغة التي تتغير بعد كل قرار', 'la carte vierge qui change après chaque décision'),
    companion: StoryCopy('an archivist who remembers futures that never happened', 'أمين أرشيف يتذكر مستقبلاً لم يحدث', 'un archiviste qui se souvient d’avenirs qui n’ont jamais eu lieu'),
    goal: StoryCopy('choosing a future that leaves room for others', 'اختيار مستقبل يترك مساحة للآخرين', 'choisir un avenir qui laisse une place aux autres'),
  ),
];

class StoryPath {
  const StoryPath(this.seed);

  final StorySeed seed;
  String get id => seed.id;
  String title(String language) => seed.title.resolve(language);
  String premise(String language) => seed.premise.resolve(language);
  int get decisionCount => storyDecisionBeats.length;

  String get coverAsset {
    final index = storySeeds.indexWhere((item) => item.id == id) + 1;
    return 'assets/images/stories/story_' + index.toString().padLeft(2, '0') + '/cover.webp';
  }

  String sceneAsset(int sceneNumber) {
    final index = storySeeds.indexWhere((item) => item.id == id) + 1;
    final folder = 'assets/images/stories/story_' + index.toString().padLeft(2, '0');
    final filename = 'scene_' + sceneNumber.toString().padLeft(2, '0') + '.webp';
    return folder + '/' + filename;
  }

  StoryScene sceneAt(
    int index, {
    required String language,
    StorySignal? previousSignal,
  }) {
    if (index < 0 || index >= decisionCount) {
      throw RangeError.index(index, storyDecisionBeats, 'index');
    }
    final beat = storyDecisionBeats[index];
    final world = seed.world.resolve(language);
    final mystery = seed.mystery.resolve(language);
    final companion = seed.companion.resolve(language);
    final goal = seed.goal.resolve(language);
    final variables = <String, String>{
      '{world}': world,
      '{mystery}': mystery,
      '{companion}': companion,
      '{goal}': goal,
    };
    String render(StoryCopy copy) {
      var value = copy.resolve(language);
      for (final entry in variables.entries) {
        value = value.replaceAll(entry.key, entry.value);
      }
      return value;
    }

    final echo = switch (previousSignal) {
      StorySignal.curiosity => _curiosityEcho.resolve(language),
      StorySignal.courage => _courageEcho.resolve(language),
      StorySignal.care => _careEcho.resolve(language),
      null => '',
    };
    final curiosity = render(_curiosityChoiceDescription);
    final courage = render(_courageChoiceDescription);
    final care = render(_careChoiceDescription);
    return StoryScene(
      index: index,
      title: beat.title.resolve(language),
      narrative: render(beat.narrative) + (echo.isEmpty ? '' : '\n\n' + echo),
      imageAsset: sceneAsset(index + 1),
      choices: [
        StoryChoice(
          id: 'curiosity',
          signal: StorySignal.curiosity,
          title: _curiosityChoiceTitle.resolve(language),
          description: curiosity,
        ),
        StoryChoice(
          id: 'courage',
          signal: StorySignal.courage,
          title: _courageChoiceTitle.resolve(language),
          description: courage,
        ),
        StoryChoice(
          id: 'care',
          signal: StorySignal.care,
          title: _careChoiceTitle.resolve(language),
          description: care,
        ),
      ],
    );
  }

  StoryReport report(StoryPathProgress progress, {required String language}) {
    if (progress.decisions.length != decisionCount) {
      throw StateError('A story report requires all decision scenes to be completed.');
    }
    final scores = progress.scores;
    var dominant = StorySignal.curiosity;
    for (final signal in StorySignal.values) {
      if ((scores[signal] ?? 0) > (scores[dominant] ?? 0)) dominant = signal;
    }
    if (StorySignal.values.map((signal) => scores[signal] ?? 0).toSet().length == 1 &&
        progress.decisions.isNotEmpty) {
      dominant = progress.decisions.last.signal;
    } else {
      final highest = scores.values.fold<int>(0, (max, value) => value > max ? value : max);
      final tied = StorySignal.values.where((signal) => (scores[signal] ?? 0) == highest).toSet();
      if (tied.length > 1 && tied.contains(progress.decisions.last.signal)) {
        dominant = progress.decisions.last.signal;
      }
    }

    final endingTitle = switch (dominant) {
      StorySignal.curiosity => StoryCopy('The Truth Revealed', 'انكشفت الحقيقة', 'La vérité révélée').resolve(language),
      StorySignal.courage => StoryCopy('A Bold New Dawn', 'فجر جديد جريء', 'Une nouvelle aube audacieuse').resolve(language),
      StorySignal.care => StoryCopy('A Promise Kept', 'وعد تم الوفاء به', 'Une promesse tenue').resolve(language),
    };
    final endingTemplate = switch (dominant) {
      StorySignal.curiosity => StoryCopy(
        'By following the evidence, you uncover the truth behind {mystery}. You reach {goal} without pretending that every question has an easy answer.',
        'باتباعك للأدلة، تكشف حقيقة {mystery}. وتصل إلى {goal} دون الادعاء بأن لكل سؤال إجابة سهلة.',
        'En suivant les indices, tu découvres la vérité sur {mystery}. Tu atteins {goal} sans prétendre que chaque question a une réponse facile.',
      ),
      StorySignal.courage => StoryCopy(
        'You act when the outcome is uncertain. Your decisive choices reshape {world} and make {goal} possible.',
        'تتحرك رغم غموض النتيجة. تعيد قراراتك الحاسمة تشكيل {world} وتجعل {goal} ممكناً.',
        'Tu agis malgré l’incertitude. Tes décisions déterminées transforment {world} et rendent {goal} possible.',
      ),
      StorySignal.care => StoryCopy(
        'You listen to {companion} and consider the people affected. The way forward protects trust while bringing you closer to {goal}.',
        'تنصت إلى {companion} وتراعي الأشخاص المتأثرين. ويحافظ الطريق الذي اخترته على الثقة ويقرّبك من {goal}.',
        'Tu écoutes {companion} et prends en compte les personnes concernées. Le chemin choisi préserve la confiance tout en te rapprochant de {goal}.',
      ),
    };
    var endingNarrative = endingTemplate.resolve(language);
    for (final entry in <String, String>{
      '{world}': seed.world.resolve(language),
      '{mystery}': seed.mystery.resolve(language),
      '{companion}': seed.companion.resolve(language),
      '{goal}': seed.goal.resolve(language),
    }.entries) {
      endingNarrative = endingNarrative.replaceAll(entry.key, entry.value);
    }
    final interpretation = switch (dominant) {
      StorySignal.curiosity => StoryCopy(
        'Your choices most often favoured gathering context, testing assumptions, and understanding what was really happening. This is a pattern in this story, not a fixed personality label.',
        'غلب على اختياراتك جمع السياق واختبار الافتراضات وفهم ما يحدث فعلاً. هذا نمط ظهر في هذه القصة، وليس وصفاً ثابتاً لشخصيتك.',
        'Tes choix ont surtout privilégié le contexte, la vérification des hypothèses et la compréhension de la situation. C’est une tendance observée dans cette histoire, pas une étiquette de personnalité.',
      ).resolve(language),
      StorySignal.courage => StoryCopy(
        'Your choices most often favoured taking initiative and moving forward despite uncertainty. This is a pattern in this story, not a fixed personality label.',
        'غلب على اختياراتك أخذ المبادرة والتقدم رغم عدم اليقين. هذا نمط ظهر في هذه القصة، وليس وصفاً ثابتاً لشخصيتك.',
        'Tes choix ont surtout privilégié l’initiative et l’action malgré l’incertitude. C’est une tendance observée dans cette histoire, pas une étiquette de personnalité.',
      ).resolve(language),
      StorySignal.care => StoryCopy(
        'Your choices most often considered trust, relationships, and the people affected by each decision. This is a pattern in this story, not a fixed personality label.',
        'غلب على اختياراتك مراعاة الثقة والعلاقات والأشخاص المتأثرين بكل قرار. هذا نمط ظهر في هذه القصة، وليس وصفاً ثابتاً لشخصيتك.',
        'Tes choix ont surtout pris en compte la confiance, les relations et les personnes touchées par chaque décision. C’est une tendance observée dans cette histoire, pas une étiquette de personnalité.',
      ).resolve(language),
    };
    return StoryReport(
      endingId: dominant.id,
      endingTitle: endingTitle,
      endingNarrative: endingNarrative,
      interpretation: interpretation,
      scores: Map.unmodifiable(scores),
      evidence: List.unmodifiable(progress.decisions.where((decision) => decision.signal == dominant).take(4)),
      dominantSignal: dominant,
    );
  }
}

class StoryDecision {
  const StoryDecision({
    required this.sceneIndex,
    required this.sceneTitle,
    required this.choiceId,
    required this.choiceTitle,
    required this.signal,
  });

  final int sceneIndex;
  final String sceneTitle;
  final String choiceId;
  final String choiceTitle;
  final StorySignal signal;

  Map<String, Object> toJson() => {
    'sceneIndex': sceneIndex,
    'sceneTitle': sceneTitle,
    'choiceId': choiceId,
    'choiceTitle': choiceTitle,
    'signal': signal.id,
  };

  static StoryDecision? fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final index = raw['sceneIndex'];
    final sceneTitle = raw['sceneTitle'];
    final choiceId = raw['choiceId'];
    final choiceTitle = raw['choiceTitle'];
    final signalValue = raw['signal'];
    final signal = StorySignalId.fromId(signalValue is String ? signalValue : null);
    if (index is! int || index < 0 || sceneTitle is! String ||
        choiceId is! String || choiceTitle is! String || signal == null) {
      return null;
    }
    return StoryDecision(
      sceneIndex: index,
      sceneTitle: sceneTitle,
      choiceId: choiceId,
      choiceTitle: choiceTitle,
      signal: signal,
    );
  }
}

class StoryPathProgress {
  const StoryPathProgress({
    this.sceneIndex = 0,
    this.decisions = const [],
    this.scores = const {
      StorySignal.curiosity: 0,
      StorySignal.courage: 0,
      StorySignal.care: 0,
    },
    this.discoveredEndingIds = const {},
    this.inProgress = false,
  });

  final int sceneIndex;
  final List<StoryDecision> decisions;
  final Map<StorySignal, int> scores;
  final Set<String> discoveredEndingIds;
  final bool inProgress;

  StorySignal? get lastSignal => decisions.isEmpty ? null : decisions.last.signal;

  StoryPathProgress startAgain() => StoryPathProgress(
    sceneIndex: 0,
    decisions: const [],
    scores: const {
      StorySignal.curiosity: 0,
      StorySignal.courage: 0,
      StorySignal.care: 0,
    },
    discoveredEndingIds: discoveredEndingIds,
    inProgress: true,
  );

  StoryPathProgress choose(StoryScene scene, StoryChoice choice) {
    if (!inProgress || scene.index != sceneIndex || sceneIndex >= storyDecisionBeats.length) {
      return this;
    }
    if (!scene.choices.any((candidate) => candidate.id == choice.id && candidate.signal == choice.signal)) {
      return this;
    }
    final nextScores = <StorySignal, int>{...scores};
    nextScores[choice.signal] = (nextScores[choice.signal] ?? 0) + 1;
    final nextIndex = sceneIndex + 1;
    return StoryPathProgress(
      sceneIndex: nextIndex,
      decisions: [
        ...decisions,
        StoryDecision(
          sceneIndex: scene.index,
          sceneTitle: scene.title,
          choiceId: choice.id,
          choiceTitle: choice.title,
          signal: choice.signal,
        ),
      ],
      scores: Map.unmodifiable(nextScores),
      discoveredEndingIds: discoveredEndingIds,
      inProgress: nextIndex < storyDecisionBeats.length,
    );
  }

  StoryPathProgress discoverEnding(String endingId) => StoryPathProgress(
    sceneIndex: sceneIndex,
    decisions: decisions,
    scores: scores,
    discoveredEndingIds: {...discoveredEndingIds, endingId},
    inProgress: false,
  );

  Map<String, Object> toJson() => {
    'sceneIndex': sceneIndex,
    'decisions': decisions.map((decision) => decision.toJson()).toList(),
    'scores': {
      for (final signal in StorySignal.values) signal.id: scores[signal] ?? 0,
    },
    'discoveredEndingIds': discoveredEndingIds.toList()..sort(),
    'inProgress': inProgress,
  };

  static StoryPathProgress fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return const StoryPathProgress();
    final rawIndex = raw['sceneIndex'];
    final rawDecisions = raw['decisions'];
    final rawScores = raw['scores'];
    final rawEndings = raw['discoveredEndingIds'];
    final rawInProgress = raw['inProgress'];
    if (rawIndex is! int || rawDecisions is! List || rawScores is! Map ||
        rawEndings is! List || rawInProgress is! bool) {
      return const StoryPathProgress();
    }
    final decisions = rawDecisions
        .map(StoryDecision.fromJson)
        .whereType<StoryDecision>()
        .where((decision) => decision.sceneIndex < storyDecisionBeats.length)
        .toList(growable: false);
    final recalculatedScores = <StorySignal, int>{
      for (final signal in StorySignal.values) signal: 0,
    };
    for (final decision in decisions) {
      recalculatedScores[decision.signal] =
          (recalculatedScores[decision.signal] ?? 0) + 1;
    }
    final scores = Map.unmodifiable(recalculatedScores);
    final index = rawIndex.clamp(0, storyDecisionBeats.length).toInt();
    return StoryPathProgress(
      sceneIndex: index,
      decisions: decisions,
      scores: Map.unmodifiable(scores),
      discoveredEndingIds: rawEndings.whereType<String>().where((id) => id.isNotEmpty).toSet(),
      inProgress: rawInProgress && index < storyDecisionBeats.length,
    );
  }
}

class StoryReport {
  const StoryReport({
    required this.endingId,
    required this.endingTitle,
    required this.endingNarrative,
    required this.interpretation,
    required this.scores,
    required this.evidence,
    required this.dominantSignal,
  });

  final String endingId;
  final String endingTitle;
  final String endingNarrative;
  final String interpretation;
  final Map<StorySignal, int> scores;
  final List<StoryDecision> evidence;
  final StorySignal dominantSignal;

  int get totalDecisions => scores.values.fold<int>(0, (sum, value) => sum + value);
}

final storyPaths = List<StoryPath>.unmodifiable(storySeeds.map(StoryPath.new));

StoryPath? storyPathById(String id) {
  for (final story in storyPaths) {
    if (story.id == id) return story;
  }
  return null;
}

/// Validates persisted progress before it is exposed to the presentation layer.
String encodeStoryProgress(Map<String, StoryPathProgress> progress) => jsonEncode({
  for (final entry in progress.entries) entry.key: entry.value.toJson(),
});

Map<String, StoryPathProgress> decodeStoryProgress(String source) {
  final decoded = jsonDecode(source);
  if (decoded is! Map<String, dynamic>) return const {};
  final validIds = storyPaths.map((story) => story.id).toSet();
  return {
    for (final entry in decoded.entries)
      if (validIds.contains(entry.key)) entry.key: StoryPathProgress.fromJson(entry.value),
  };
}
