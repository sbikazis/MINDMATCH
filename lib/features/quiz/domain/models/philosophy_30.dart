/// Philosophical reflection inventory. Educational exploration, not a validated typology.
class PhilosophyApproach {
  const PhilosophyApproach({
    required this.id, required this.name, required this.nameAr, required this.nameFr,
    required this.summary, required this.summaryAr, required this.summaryFr,
    required this.thinkers, required this.thinkersAr, required this.thinkersFr,
    required this.principles, required this.principlesAr, required this.principlesFr,
    required this.agreements, required this.agreementsAr, required this.agreementsFr,
    required this.tensions, required this.tensionsAr, required this.tensionsFr,
    required this.prompt, required this.promptAr, required this.promptFr,
  });
  final String id;
  final String name, nameAr, nameFr;
  final String summary, summaryAr, summaryFr;
  final List<String> thinkers, thinkersAr, thinkersFr;
  final List<String> principles, principlesAr, principlesFr;
  final List<String> agreements, agreementsAr, agreementsFr;
  final List<String> tensions, tensionsAr, tensionsFr;
  final String prompt, promptAr, promptFr;
}

class PhilosophyQuestion {
  const PhilosophyQuestion({required this.id, required this.approach, required this.en, required this.ar, required this.fr});
  final String id, approach, en, ar, fr;
  String localized(String language) => language == 'ar' ? ar : language == 'fr' ? fr : en;
}

const philosophyApproaches = <PhilosophyApproach>[
  PhilosophyApproach(
    id:'stoicism', name:'Stoicism', nameAr:'الرواقية', nameFr:'Stoïcisme',
    summary:'A practical tradition that distinguishes what is within our influence from what is not, and emphasises thoughtful judgement, virtue and steadiness.',
    summaryAr:'تقليد عملي يميز بين ما يقع ضمن تأثيرنا وما لا نتحكم فيه، ويركز على الحكم المتزن والفضيلة والثبات.',
    summaryFr:'Une tradition pratique qui distingue ce qui dépend de nous de ce qui n’en dépend pas, et valorise le jugement, la vertu et la constance.',
    thinkers:['Zeno of Citium','Epictetus','Seneca','Marcus Aurelius'], thinkersAr:['زينون الرواقي','إبيكتيتوس','سينيكا','ماركوس أوريليوس'], thinkersFr:['Zénon de Kition','Épictète','Sénèque','Marc Aurèle'],
    principles:['Focus effort on choices and responses within your control.','Examine first impressions before accepting them.','Treat wisdom, justice, courage and moderation as central virtues.'],
    principlesAr:['وجّه جهدك إلى اختياراتك واستجاباتك التي تستطيع التحكم فيها.','افحص الانطباعات الأولى قبل قبولها.','اجعل الحكمة والعدل والشجاعة والاعتدال فضائل أساسية.'],
    principlesFr:['Concentre tes efforts sur tes choix et réactions maîtrisables.','Examine les premières impressions avant de les accepter.','Place la sagesse, la justice, le courage et la modération au cœur des vertus.'],
    agreements:['Virtue ethics: character matters more than image.','Pragmatism: practice and habits shape daily life.'], agreementsAr:['أخلاق الفضيلة: الخُلُق أهم من الصورة.','البراغماتية: الممارسة والعادات تشكل الحياة اليومية.'], agreementsFr:['Éthique des vertus : le caractère compte plus que l’image.','Pragmatisme : les habitudes façonnent la vie quotidienne.'],
    tensions:['Some existentialists place more emphasis on creating meaning through personal choice.','Some consequentialists judge actions more by outcomes than by character.'], tensionsAr:['يركز بعض الوجوديين أكثر على صنع المعنى بالاختيار الشخصي.','يقيم بعض النفعيين الأفعال بالنتائج أكثر من تقييمهم للفضيلة.'], tensionsFr:['Certains existentialistes insistent davantage sur le sens créé par le choix personnel.','Certains conséquentialistes évaluent surtout les résultats plutôt que le caractère.'],
    prompt:'What response is within my control, and what virtue would guide it?', promptAr:'ما الاستجابة التي أتحكم فيها، وأي فضيلة ينبغي أن توجهها؟', promptFr:'Quelle réaction dépend de moi, et quelle vertu devrait la guider ?',
  ),
  PhilosophyApproach(
    id:'existentialism', name:'Existentialism', nameAr:'الوجودية', nameFr:'Existentialisme',
    summary:'A diverse family of thought exploring freedom, responsibility, lived experience, authenticity and the search or creation of meaning.',
    summaryAr:'عائلة فكرية متنوعة تستكشف الحرية والمسؤولية والتجربة المعيشة والأصالة والبحث عن المعنى أو صنعه.',
    summaryFr:'Une famille de pensées diverse qui explore la liberté, la responsabilité, l’expérience vécue, l’authenticité et la quête ou création du sens.',
    thinkers:['Søren Kierkegaard','Jean-Paul Sartre','Simone de Beauvoir','Albert Camus'], thinkersAr:['سورين كيركغارد','جان بول سارتر','سيمون دي بوفوار','ألبير كامو'], thinkersFr:['Søren Kierkegaard','Jean-Paul Sartre','Simone de Beauvoir','Albert Camus'],
    principles:['Choices help shape who we become.','Freedom is connected to responsibility.','Meaning is not always given in advance; it may be questioned, pursued or created.'],
    principlesAr:['تسهم الاختيارات في تشكيل من نصبح عليه.','ترتبط الحرية بالمسؤولية.','لا يكون المعنى معطى سلفاً دائماً؛ فقد نبحث عنه أو نصنعه.'],
    principlesFr:['Nos choix contribuent à façonner ce que nous devenons.','La liberté est liée à la responsabilité.','Le sens n’est pas toujours donné d’avance : il peut être questionné ou construit.'],
    agreements:['Humanism: lived dignity and human experience matter.','Pragmatism: ideas become meaningful in lived situations.'], agreementsAr:['الإنسانية: كرامة الإنسان وتجربته مهمتان.','البراغماتية: تتضح الأفكار في المواقف المعيشة.'], agreementsFr:['Humanisme : la dignité et l’expérience humaines comptent.','Pragmatisme : les idées prennent sens dans les situations vécues.'],
    tensions:['Deterministic accounts can leave less room for radical freedom.','Stoicism often emphasises disciplined response more than open-ended self-creation.'], tensionsAr:['قد تترك التفسيرات الحتمية مساحة أقل للحرية الجذرية.','تركز الرواقية غالباً على ضبط الاستجابة أكثر من التركيز على صناعة الذات المفتوحة.'], tensionsFr:['Les visions déterministes laissent parfois moins de place à la liberté radicale.','Le stoïcisme insiste souvent davantage sur la maîtrise de la réponse que sur l’auto-création.'],
    prompt:'Which choice would feel honest and responsible, even if it is difficult?', promptAr:'أي اختيار سيكون صادقاً ومسؤولاً حتى إن كان صعباً؟', promptFr:'Quel choix semblerait honnête et responsable, même s’il est difficile ?',
  ),
  PhilosophyApproach(
    id:'pragmatism', name:'Pragmatism', nameAr:'البراغماتية', nameFr:'Pragmatisme',
    summary:'A tradition that examines ideas through inquiry, experience and their practical consequences, while treating beliefs as open to revision.',
    summaryAr:'تقليد يفحص الأفكار عبر البحث والتجربة ونتائجها العملية، ويعامل المعتقدات باعتبارها قابلة للمراجعة.',
    summaryFr:'Une tradition qui examine les idées par l’enquête, l’expérience et leurs conséquences pratiques, en laissant les croyances révisables.',
    thinkers:['Charles S. Peirce','William James','John Dewey'], thinkersAr:['تشارلز ساندرز بيرس','ويليام جيمس','جون ديوي'], thinkersFr:['Charles S. Peirce','William James','John Dewey'],
    principles:['Test ideas through careful inquiry and experience.','Consider what difference a belief makes in practice.','Revise conclusions when better evidence or consequences appear.'],
    principlesAr:['اختبر الأفكار بالبحث الدقيق والتجربة.','تأمل الفرق الذي يحدثه الاعتقاد في الممارسة.','راجع الاستنتاجات عند ظهور أدلة أو نتائج أفضل.'],
    principlesFr:['Mets les idées à l’épreuve par l’enquête et l’expérience.','Observe les effets concrets d’une croyance.','Révise tes conclusions lorsque de meilleures preuves apparaissent.'],
    agreements:['Empiricism: experience and observation inform knowledge.','Humanism: ideas can help improve shared life.'], agreementsAr:['التجريبية: الخبرة والملاحظة تسهمان في المعرفة.','الإنسانية: يمكن للأفكار تحسين الحياة المشتركة.'], agreementsFr:['Empirisme : l’expérience et l’observation nourrissent la connaissance.','Humanisme : les idées peuvent améliorer la vie commune.'],
    tensions:['Purely abstract systems may seem incomplete without practical testing.','Some moral theories defend principles even when immediate outcomes are uncertain.'], tensionsAr:['قد تبدو الأنظمة المجردة وحدها غير مكتملة دون اختبار عملي.','تدافع بعض النظريات الأخلاقية عن المبادئ حتى عندما تكون النتائج الفورية غير واضحة.'], tensionsFr:['Les systèmes purement abstraits peuvent sembler incomplets sans mise à l’épreuve.','Certaines théories morales défendent des principes malgré l’incertitude des résultats immédiats.'],
    prompt:'What observation or small experiment could help me test this idea?', promptAr:'ما الملاحظة أو التجربة الصغيرة التي تساعدني على اختبار هذه الفكرة؟', promptFr:'Quelle observation ou petite expérience pourrait tester cette idée ?',
  ),
  PhilosophyApproach(
    id:'rationalism', name:'Rationalism', nameAr:'العقلانية', nameFr:'Rationalisme',
    summary:'An epistemological approach that gives reason, logical structure and argument a central role in evaluating claims and building knowledge.',
    summaryAr:'اتجاه معرفي يمنح العقل والبنية المنطقية والحجة دوراً مركزياً في تقييم الادعاءات وبناء المعرفة.',
    summaryFr:'Une approche de la connaissance qui accorde un rôle central à la raison, à la logique et à l’argumentation.',
    thinkers:['René Descartes','Baruch Spinoza','Gottfried Wilhelm Leibniz'], thinkersAr:['رينيه ديكارت','باروخ سبينوزا','غوتفريد لايبنتز'], thinkersFr:['René Descartes','Baruch Spinoza','Gottfried Wilhelm Leibniz'],
    principles:['Ask whether conclusions follow logically from their premises.','Clarify concepts and expose hidden assumptions.','Reason can provide knowledge not reducible to a single observation.'],
    principlesAr:['اسأل هل تتبع النتائج منطقياً من المقدمات.','وضّح المفاهيم واكشف الافتراضات الخفية.','يمكن للعقل أن يقدم معرفة لا تختزل في ملاحظة واحدة.'],
    principlesFr:['Vérifie si les conclusions découlent logiquement des prémisses.','Clarifie les concepts et révèle les présupposés.','La raison peut apporter des connaissances qui ne se réduisent pas à une observation isolée.'],
    agreements:['Stoicism: examine judgements rather than react automatically.','Virtue ethics: practical wisdom involves sound judgement.'], agreementsAr:['الرواقية: افحص الأحكام بدلاً من الاستجابة التلقائية.','أخلاق الفضيلة: الحكمة العملية تتطلب حكماً سليماً.'], agreementsFr:['Stoïcisme : examine les jugements plutôt que réagir automatiquement.','Éthique des vertus : la sagesse pratique demande un jugement juste.'],
    tensions:['Empiricism stresses that experience is indispensable to many claims about the world.','Pragmatism asks how reasoning works in inquiry and practice.'], tensionsAr:['تؤكد التجريبية أن الخبرة لا غنى عنها في كثير من ادعاءاتنا عن العالم.','تسأل البراغماتية كيف يعمل الاستدلال في البحث والممارسة.'], tensionsFr:['L’empirisme souligne le rôle indispensable de l’expérience pour de nombreuses affirmations.','Le pragmatisme demande comment le raisonnement fonctionne dans l’enquête et la pratique.'],
    prompt:'Are my reasons valid, and what assumptions do they depend on?', promptAr:'هل أسبابي سليمة؟ وعلى أي افتراضات تعتمد؟', promptFr:'Mes raisons sont-elles valides, et sur quels présupposés reposent-elles ?',
  ),
  PhilosophyApproach(
    id:'empiricism', name:'Empiricism', nameAr:'التجريبية', nameFr:'Empirisme',
    summary:'An approach to knowledge that gives observation, experience and evidence a foundational role, while recognising the need to interpret them carefully.',
    summaryAr:'اتجاه معرفي يمنح الملاحظة والخبرة والأدلة دوراً أساسياً، مع الاعتراف بالحاجة إلى تفسيرها بحذر.',
    summaryFr:'Une approche de la connaissance qui accorde un rôle fondamental à l’observation, à l’expérience et aux preuves.',
    thinkers:['John Locke','George Berkeley','David Hume'], thinkersAr:['جون لوك','جورج باركلي','ديفيد هيوم'], thinkersFr:['John Locke','George Berkeley','David Hume'],
    principles:['Ground claims about the world in observation where possible.','Distinguish what is observed from what is inferred.','Treat evidence as revisable and consider alternative explanations.'],
    principlesAr:['استند في ادعاءاتك عن العالم إلى الملاحظة متى أمكن.','ميّز بين ما تلاحظه وما تستنتجه.','اعتبر الأدلة قابلة للمراجعة وفكر في تفسيرات بديلة.'],
    principlesFr:['Appuie les affirmations sur le monde sur l’observation lorsque c’est possible.','Distingue ce qui est observé de ce qui est déduit.','Considère les preuves comme révisables et examine d’autres explications.'],
    agreements:['Pragmatism: inquiry and experience help test ideas.','Scientific realism: evidence constrains plausible explanations.'], agreementsAr:['البراغماتية: البحث والخبرة يساعدان على اختبار الأفكار.','الواقعية العلمية: الأدلة تقيد التفسيرات المعقولة.'], agreementsFr:['Pragmatisme : l’enquête et l’expérience mettent les idées à l’épreuve.','Réalisme scientifique : les preuves limitent les explications plausibles.'],
    tensions:['Rationalism gives reason a stronger independent role in some kinds of knowledge.','Ethical principles cannot always be settled by observation alone.'], tensionsAr:['تمنح العقلانية العقل دوراً مستقلاً أقوى في بعض أنواع المعرفة.','لا يمكن حسم المبادئ الأخلاقية بالملاحظة وحدها دائماً.'], tensionsFr:['Le rationalisme donne à la raison un rôle indépendant plus fort dans certains savoirs.','Les principes éthiques ne se tranchent pas toujours par la seule observation.'],
    prompt:'What evidence would change my mind, and what might I be overlooking?', promptAr:'ما الدليل الذي قد يغير رأيي، وما الذي ربما أغفلته؟', promptFr:'Quelle preuve pourrait me faire changer d’avis, et qu’est-ce que je néglige ?',
  ),
  PhilosophyApproach(
    id:'humanism', name:'Humanism', nameAr:'الإنسانية', nameFr:'Humanisme',
    summary:'A broad family of approaches that foreground human dignity, agency, learning, flourishing and the possibility of improving shared life.',
    summaryAr:'عائلة واسعة من الاتجاهات تضع كرامة الإنسان وقدرته على الفعل والتعلم والازدهار وإمكان تحسين الحياة المشتركة في المقدمة.',
    summaryFr:'Une vaste famille d’approches qui met en avant la dignité humaine, l’autonomie, l’apprentissage et l’amélioration de la vie commune.',
    thinkers:['Erasmus','Giovanni Pico della Mirandola','Martha Nussbaum'], thinkersAr:['إيراسموس','جيوفاني بيكو ديلا ميراندولا','مارثا نوسباوم'], thinkersFr:['Érasme','Giovanni Pico della Mirandola','Martha Nussbaum'],
    principles:['Respect human dignity and the capacity to learn.','Support conditions in which people can develop their abilities.','Use critical inquiry and education to improve society.'],
    principlesAr:['احترم كرامة الإنسان وقدرته على التعلم.','ادعم الظروف التي تتيح للناس تنمية قدراتهم.','استخدم التفكير النقدي والتعليم لتحسين المجتمع.'],
    principlesFr:['Respecte la dignité humaine et la capacité d’apprendre.','Soutiens les conditions qui permettent aux personnes de développer leurs capacités.','Utilise l’enquête critique et l’éducation pour améliorer la société.'],
    agreements:['Existentialism: individual experience and agency matter.','Virtue ethics: human flourishing is a central ethical concern.'], agreementsAr:['الوجودية: تجربة الفرد وقدرته على الاختيار مهمتان.','أخلاق الفضيلة: ازدهار الإنسان قضية أخلاقية مركزية.'], agreementsFr:['Existentialisme : l’expérience et l’autonomie individuelles comptent.','Éthique des vertus : l’épanouissement humain est une préoccupation centrale.'],
    tensions:['Some religious or metaphysical traditions ground dignity in sources beyond human agency.','Individual freedom may conflict with collective duties in difficult cases.'], tensionsAr:['تؤسس بعض التقاليد الدينية أو الميتافيزيقية الكرامة في مصادر تتجاوز الفعل الإنساني.','قد تتعارض الحرية الفردية مع الواجبات الجماعية في حالات صعبة.'], tensionsFr:['Certaines traditions religieuses ou métaphysiques fondent la dignité au-delà de l’autonomie humaine.','La liberté individuelle peut entrer en tension avec les devoirs collectifs.'],
    prompt:'What would protect dignity and help people flourish in this situation?', promptAr:'ما الذي يحمي الكرامة ويساعد الناس على الازدهار في هذا الموقف؟', promptFr:'Qu’est-ce qui protégerait la dignité et aiderait les personnes à s’épanouir ici ?',
  ),
  PhilosophyApproach(
    id:'virtue_ethics', name:'Virtue Ethics', nameAr:'أخلاق الفضيلة', nameFr:'Éthique des vertus',
    summary:'An ethical tradition focused on character, practical wisdom, habits and the question of what kind of person one is becoming.',
    summaryAr:'تقليد أخلاقي يركز على الخُلُق والحكمة العملية والعادات وسؤال نوع الإنسان الذي نصبح عليه.',
    summaryFr:'Une tradition éthique centrée sur le caractère, la sagesse pratique, les habitudes et la personne que l’on devient.',
    thinkers:['Aristotle','Confucius','Alasdair MacIntyre'], thinkersAr:['أرسطو','كونفوشيوس','ألسدير ماكنتاير'], thinkersFr:['Aristote','Confucius','Alasdair MacIntyre'],
    principles:['Cultivate virtues through repeated practice.','Use practical wisdom to respond to the details of a situation.','Ask what a good and flourishing life looks like.'],
    principlesAr:['نمِّ الفضائل بالممارسة المتكررة.','استخدم الحكمة العملية للاستجابة لتفاصيل الموقف.','اسأل كيف تبدو الحياة الجيدة والمزدهرة.'],
    principlesFr:['Cultive les vertus par la pratique répétée.','Utilise la sagesse pratique pour répondre aux détails d’une situation.','Demande-toi à quoi ressemble une vie bonne et épanouie.'],
    agreements:['Stoicism: character and virtue are central.','Humanism: flourishing is an important ethical aim.'], agreementsAr:['الرواقية: الخُلُق والفضيلة في المركز.','الإنسانية: الازدهار غاية أخلاقية مهمة.'], agreementsFr:['Stoïcisme : le caractère et la vertu sont centraux.','Humanisme : l’épanouissement est un objectif éthique important.'],
    tensions:['Consequentialism evaluates acts primarily by their outcomes.','Rule-based ethics may give duties priority over character.'], tensionsAr:['تقيم العواقبية الأفعال أساساً بحسب نتائجها.','قد تمنح الأخلاق القائمة على القواعد الواجبات أولوية على الخُلُق.'], tensionsFr:['Le conséquentialisme évalue surtout les actes par leurs résultats.','Les éthiques des règles peuvent donner priorité aux devoirs plutôt qu’au caractère.'],
    prompt:'Which quality would I want to practise consistently in this situation?', promptAr:'أي صفة أريد أن أمارسها باستمرار في هذا الموقف؟', promptFr:'Quelle qualité voudrais-je pratiquer régulièrement dans cette situation ?',
  ),
  PhilosophyApproach(
    id:'consequentialism', name:'Consequentialism', nameAr:'العواقبية', nameFr:'Conséquentialisme',
    summary:'A family of ethical theories that evaluates choices partly or primarily by the consequences they produce for those affected.',
    summaryAr:'عائلة من النظريات الأخلاقية تقيم الاختيارات جزئياً أو أساساً بحسب النتائج التي تنتجها للمتأثرين بها.',
    summaryFr:'Une famille de théories éthiques qui évalue les choix en partie ou principalement selon leurs conséquences pour les personnes concernées.',
    thinkers:['Jeremy Bentham','John Stuart Mill','Peter Singer'], thinkersAr:['جيريمي بنثام','جون ستيوارت ميل','بيتر سينغر'], thinkersFr:['Jeremy Bentham','John Stuart Mill','Peter Singer'],
    principles:['Consider who is affected and how.','Compare likely benefits, harms and long-term effects.','Make room for uncertainty and unintended consequences.'],
    principlesAr:['تأمل من سيتأثر وكيف.','قارن المنافع والأضرار والآثار طويلة المدى المتوقعة.','اترك مجالاً لعدم اليقين والنتائج غير المقصودة.'],
    principlesFr:['Considère qui est concerné et de quelle manière.','Compare les bénéfices, les torts et les effets à long terme probables.','Tiens compte de l’incertitude et des conséquences imprévues.'],
    agreements:['Pragmatism: outcomes help us assess decisions.','Humanism: the wellbeing of people matters.'], agreementsAr:['البراغماتية: تساعد النتائج في تقييم القرارات.','الإنسانية: رفاه الناس مهم.'], agreementsFr:['Pragmatisme : les résultats aident à évaluer les décisions.','Humanisme : le bien-être des personnes compte.'],
    tensions:['Virtue ethics asks about character, not outcomes alone.','Duty-based ethics may reject an action even when it seems beneficial overall.'], tensionsAr:['تسأل أخلاق الفضيلة عن الخُلُق لا عن النتائج وحدها.','قد ترفض أخلاق الواجب فعلاً حتى لو بدا نافعاً إجمالاً.'], tensionsFr:['L’éthique des vertus interroge le caractère, pas seulement les résultats.','Une éthique du devoir peut refuser un acte même s’il semble globalement bénéfique.'],
    prompt:'Who could be affected, and what are the likely short- and long-term consequences?', promptAr:'من قد يتأثر، وما النتائج المحتملة على المدى القريب والبعيد؟', promptFr:'Qui pourrait être concerné, et quelles seraient les conséquences à court et long terme ?',
  ),
];

const philosophy30Questions = <PhilosophyQuestion>[
  PhilosophyQuestion(id:'ph01',approach:'stoicism',en:'When a setback happens, I first separate what I can influence from what I cannot.',ar:'عندما تحدث عقبة، أميز أولاً بين ما أستطيع التأثير فيه وما لا أستطيع.',fr:'Face à un obstacle, je distingue d’abord ce que je peux influencer de ce qui m’échappe.'),
  PhilosophyQuestion(id:'ph02',approach:'stoicism',en:'I try to pause and examine my first judgement before reacting.',ar:'أحاول التوقف وفحص حكمي الأول قبل أن أتصرف.',fr:'J’essaie de faire une pause et d’examiner mon premier jugement avant de réagir.'),
  PhilosophyQuestion(id:'ph03',approach:'stoicism',en:'Acting fairly matters even when doing so is inconvenient.',ar:'التصرف بعدل مهم حتى عندما يكون ذلك غير مريح.',fr:'Agir avec justice compte même lorsque cela est peu pratique.'),
  PhilosophyQuestion(id:'ph04',approach:'stoicism',en:'I value calm, deliberate responses more than winning every disagreement.',ar:'أقدر الاستجابات الهادئة والمتأنية أكثر من الفوز بكل خلاف.',fr:'Je valorise les réponses calmes et réfléchies plus que le fait de gagner chaque désaccord.'),
  PhilosophyQuestion(id:'ph05',approach:'existentialism',en:'My choices help shape the person I become.',ar:'تسهم اختياراتي في تشكيل الشخص الذي أصبح عليه.',fr:'Mes choix contribuent à façonner la personne que je deviens.'),
  PhilosophyQuestion(id:'ph06',approach:'existentialism',en:'I feel responsible for deciding which values I genuinely stand behind.',ar:'أشعر بمسؤولية تحديد القيم التي أؤمن بها فعلاً.',fr:'Je me sens responsable de choisir les valeurs que je défends réellement.'),
  PhilosophyQuestion(id:'ph07',approach:'existentialism',en:'I would rather question an expected path than follow it without reflection.',ar:'أفضل التساؤل حول مسار متوقع بدلاً من اتباعه دون تفكير.',fr:'Je préfère questionner un parcours attendu plutôt que le suivre sans réflexion.'),
  PhilosophyQuestion(id:'ph08',approach:'existentialism',en:'Finding meaning can require honest engagement with uncertainty.',ar:'قد يتطلب العثور على المعنى مواجهة عدم اليقين بصدق.',fr:'Trouver du sens peut demander d’affronter honnêtement l’incertitude.'),
  PhilosophyQuestion(id:'ph09',approach:'pragmatism',en:'I judge an idea partly by what changes when people put it into practice.',ar:'أقيّم الفكرة جزئياً بما يتغير عندما يطبقها الناس.',fr:'J’évalue une idée en partie par ce qui change lorsqu’on la met en pratique.'),
  PhilosophyQuestion(id:'ph10',approach:'pragmatism',en:'I am willing to revise a belief when experience challenges it.',ar:'أنا مستعد لمراجعة اعتقاد عندما تتحداه التجربة.',fr:'Je suis prêt à réviser une croyance lorsque l’expérience la remet en question.'),
  PhilosophyQuestion(id:'ph11',approach:'pragmatism',en:'Trying a small, careful experiment can be better than debating endlessly.',ar:'قد تكون تجربة صغيرة ومدروسة أفضل من نقاش لا ينتهي.',fr:'Une petite expérience bien pensée peut valoir mieux qu’un débat sans fin.'),
  PhilosophyQuestion(id:'ph12',approach:'pragmatism',en:'I prefer solutions that can be adjusted as we learn more.',ar:'أفضل الحلول التي يمكن تعديلها كلما تعلمنا المزيد.',fr:'Je préfère les solutions ajustables à mesure que l’on apprend.'),
  PhilosophyQuestion(id:'ph13',approach:'rationalism',en:'A convincing conclusion should follow from clear reasons.',ar:'ينبغي أن تستند النتيجة المقنعة إلى أسباب واضحة.',fr:'Une conclusion convaincante doit découler de raisons claires.'),
  PhilosophyQuestion(id:'ph14',approach:'rationalism',en:'I like identifying assumptions hidden inside an argument.',ar:'أحب تحديد الافتراضات الخفية داخل الحجة.',fr:'J’aime repérer les présupposés cachés dans un argument.'),
  PhilosophyQuestion(id:'ph15',approach:'rationalism',en:'Logical consistency matters even when an idea is popular.',ar:'الاتساق المنطقي مهم حتى عندما تكون الفكرة شائعة.',fr:'La cohérence logique compte même lorsqu’une idée est populaire.'),
  PhilosophyQuestion(id:'ph16',approach:'rationalism',en:'I often clarify definitions before discussing a difficult question.',ar:'غالباً ما أوضح التعريفات قبل مناقشة سؤال صعب.',fr:'Je clarifie souvent les définitions avant de discuter une question difficile.'),
  PhilosophyQuestion(id:'ph17',approach:'empiricism',en:'For claims about the world, I look for observations or evidence I can check.',ar:'في الادعاءات المتعلقة بالعالم، أبحث عن ملاحظات أو أدلة يمكن التحقق منها.',fr:'Pour les affirmations sur le monde, je cherche des observations ou des preuves vérifiables.'),
  PhilosophyQuestion(id:'ph18',approach:'empiricism',en:'I distinguish what I directly observed from what I inferred.',ar:'أميز بين ما لاحظته مباشرة وما استنتجته.',fr:'Je distingue ce que j’ai observé directement de ce que j’ai déduit.'),
  PhilosophyQuestion(id:'ph19',approach:'empiricism',en:'I want to compare alternative explanations before settling on one.',ar:'أرغب في مقارنة التفسيرات البديلة قبل اعتماد أحدها.',fr:'Je veux comparer plusieurs explications avant d’en retenir une.'),
  PhilosophyQuestion(id:'ph20',approach:'empiricism',en:'New reliable evidence should be able to change a confident opinion.',ar:'ينبغي أن تكون الأدلة الجديدة الموثوقة قادرة على تغيير رأي واثق.',fr:'De nouvelles preuves fiables devraient pouvoir modifier un avis assuré.'),
  PhilosophyQuestion(id:'ph21',approach:'humanism',en:'A good decision should respect the dignity of everyone affected.',ar:'ينبغي للقرار الجيد أن يحترم كرامة كل من يتأثر به.',fr:'Une bonne décision devrait respecter la dignité de toutes les personnes concernées.'),
  PhilosophyQuestion(id:'ph22',approach:'humanism',en:'Education and open inquiry can help people build a better shared world.',ar:'يمكن للتعليم والبحث المفتوح مساعدة الناس على بناء عالم مشترك أفضل.',fr:'L’éducation et la recherche ouverte peuvent aider à construire un monde commun meilleur.'),
  PhilosophyQuestion(id:'ph23',approach:'humanism',en:'I value giving people room to learn, grow and make meaningful choices.',ar:'أقدر منح الناس مساحة للتعلم والنمو واتخاذ اختيارات ذات معنى.',fr:'J’accorde de l’importance à laisser chacun apprendre, grandir et faire des choix porteurs de sens.'),
  PhilosophyQuestion(id:'ph24',approach:'humanism',en:'The wellbeing of a community matters alongside individual achievement.',ar:'رفاه المجتمع مهم إلى جانب إنجاز الفرد.',fr:'Le bien-être d’une communauté compte autant que les réussites individuelles.'),
  PhilosophyQuestion(id:'ph25',approach:'virtue_ethics',en:'I ask what kind of character a repeated choice is helping me develop.',ar:'أسأل نفسي أي نوع من الخُلُق يساعدني الاختيار المتكرر على تنميته.',fr:'Je me demande quel caractère un choix répété m’aide à développer.'),
  PhilosophyQuestion(id:'ph26',approach:'virtue_ethics',en:'Good judgement involves understanding the details of a situation, not just following a slogan.',ar:'يتطلب الحكم الجيد فهم تفاصيل الموقف لا مجرد اتباع شعار.',fr:'Un bon jugement demande de comprendre les détails d’une situation, pas seulement de suivre un slogan.'),
  PhilosophyQuestion(id:'ph27',approach:'virtue_ethics',en:'I believe patience, courage and fairness grow through practice.',ar:'أعتقد أن الصبر والشجاعة والإنصاف تنمو بالممارسة.',fr:'Je pense que la patience, le courage et l’équité se développent par la pratique.'),
  PhilosophyQuestion(id:'ph28',approach:'consequentialism',en:'Before deciding, I consider who may benefit and who may bear the costs.',ar:'قبل اتخاذ القرار، أفكر فيمن قد يستفيد ومن قد يتحمل التكاليف.',fr:'Avant de décider, je réfléchis à qui pourrait bénéficier et qui pourrait supporter les coûts.'),
  PhilosophyQuestion(id:'ph29',approach:'consequentialism',en:'Long-term effects matter, even when immediate results look attractive.',ar:'الآثار طويلة المدى مهمة حتى عندما تبدو النتائج الفورية جذابة.',fr:'Les effets à long terme comptent, même si les résultats immédiats semblent séduisants.'),
  PhilosophyQuestion(id:'ph30',approach:'consequentialism',en:'When options are difficult, I compare the likely effects of each choice on everyone involved.',ar:'عندما تكون الخيارات صعبة، أقارن الآثار المحتملة لكل اختيار على جميع المعنيين.',fr:'Lorsque les choix sont difficiles, je compare leurs effets probables sur toutes les personnes concernées.'),
];

class PhilosophyResult {
  const PhilosophyResult(this.percentages);
  final Map<String, int> percentages;
  List<MapEntry<String, int>> get ranked {
    final values = percentages.entries.toList()..sort((a,b) => b.value.compareTo(a.value));
    return List<MapEntry<String,int>>.unmodifiable(values);
  }
  List<String> get leading => ranked.take(3).map((e)=>e.key).toList(growable:false);
}
PhilosophyResult assessPhilosophy30(List<int> answers) {
  if (answers.length != philosophy30Questions.length || answers.any((v)=>v<0 || v>3)) {
    throw ArgumentError('Expected 30 answers in the range 0..3.');
  }
  final values = <String,List<int>>{for(final a in philosophyApproaches) a.id:<int>[]};
  for(var i=0;i<answers.length;i++){ values[philosophy30Questions[i].approach]!.add(answers[i]); }
  return PhilosophyResult({
    for(final a in philosophyApproaches)
      a.id: ((values[a.id]!.fold<int>(0,(s,v)=>s+v)/(values[a.id]!.length*3))*100).round(),
  });
}
