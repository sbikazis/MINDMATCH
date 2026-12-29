/// Career interest reflection using six RIASEC-inspired interest areas.
/// This is an exploration guide, not a validated vocational assessment.
class CareerInterestDimension {
  const CareerInterestDimension({
    required this.id, required this.code,
    required this.title, required this.titleAr, required this.titleFr,
    required this.description, required this.descriptionAr, required this.descriptionFr,
    required this.fields, required this.fieldsAr, required this.fieldsFr,
    required this.roles, required this.rolesAr, required this.rolesFr,
    required this.learning, required this.learningAr, required this.learningFr,
    required this.explore, required this.exploreAr, required this.exploreFr,
  });
  final String id, code;
  final String title, titleAr, titleFr;
  final String description, descriptionAr, descriptionFr;
  final List<String> fields, fieldsAr, fieldsFr;
  final List<String> roles, rolesAr, rolesFr;
  final List<String> learning, learningAr, learningFr;
  final List<String> explore, exploreAr, exploreFr;
}

class CareerInterestQuestion {
  const CareerInterestQuestion({
    required this.id, required this.dimension,
    required this.prompt, required this.promptAr, required this.promptFr,
  });
  final String id, dimension, prompt, promptAr, promptFr;
  String localized(String language) =>
      language == 'ar' ? promptAr : language == 'fr' ? promptFr : prompt;
}

const careerInterestDimensions = <CareerInterestDimension>[
  CareerInterestDimension(
    id:'realistic', code:'R',
    title:'Practical & Hands-on', titleAr:'عملي وتطبيقي', titleFr:'Pratique et concret',
    description:'You may enjoy building, repairing, operating tools, working outdoors or seeing a tangible result.',
    descriptionAr:'قد تستمتع بالبناء والإصلاح واستخدام الأدوات والعمل الميداني ورؤية نتائج ملموسة.',
    descriptionFr:'Tu peux aimer construire, réparer, utiliser des outils, travailler sur le terrain et voir un résultat concret.',
    fields:['Engineering and technology','Skilled trades','Agriculture and environment','Logistics and operations'],
    fieldsAr:['الهندسة والتكنولوجيا','الحرف والتقنيات التطبيقية','الزراعة والبيئة','اللوجستيات والعمليات'],
    fieldsFr:['Ingénierie et technologie','Métiers techniques','Agriculture et environnement','Logistique et opérations'],
    roles:['Mechanical or civil technician','Renewable-energy technician','Field operations specialist','Product or prototype builder'],
    rolesAr:['تقني ميكانيكي أو مدني','تقني طاقة متجددة','متخصص عمليات ميدانية','صانع منتجات أو نماذج أولية'],
    rolesFr:['Technicien mécanique ou civil','Technicien en énergies renouvelables','Spécialiste des opérations terrain','Concepteur de prototypes'],
    learning:['Try a beginner electronics or repair project','Explore CAD, 3D design or robotics basics','Visit a workshop, lab or environmental project'],
    learningAr:['جرّب مشروعاً بسيطاً في الإلكترونيات أو الإصلاح','استكشف التصميم ثلاثي الأبعاد أو الروبوتات','تعرّف على ورشة أو مختبر أو مشروع بيئي'],
    learningFr:['Essaie un petit projet d’électronique ou de réparation','Découvre la CAO, la 3D ou la robotique','Visite un atelier, un laboratoire ou un projet environnemental'],
    explore:['Make a simple object and document the process','Compare hands-on courses and apprenticeship routes'],
    exploreAr:['اصنع شيئاً بسيطاً ووثّق خطواته','قارن الدورات التطبيقية ومسارات التكوين المهني'],
    exploreFr:['Fabrique un objet simple et documente le processus','Compare les formations pratiques et l’apprentissage'],
  ),
  CareerInterestDimension(
    id:'investigative', code:'I',
    title:'Analytical & Curious', titleAr:'تحليلي وفضولي', titleFr:'Analytique et curieux',
    description:'You may enjoy asking why, investigating evidence, solving complex problems and understanding systems.',
    descriptionAr:'قد تستمتع بطرح الأسئلة والتحقق من الأدلة وحل المشكلات وفهم الأنظمة.',
    descriptionFr:'Tu peux aimer poser des questions, examiner des preuves, résoudre des problèmes et comprendre des systèmes.',
    fields:['Science and research','Data and analytics','Medicine and health sciences','Cybersecurity and computing'],
    fieldsAr:['العلوم والبحث','البيانات والتحليل','الطب والعلوم الصحية','الأمن السيبراني والحوسبة'],
    fieldsFr:['Sciences et recherche','Données et analyse','Médecine et sciences de la santé','Cybersécurité et informatique'],
    roles:['Research assistant','Data analyst','Laboratory technologist','Software or security analyst'],
    rolesAr:['مساعد باحث','محلل بيانات','تقني مختبر','محلل برمجيات أو أمن معلومات'],
    rolesFr:['Assistant de recherche','Analyste de données','Technicien de laboratoire','Analyste logiciel ou sécurité'],
    learning:['Practise spreadsheets, statistics or beginner coding','Choose a question and compare trustworthy sources','Try a small science or data investigation'],
    learningAr:['تدرّب على الجداول أو الإحصاء أو البرمجة للمبتدئين','اختر سؤالاً وقارن بين مصادر موثوقة','أنجز تجربة علمية أو تحليلاً بسيطاً للبيانات'],
    learningFr:['Pratique les tableurs, les statistiques ou le code débutant','Choisis une question et compare des sources fiables','Mène une petite enquête scientifique ou de données'],
    explore:['Read a short research summary and explain its evidence','Try a beginner data or science challenge'],
    exploreAr:['اقرأ ملخص بحث واشرح الأدلة التي يعتمد عليها','جرّب تحدياً مبسطاً في البيانات أو العلوم'],
    exploreFr:['Lis un résumé de recherche et explique ses preuves','Essaie un défi débutant en science ou en données'],
  ),
  CareerInterestDimension(
    id:'artistic', code:'A',
    title:'Creative & Expressive', titleAr:'إبداعي وتعبيري', titleFr:'Créatif et expressif',
    description:'You may enjoy creating original ideas, communicating through visuals or words and experimenting with style.',
    descriptionAr:'قد تستمتع بابتكار الأفكار والتعبير بالصور أو الكلمات وتجربة أساليب جديدة.',
    descriptionFr:'Tu peux aimer créer des idées originales, communiquer par l’image ou les mots et expérimenter des styles.',
    fields:['Design and visual communication','Media and content','Writing and storytelling','Architecture and creative technology'],
    fieldsAr:['التصميم والتواصل البصري','الإعلام وصناعة المحتوى','الكتابة والسرد','العمارة والتقنيات الإبداعية'],
    fieldsFr:['Design et communication visuelle','Médias et contenu','Écriture et narration','Architecture et technologies créatives'],
    roles:['Graphic or UX designer','Writer or editor','Animator or video producer','Creative strategist'],
    rolesAr:['مصمم جرافيك أو تجربة مستخدم','كاتب أو محرر','مصمم رسوم متحركة أو منتج فيديو','استراتيجي إبداعي'],
    rolesFr:['Designer graphique ou UX','Auteur ou éditeur','Animateur ou producteur vidéo','Stratège créatif'],
    learning:['Build a small portfolio of three personal projects','Learn visual composition, writing or editing basics','Recreate a design brief in your own style'],
    learningAr:['أنشئ معرضاً صغيراً يضم ثلاثة مشاريع شخصية','تعلم أساسيات التكوين البصري أو الكتابة أو المونتاج','نفّذ موجز تصميم بأسلوبك الخاص'],
    learningFr:['Crée un petit portfolio de trois projets personnels','Apprends les bases de la composition, de l’écriture ou du montage','Réalise un brief créatif à ta manière'],
    explore:['Publish a short piece and ask for constructive feedback','Compare creative portfolios and course syllabi'],
    exploreAr:['انشر عملاً قصيراً واطلب ملاحظات بنّاءة','قارن بين ملفات أعمال المبدعين ومناهج الدورات'],
    exploreFr:['Publie une création courte et demande un retour constructif','Compare des portfolios et des programmes de formation'],
  ),
  CareerInterestDimension(
    id:'social', code:'S',
    title:'People & Support', titleAr:'اجتماعي وداعم', titleFr:'Relationnel et solidaire',
    description:'You may enjoy helping people learn, listening carefully, collaborating and improving shared wellbeing.',
    descriptionAr:'قد تستمتع بمساعدة الآخرين على التعلم والاستماع والتعاون وتحسين رفاه المجتمع.',
    descriptionFr:'Tu peux aimer aider les autres à apprendre, écouter, collaborer et améliorer le bien-être collectif.',
    fields:['Education and training','Community and social services','Health and wellbeing','People development'],
    fieldsAr:['التعليم والتدريب','الخدمات الاجتماعية والمجتمعية','الصحة والرفاه','تطوير الأفراد'],
    fieldsFr:['Éducation et formation','Services sociaux et communautaires','Santé et bien-être','Développement des personnes'],
    roles:['Teacher or learning facilitator','Community programme coordinator','Healthcare support professional','Learning and development specialist'],
    rolesAr:['مدرس أو ميسر تعلم','منسق برامج مجتمعية','متخصص دعم صحي','متخصص تعلم وتطوير'],
    rolesFr:['Enseignant ou facilitateur','Coordinateur de programmes communautaires','Professionnel de soutien en santé','Spécialiste formation et développement'],
    learning:['Volunteer in a supervised community or learning activity','Practise active listening and clear explanations','Explore introductory education or wellbeing courses'],
    learningAr:['شارك في نشاط تعليمي أو مجتمعي بإشراف مناسب','تدرّب على الاستماع الفعال والشرح الواضح','استكشف دورات تمهيدية في التعليم أو الرفاه'],
    learningFr:['Participe à une activité éducative ou communautaire encadrée','Pratique l’écoute active et les explications claires','Découvre des cours d’introduction en éducation ou bien-être'],
    explore:['Help someone learn a skill and reflect on the experience','Interview a professional about their daily responsibilities'],
    exploreAr:['ساعد شخصاً على تعلم مهارة وتأمل التجربة','اسأل مهنياً عن مسؤولياته اليومية'],
    exploreFr:['Aide quelqu’un à apprendre une compétence puis réfléchis à l’expérience','Interroge un professionnel sur son quotidien'],
  ),
  CareerInterestDimension(
    id:'enterprising', code:'E',
    title:'Initiative & Leadership', titleAr:'مبادرة وقيادة', titleFr:'Initiative et leadership',
    description:'You may enjoy taking initiative, presenting ideas, organising projects and bringing people around a goal.',
    descriptionAr:'قد تستمتع بالمبادرة وعرض الأفكار وتنظيم المشاريع وجمع الأشخاص حول هدف.',
    descriptionFr:'Tu peux aimer prendre des initiatives, présenter des idées, organiser des projets et fédérer autour d’un objectif.',
    fields:['Entrepreneurship and business','Marketing and communication','Project management','Law, policy and advocacy'],
    fieldsAr:['ريادة الأعمال والأعمال','التسويق والتواصل','إدارة المشاريع','القانون والسياسات والمناصرة'],
    fieldsFr:['Entrepreneuriat et commerce','Marketing et communication','Gestion de projets','Droit, politiques et plaidoyer'],
    roles:['Business development associate','Project coordinator','Marketing specialist','Founder or social entrepreneur'],
    rolesAr:['مساعد تطوير أعمال','منسق مشاريع','متخصص تسويق','مؤسس مشروع أو رائد أعمال اجتماعي'],
    rolesFr:['Chargé de développement commercial','Coordinateur de projet','Spécialiste marketing','Fondateur ou entrepreneur social'],
    learning:['Plan a small project with a clear goal and timeline','Practise presenting an idea in two minutes','Learn budgeting, teamwork and basic marketing'],
    learningAr:['خطط لمشروع صغير بهدف وجدول زمني واضحين','تدرّب على عرض فكرة في دقيقتين','تعلم أساسيات الميزانية والعمل الجماعي والتسويق'],
    learningFr:['Planifie un petit projet avec objectif et calendrier','Présente une idée en deux minutes','Apprends les bases du budget, du travail d’équipe et du marketing'],
    explore:['Lead a small school or community initiative','Compare business, management and public-policy study paths'],
    exploreAr:['قد مبادرة صغيرة مدرسية أو مجتمعية','قارن مسارات الأعمال والإدارة والسياسات العامة'],
    exploreFr:['Mène une petite initiative scolaire ou communautaire','Compare les études en commerce, gestion et politiques publiques'],
  ),
  CareerInterestDimension(
    id:'conventional', code:'C',
    title:'Structure & Organisation', titleAr:'تنظيم ومنهجية', titleFr:'Structure et organisation',
    description:'You may enjoy planning, accuracy, organising information and creating reliable processes.',
    descriptionAr:'قد تستمتع بالتخطيط والدقة وتنظيم المعلومات وبناء إجراءات يمكن الاعتماد عليها.',
    descriptionFr:'Tu peux aimer planifier, être précis, organiser l’information et créer des processus fiables.',
    fields:['Finance and accounting','Administration and operations','Quality and compliance','Information management'],
    fieldsAr:['المالية والمحاسبة','الإدارة والعمليات','الجودة والامتثال','إدارة المعلومات'],
    fieldsFr:['Finance et comptabilité','Administration et opérations','Qualité et conformité','Gestion de l’information'],
    roles:['Accounting assistant','Operations analyst','Quality coordinator','Records or information specialist'],
    rolesAr:['مساعد محاسبة','محلل عمليات','منسق جودة','متخصص سجلات أو معلومات'],
    rolesFr:['Assistant comptable','Analyste des opérations','Coordinateur qualité','Spécialiste de l’information'],
    learning:['Organise a small dataset and create a clear summary','Practise spreadsheets and project planning','Explore basic accounting or quality-management concepts'],
    learningAr:['نظم مجموعة بيانات صغيرة وأنشئ ملخصاً واضحاً','تدرّب على الجداول وتخطيط المشاريع','استكشف مبادئ المحاسبة أو إدارة الجودة'],
    learningFr:['Organise un petit jeu de données et crée un résumé clair','Pratique les tableurs et la planification','Découvre la comptabilité ou la gestion de la qualité'],
    explore:['Create a checklist or workflow for a recurring task','Compare courses that teach careful information handling'],
    exploreAr:['أنشئ قائمة تحقق أو سير عمل لمهمة متكررة','قارن الدورات التي تعلم التعامل الدقيق مع المعلومات'],
    exploreFr:['Crée une checklist ou un processus pour une tâche régulière','Compare des formations sur la gestion rigoureuse de l’information'],
  ),
];

const careerInterest30Questions = <CareerInterestQuestion>[
  CareerInterestQuestion(id:'cr01',dimension:'realistic',prompt:'I enjoy making, fixing or improving something I can see and use.',promptAr:'أستمتع بصنع شيء ملموس أو إصلاحه أو تحسينه.',promptFr:'J’aime fabriquer, réparer ou améliorer quelque chose de concret.'),
  CareerInterestQuestion(id:'cr02',dimension:'realistic',prompt:'I would like to learn how machines, tools or physical systems work.',promptAr:'أرغب في تعلم كيفية عمل الآلات أو الأدوات أو الأنظمة المادية.',promptFr:'J’aimerais apprendre comment fonctionnent les machines, les outils ou les systèmes physiques.'),
  CareerInterestQuestion(id:'cr03',dimension:'realistic',prompt:'Practical projects interest me more when I can test the result.',promptAr:'تجذبني المشاريع التطبيقية أكثر عندما أستطيع تجربة نتائجها.',promptFr:'Les projets pratiques m’intéressent davantage lorsque je peux tester le résultat.'),
  CareerInterestQuestion(id:'cr04',dimension:'realistic',prompt:'I like activities that involve building, assembling or working outdoors.',promptAr:'أحب الأنشطة التي تتضمن البناء أو التركيب أو العمل في الخارج.',promptFr:'J’aime les activités qui impliquent de construire, assembler ou travailler dehors.'),
  CareerInterestQuestion(id:'cr05',dimension:'realistic',prompt:'I feel curious about engineering, nature, equipment or how things are produced.',promptAr:'أشعر بالفضول تجاه الهندسة أو الطبيعة أو المعدات أو طرق الإنتاج.',promptFr:'L’ingénierie, la nature, les équipements ou la fabrication éveillent ma curiosité.'),

  CareerInterestQuestion(id:'ci01',dimension:'investigative',prompt:'I enjoy investigating questions and looking for evidence-based answers.',promptAr:'أستمتع بالبحث في الأسئلة والعثور على إجابات تستند إلى الأدلة.',promptFr:'J’aime enquêter sur des questions et chercher des réponses fondées sur des preuves.'),
  CareerInterestQuestion(id:'ci02',dimension:'investigative',prompt:'I like understanding why a system behaves in a certain way.',promptAr:'أحب فهم سبب تصرف نظام ما بطريقة معينة.',promptFr:'J’aime comprendre pourquoi un système fonctionne d’une certaine manière.'),
  CareerInterestQuestion(id:'ci03',dimension:'investigative',prompt:'Solving a difficult puzzle or analysing information feels rewarding.',promptAr:'أجد متعة في حل لغز صعب أو تحليل المعلومات.',promptFr:'Résoudre une énigme difficile ou analyser des informations me stimule.'),
  CareerInterestQuestion(id:'ci04',dimension:'investigative',prompt:'I would enjoy learning science, mathematics, computing or research methods.',promptAr:'سأستمتع بتعلم العلوم أو الرياضيات أو الحوسبة أو مناهج البحث.',promptFr:'J’aimerais apprendre les sciences, les mathématiques, l’informatique ou les méthodes de recherche.'),
  CareerInterestQuestion(id:'ci05',dimension:'investigative',prompt:'Before accepting a claim, I often want to check its sources and logic.',promptAr:'قبل قبول ادعاء ما، أرغب غالباً في التحقق من مصادره ومنطقه.',promptFr:'Avant d’accepter une affirmation, je veux souvent vérifier ses sources et sa logique.'),

  CareerInterestQuestion(id:'ca01',dimension:'artistic',prompt:'I enjoy creating original stories, visuals, music or other forms of expression.',promptAr:'أستمتع بابتكار القصص أو الصور أو الموسيقى أو أشكال أخرى من التعبير.',promptFr:'J’aime créer des histoires, des visuels, de la musique ou d’autres formes d’expression originales.'),
  CareerInterestQuestion(id:'ca02',dimension:'artistic',prompt:'I like experimenting with different styles, ideas and ways to communicate.',promptAr:'أحب تجربة أساليب وأفكار وطرق مختلفة للتواصل.',promptFr:'J’aime expérimenter différents styles, idées et façons de communiquer.'),
  CareerInterestQuestion(id:'ca03',dimension:'artistic',prompt:'I notice design, colour, language or presentation in everyday things.',promptAr:'أنتبه إلى التصميم والألوان واللغة وطريقة العرض في الأشياء اليومية.',promptFr:'Je remarque le design, les couleurs, le langage et la présentation dans les objets du quotidien.'),
  CareerInterestQuestion(id:'ca04',dimension:'artistic',prompt:'I would enjoy turning an abstract idea into a creative project.',promptAr:'سأستمتع بتحويل فكرة مجردة إلى مشروع إبداعي.',promptFr:'J’aimerais transformer une idée abstraite en projet créatif.'),
  CareerInterestQuestion(id:'ca05',dimension:'artistic',prompt:'I prefer having room to develop my own approach rather than follow one fixed template.',promptAr:'أفضل امتلاك مساحة لتطوير أسلوبي بدلاً من اتباع قالب ثابت واحد.',promptFr:'Je préfère avoir la liberté de développer ma méthode plutôt que suivre un modèle fixe.'),

  CareerInterestQuestion(id:'cs01',dimension:'social',prompt:'I find it meaningful to help someone understand or learn something new.',promptAr:'أجد معنى في مساعدة شخص على الفهم أو تعلم شيء جديد.',promptFr:'Je trouve du sens à aider quelqu’un à comprendre ou apprendre quelque chose.'),
  CareerInterestQuestion(id:'cs02',dimension:'social',prompt:'I enjoy listening carefully and understanding what matters to people.',promptAr:'أستمتع بالاستماع باهتمام وفهم ما يهم الآخرين.',promptFr:'J’aime écouter attentivement et comprendre ce qui compte pour les autres.'),
  CareerInterestQuestion(id:'cs03',dimension:'social',prompt:'Working with a group toward a shared positive outcome appeals to me.',promptAr:'يجذبني العمل مع مجموعة لتحقيق نتيجة إيجابية مشتركة.',promptFr:'Travailler avec un groupe vers un résultat positif commun me plaît.'),
  CareerInterestQuestion(id:'cs04',dimension:'social',prompt:'I would like to contribute to education, health or community wellbeing.',promptAr:'أرغب في المساهمة في التعليم أو الصحة أو رفاه المجتمع.',promptFr:'J’aimerais contribuer à l’éducation, à la santé ou au bien-être collectif.'),
  CareerInterestQuestion(id:'cs05',dimension:'social',prompt:'I try to explain ideas in a way that helps others feel included.',promptAr:'أحاول شرح الأفكار بطريقة تساعد الآخرين على الشعور بالمشاركة.',promptFr:'J’essaie d’expliquer les idées de façon à inclure les autres.'),

  CareerInterestQuestion(id:'ce01',dimension:'enterprising',prompt:'I enjoy taking initiative when I see an opportunity to improve something.',promptAr:'أستمتع بالمبادرة عندما أرى فرصة لتحسين شيء ما.',promptFr:'J’aime prendre des initiatives lorsque je vois une occasion d’améliorer quelque chose.'),
  CareerInterestQuestion(id:'ce02',dimension:'enterprising',prompt:'Presenting an idea and persuading people through clear reasons interests me.',promptAr:'يجذبني عرض فكرة وإقناع الآخرين من خلال أسباب واضحة.',promptFr:'Présenter une idée et convaincre par des arguments clairs m’intéresse.'),
  CareerInterestQuestion(id:'ce03',dimension:'enterprising',prompt:'I like organising people or resources around a goal.',promptAr:'أحب تنظيم الأشخاص أو الموارد حول هدف معين.',promptFr:'J’aime organiser des personnes ou des ressources autour d’un objectif.'),
  CareerInterestQuestion(id:'ce04',dimension:'enterprising',prompt:'I would enjoy planning a small project, event or business idea.',promptAr:'سأستمتع بالتخطيط لمشروع صغير أو فعالية أو فكرة تجارية.',promptFr:'J’aimerais planifier un petit projet, un événement ou une idée d’entreprise.'),
  CareerInterestQuestion(id:'ce05',dimension:'enterprising',prompt:'I am interested in how organisations make decisions and create value.',promptAr:'أهتم بكيفية اتخاذ المؤسسات للقرارات وخلق القيمة.',promptFr:'Je m’intéresse à la façon dont les organisations prennent des décisions et créent de la valeur.'),

  CareerInterestQuestion(id:'cc01',dimension:'conventional',prompt:'I enjoy organising information so it is clear and easy to find.',promptAr:'أستمتع بتنظيم المعلومات لتكون واضحة وسهلة الوصول.',promptFr:'J’aime organiser les informations pour qu’elles soient claires et faciles à retrouver.'),
  CareerInterestQuestion(id:'cc02',dimension:'conventional',prompt:'I appreciate clear steps, reliable routines and well-defined responsibilities.',promptAr:'أقدّر الخطوات الواضحة والروتين الموثوق والمسؤوليات المحددة.',promptFr:'J’apprécie les étapes claires, les routines fiables et les responsabilités définies.'),
  CareerInterestQuestion(id:'cc03',dimension:'conventional',prompt:'I like checking details and making sure work is accurate.',promptAr:'أحب مراجعة التفاصيل والتأكد من دقة العمل.',promptFr:'J’aime vérifier les détails et m’assurer que le travail est exact.'),
  CareerInterestQuestion(id:'cc04',dimension:'conventional',prompt:'Planning schedules, budgets or processes sounds satisfying to me.',promptAr:'أجد متعة في تخطيط الجداول أو الميزانيات أو الإجراءات.',promptFr:'Planifier des calendriers, des budgets ou des processus me semble satisfaisant.'),
  CareerInterestQuestion(id:'cc05',dimension:'conventional',prompt:'I enjoy turning a messy task into an orderly, repeatable process.',promptAr:'أستمتع بتحويل مهمة فوضوية إلى عملية منظمة قابلة للتكرار.',promptFr:'J’aime transformer une tâche désordonnée en processus organisé et reproductible.'),
];

class CareerInterestResult {
  const CareerInterestResult(this.dimensionPercentages);
  final Map<String, int> dimensionPercentages;
  List<MapEntry<String, int>> get rankedDimensions {
    final entries = dimensionPercentages.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return List<MapEntry<String, int>>.unmodifiable(entries);
  }
  List<String> get topThree => rankedDimensions.take(3).map((e) => e.key).toList(growable: false);
}

CareerInterestResult assessCareerInterests30(List<int> answers) {
  if (answers.length != careerInterest30Questions.length ||
      answers.any((answer) => answer < 0 || answer > 3)) {
    throw ArgumentError('Expected 30 answers in the range 0..3.');
  }
  final scores = <String, List<int>>{
    for (final dimension in careerInterestDimensions) dimension.id: <int>[],
  };
  for (var index = 0; index < answers.length; index++) {
    scores[careerInterest30Questions[index].dimension]!.add(answers[index]);
  }
  return CareerInterestResult({
    for (final dimension in careerInterestDimensions)
      dimension.id: ((scores[dimension.id]!.reduce((a, b) => a + b) /
                  (scores[dimension.id]!.length * 3)) * 100).round(),
  });
}
