import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_identity_questions.dart';

const personalityLabQuestions = <QuizQuestion>[
  QuizQuestion(id:'p_social1',category:'PERSONALITY · ENERGY',prompt:'After a busy week, what restores you most?',options:['A lively evening with friends','A shared activity with a small group','Quiet time on my own','A calm day with one close person']),
  QuizQuestion(id:'p_social2',category:'PERSONALITY · ENERGY',prompt:'In a new group, you usually…',options:['Start conversations naturally','Join in once there is a topic','Observe before speaking','Prefer one-to-one conversations']),
  QuizQuestion(id:'p_focus1',category:'PERSONALITY · INFORMATION',prompt:'When learning something, you prefer…',options:['Clear facts and real examples','A practical demonstration','The big idea behind it','Exploring possibilities and connections']),
  QuizQuestion(id:'p_focus2',category:'PERSONALITY · INFORMATION',prompt:'Which description feels more natural?',options:['I notice details others miss','I trust what I can verify','I look for patterns and meaning','I imagine what could happen next']),
  QuizQuestion(id:'p_decide1',category:'PERSONALITY · DECISIONS',prompt:'When making a difficult decision, you lean on…',options:['Consistency and clear logic','Evidence and fair criteria',"People's needs and values",'How the choice affects relationships']),
  QuizQuestion(id:'p_decide2',category:'PERSONALITY · DECISIONS',prompt:'A friend asks for honest feedback. You focus on…',options:['What is accurate, even if direct','A practical way to improve','How to be honest and considerate','Encouraging them while being truthful']),
  QuizQuestion(id:'p_plan1',category:'PERSONALITY · STRUCTURE',prompt:'Your ideal approach to a project is…',options:['Set milestones and follow a plan','Organize the steps before starting','Explore first, then decide','Keep options open as ideas evolve']),
  QuizQuestion(id:'p_plan2',category:'PERSONALITY · STRUCTURE',prompt:'When plans suddenly change, you…',options:['Prefer to quickly restore a clear plan','Reorganize and set new priorities','Adapt as new options appear','Enjoy the freedom to improvise']),
  QuizQuestion(id:'p_social3',category:'PERSONALITY · ENERGY',prompt:'When you have an exciting idea, your first instinct is to…',options:['Talk it through with someone','Bring a few people together','Think it through privately','Write it down and develop it alone']),
  QuizQuestion(id:'p_social4',category:'PERSONALITY · ENERGY',prompt:'Which setting helps you feel most switched on?',options:['A lively group exchange','A focused conversation','A quiet place to concentrate','Time alone to recharge']),
  QuizQuestion(id:'p_focus3',category:'PERSONALITY · INFORMATION',prompt:'When someone explains a new idea, you first want…',options:['A real example of how it works','The practical steps involved','The wider meaning behind it','The possibilities it could unlock']),
  QuizQuestion(id:'p_focus4',category:'PERSONALITY · INFORMATION',prompt:'Which task feels more natural?',options:['Improve something that already works','Notice what needs fixing today','Imagine a different way things could work','Connect ideas that seem unrelated']),
  QuizQuestion(id:'p_decide3',category:'PERSONALITY · DECISIONS',prompt:'Two people disagree. What helps you judge the situation?',options:['Separate facts from assumptions','Apply the same standard to both','Understand what each person values','Consider how each person is affected']),
  QuizQuestion(id:'p_decide4',category:'PERSONALITY · DECISIONS',prompt:'A difficult choice has a clear practical answer, but someone may feel hurt. You…',options:['Choose the consistent option and explain why','Focus on the fairest outcome','Look for a solution that respects feelings','Talk with those affected before deciding']),
  QuizQuestion(id:'p_plan3',category:'PERSONALITY · STRUCTURE',prompt:'How do you prefer to approach a free weekend?',options:['Decide the plan early','Keep a short list of priorities','Choose as the weekend unfolds','Leave it open for spontaneous ideas']),
  QuizQuestion(id:'p_plan4',category:'PERSONALITY · STRUCTURE',prompt:'A project has several possible directions. You prefer to…',options:['Choose a direction and set deadlines','Break the work into clear stages','Explore a few options before committing','Keep experimenting until one feels right']),
  QuizQuestion(id:'t_problem',category:'THINKING · STRATEGY',prompt:'A problem has no obvious answer. Your first move?',options:['Break it into smaller parts','Look for reliable examples','Try an unusual angle','Ask someone to challenge my assumptions']),
  QuizQuestion(id:'t_evidence',category:'THINKING · STRATEGY',prompt:'Which clue do you trust most?',options:['A result I can reproduce','Several sources agreeing','A pattern across different cases','A fresh possibility worth testing']),
  QuizQuestion(id:'t_pattern',category:'THINKING · STRATEGY',prompt:'You have to learn a complex topic. You…',options:['Build a step-by-step model','Study a worked example','Connect it to ideas I already know','Experiment until it makes sense']),
  QuizQuestion(id:'t_idea',category:'THINKING · STRATEGY',prompt:'Your team is stuck. What helps unlock progress?',options:['Define the exact problem','Compare the strongest evidence','Generate several unconventional ideas','Combine viewpoints into a new approach']),
  QuizQuestion(id:'t_decision',category:'THINKING · STRATEGY',prompt:'Two solutions both seem promising. You…',options:['Choose the one with clearer proof','Test both on a small scale','Choose the one with more potential','Ask what each option might change later']),
  QuizQuestion(id:'t_learning',category:'THINKING · STRATEGY',prompt:'What kind of challenge feels most satisfying?',options:['A precise logic puzzle','Finding why something works','Inventing a new solution','Seeing a difficult idea from a new angle']),
  QuizQuestion(id:'t_unknown',category:'THINKING · STRATEGY',prompt:'You encounter an unfamiliar subject. You prefer to…',options:['Start with the fundamentals','Find a trusted guide','Explore freely and make connections','Discuss it and compare perspectives']),
  QuizQuestion(id:'e_friend',category:'EMOTIONAL · AWARENESS',prompt:'A friend seems upset but says nothing. You…',options:['Assume they will tell me if they need something','Give them room but stay available','Gently check in and listen','Ask what kind of support would feel helpful']),
  QuizQuestion(id:'e_conflict',category:'EMOTIONAL · CONFLICT',prompt:'A disagreement gets heated. Your best next step is…',options:['Defend my point immediately','Pause so everyone can cool down','Clarify what each person meant','Name feelings without blame and look for common ground']),
  QuizQuestion(id:'e_stress',category:'EMOTIONAL · REGULATION',prompt:'When stress builds up, what helps you reset?',options:['Ignore it and keep pushing','Step away and breathe','Sort what I can control','Talk it through or choose a healthy reset']),
  QuizQuestion(id:'e_boundary',category:'EMOTIONAL · BOUNDARIES',prompt:'Someone asks for more than you can give. You…',options:['Agree even when I cannot manage it','Avoid the request without explaining','Explain my limit clearly','Offer what I realistically can and say no kindly']),
  QuizQuestion(id:'e_feedback',category:'EMOTIONAL · EMPATHY',prompt:'You receive criticism that feels unfair. You…',options:['Defend myself straight away','Take time before responding','Ask for a specific example','Listen for a useful point and explain calmly how it landed']),
  QuizQuestion(id:'e_support',category:'EMOTIONAL · SUPPORT',prompt:'A friend shares a difficult experience. You…',options:['Jump straight into giving advice','Ask what would help right now','Listen without rushing to fix it','Listen and offer practical support if they want it']),
  QuizQuestion(id:'e_apology',category:'EMOTIONAL · REPAIR',prompt:'You realize your words hurt someone. You…',options:['Explain why I said it','Wait for the moment to pass','Acknowledge it and apologize directly','Ask about the impact and make a concrete effort to repair it']),

  QuizQuestion(id:'l_sequence',category:'LOGIC · PATTERNS',prompt:'What number comes next: 3, 6, 12, 24, …?',options:['36','42','48','54']),
  QuizQuestion(id:'l_deduction',category:'LOGIC · DEDUCTION',prompt:'All Zips are Lums. No Lum is blue. What must be true?',options:['Some Zips are blue','No Zips are blue','All blue things are Zips','There is not enough information']),
  QuizQuestion(id:'l_math',category:'LOGIC · NUMBERS',prompt:'Five identical notebooks cost 20 coins. How much do eight cost?',options:['28','30','32','36']),
  QuizQuestion(id:'l_order',category:'LOGIC · DEDUCTION',prompt:'Ana is older than Ben. Ben is older than Cara. Who is youngest?',options:['Ana','Ben','Cara','It cannot be determined']),
  QuizQuestion(id:'l_letters',category:'LOGIC · PATTERNS',prompt:'What letter comes next: A, C, F, J, O, …?',options:['T','U','V','W']),
  QuizQuestion(id:'l_probability',category:'LOGIC · PROBABILITY',prompt:'A bag has 3 red and 2 blue tokens. What is the chance of drawing blue once?',options:['1/5','2/5','3/5','1/2']),
  QuizQuestion(id:'l_machines',category:'LOGIC · NUMBERS',prompt:'Three machines make three parts in three minutes. How long do six identical machines take to make six parts?',options:['3 minutes','6 minutes','9 minutes','18 minutes']),
  QuizQuestion(id:'c_blank',category:'CREATIVE · IDEAS',prompt:'You have a blank page and ten minutes. How do you begin?',options:['Sketch a simple structure','Collect colors and visual references','Write a surprising opening line','Experiment without a fixed plan']),
  QuizQuestion(id:'c_constraint',category:'CREATIVE · EXPERIMENT',prompt:'You must create something using only paper. What excites you?',options:['A useful paper prototype','A striking visual design','A short story or puzzle','An unexpected paper sculpture']),
  QuizQuestion(id:'c_block',category:'CREATIVE · CURIOSITY',prompt:'Your idea is not working. What do you try next?',options:['Return to the goal and simplify','Look for inspiration in other fields','Change the story or perspective','Break the rules and test a wild version']),
  QuizQuestion(id:'c_collab',category:'CREATIVE · COLLABORATION',prompt:'A teammate brings a very different idea. You…',options:['Find a practical part to build on','Combine visual strengths','Explore the story behind it','Prototype a surprising hybrid']),
  QuizQuestion(id:'c_object',category:'CREATIVE · REMIX',prompt:'An ordinary object becomes your creative prompt. You…',options:['Improve how it works','Change how it looks','Invent a world around it','Give it a completely unexpected use']),
  QuizQuestion(id:'c_inspire',category:'CREATIVE · INSPIRATION',prompt:'Where do your best ideas often begin?',options:['A real problem to solve','A visual detail or design','A conversation, book or story','An experiment or happy accident']),
  QuizQuestion(id:'c_finish',category:'CREATIVE · PROCESS',prompt:'When finishing a creative project, what matters most?',options:['A clear, useful result','A polished visual experience','A meaningful message','A bold idea people remember']),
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
'p_social3': {'ar':['الشخصية · الطاقة','عندما تخطر لك فكرة مثيرة، ما أول ما تفعله؟','أتحدث عنها مع شخص','أجمع بعض الأشخاص لمناقشتها','أفكر فيها بمفردي','أدوّنها وأطورها وحدي'],'fr':['PERSONNALITÉ · ÉNERGIE','Quand une idée enthousiasmante te vient, tu…','En parles à quelqu’un','Réunis quelques personnes','Y réfléchis seul','La notes et la développes seul']},
'p_social4': {'ar':['الشخصية · الطاقة','أي أجواء تجعلك أكثر نشاطاً؟','نقاش حيوي مع مجموعة','حوار مركز مع شخص','مكان هادئ للتركيز','وقت خاص لاستعادة طاقتك'],'fr':['PERSONNALITÉ · ÉNERGIE','Quel cadre te donne le plus d’énergie ?','Un échange animé en groupe','Une conversation approfondie','Un endroit calme pour te concentrer','Du temps seul pour récupérer']},
'p_focus3': {'ar':['الشخصية · المعلومات','عندما يشرح لك أحد فكرة جديدة، ما الذي تريده أولاً؟','مثال واقعي يوضح عملها','الخطوات العملية لتطبيقها','المعنى الأوسع وراءها','الاحتمالات التي قد تفتحها'],'fr':['PERSONNALITÉ · INFORMATION','Quand on t’explique une nouvelle idée, tu veux d’abord…','Un exemple concret','Les étapes pratiques','Le sens général','Les possibilités qu’elle ouvre']},
'p_focus4': {'ar':['الشخصية · المعلومات','أي مهمة تبدو أقرب إلى أسلوبك؟','تحسين شيء يعمل بالفعل','ملاحظة ما يحتاج إلى إصلاح اليوم','تخيل طريقة مختلفة للعمل','ربط أفكار تبدو غير مرتبطة'],'fr':['PERSONNALITÉ · INFORMATION','Quelle tâche te semble la plus naturelle ?','Améliorer quelque chose qui fonctionne','Repérer ce qu’il faut corriger','Imaginer une autre façon de faire','Relier des idées apparemment éloignées']},
'p_decide3': {'ar':['الشخصية · القرارات','اختلف شخصان. ما الذي يساعدك على تقييم الموقف؟','فصل الحقائق عن الافتراضات','تطبيق المعيار نفسه على الطرفين','فهم ما يقدّره كل شخص','مراعاة أثر الموقف على كل شخص'],'fr':['PERSONNALITÉ · DÉCISIONS','Deux personnes sont en désaccord. Pour juger la situation, tu…','Sépares faits et suppositions','Appliques le même critère aux deux','Comprends les valeurs de chacun','Considères l’impact sur chacun']},
'p_decide4': {'ar':['الشخصية · القرارات','هناك خيار عملي واضح لكنه قد يجرح شخصاً. ماذا تفعل؟','أختار الحل المتسق وأشرح السبب','أبحث عن النتيجة الأكثر إنصافاً','أبحث عن حل يراعي المشاعر','أتحدث مع المتأثرين قبل القرار'],'fr':['PERSONNALITÉ · DÉCISIONS','Une solution pratique est claire, mais quelqu’un risque d’être blessé. Tu…','Choisis la cohérence et expliques pourquoi','Cherches le résultat le plus juste','Cherches une solution respectueuse','Échanges avec les personnes concernées']},
'p_plan3': {'ar':['الشخصية · التنظيم','كيف تفضل قضاء عطلة نهاية أسبوع حرة؟','أحدد الخطة مبكراً','أضع قائمة قصيرة بالأولويات','أقرر حسب سير الأيام','أتركها مفتوحة للأفكار العفوية'],'fr':['PERSONNALITÉ · ORGANISATION','Comment préfères-tu aborder un week-end libre ?','Décider du programme tôt','Garder une courte liste de priorités','Décider au fil du week-end','Laisser place à l’improvisation']},
'p_plan4': {'ar':['الشخصية · التنظيم','لدى مشروعك عدة اتجاهات ممكنة. ماذا تفضل؟','اختيار اتجاه وتحديد مواعيد','تقسيم العمل إلى مراحل واضحة','استكشاف خيارات قبل الالتزام','التجربة حتى يظهر الخيار المناسب'],'fr':['PERSONNALITÉ · ORGANISATION','Un projet offre plusieurs directions. Tu préfères…','Choisir une direction et fixer des délais','Découper le travail en étapes','Explorer avant de t’engager','Expérimenter jusqu’à trouver la bonne piste']},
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

'l_sequence': {'ar':['المنطق · الأنماط','ما العدد التالي: 3، 6، 12، 24، …؟','36','42','48','54'],'fr':['LOGIQUE · MOTIFS','Quel nombre vient ensuite : 3, 6, 12, 24, … ?','36','42','48','54']},
'l_deduction': {'ar':['المنطق · الاستنتاج','كل زيب هو ليم. ولا يوجد ليم أزرق. ما العبارة الصحيحة بالضرورة؟','بعض الزيب أزرق','لا يوجد زيب أزرق','كل ما هو أزرق زيب','المعلومات غير كافية'],'fr':['LOGIQUE · DÉDUCTION','Tous les Zips sont des Lums. Aucun Lum n’est bleu. Que peut-on affirmer ?','Certains Zips sont bleus','Aucun Zip n’est bleu','Toutes les choses bleues sont des Zips','Les informations ne suffisent pas']},
'l_math': {'ar':['المنطق · الأرقام','ثمن خمسة دفاتر متطابقة هو 20 قطعة نقدية. كم ثمن ثمانية؟','28','30','32','36'],'fr':['LOGIQUE · NOMBRES','Cinq cahiers identiques coûtent 20 pièces. Combien coûtent huit cahiers ?','28','30','32','36']},
'l_order': {'ar':['المنطق · الاستنتاج','آنا أكبر من بن، وبن أكبر من كارا. من الأصغر؟','آنا','بن','كارا','لا يمكن تحديد ذلك'],'fr':['LOGIQUE · DÉDUCTION','Ana est plus âgée que Ben, et Ben que Cara. Qui est la plus jeune ?','Ana','Ben','Cara','Impossible à déterminer']},
'l_letters': {'ar':['المنطق · الأنماط','ما الحرف التالي: A، C، F، J، O، …؟','T','U','V','W'],'fr':['LOGIQUE · MOTIFS','Quelle lettre vient ensuite : A, C, F, J, O, … ?','T','U','V','W']},
'l_probability': {'ar':['المنطق · الاحتمالات','كيس فيه 3 قطع حمراء وقطعتان زرقاوان. ما احتمال سحب قطعة زرقاء واحدة؟','1/5','2/5','3/5','1/2'],'fr':['LOGIQUE · PROBABILITÉ','Un sac contient 3 jetons rouges et 2 bleus. Quelle est la probabilité de tirer un bleu ?','1/5','2/5','3/5','1/2']},
'l_machines': {'ar':['المنطق · الأرقام','ثلاث آلات تصنع ثلاث قطع في ثلاث دقائق. كم تحتاج ست آلات لصنع ست قطع؟','3 دقائق','6 دقائق','9 دقائق','18 دقيقة'],'fr':['LOGIQUE · NOMBRES','Trois machines fabriquent trois pièces en trois minutes. Combien de temps pour six pièces avec six machines identiques ?','3 minutes','6 minutes','9 minutes','18 minutes']},
'c_blank': {'ar':['الإبداع · الأفكار','لديك صفحة فارغة وعشر دقائق. كيف تبدأ؟','أرسم هيكلاً بسيطاً','أجمع ألواناً ومراجع بصرية','أكتب بداية قصة مفاجئة','أجرب دون خطة ثابتة'],'fr':['CRÉATIVITÉ · IDÉES','Tu as une page blanche et dix minutes. Comment commencer ?','Esquisser une structure simple','Réunir des couleurs et références visuelles','Écrire un début surprenant','Expérimenter sans plan fixe']},
'c_constraint': {'ar':['الإبداع · التجربة','عليك ابتكار شيء باستخدام الورق فقط. ما الذي يحمسك؟','نموذج ورقي عملي','تصميم بصري لافت','قصة قصيرة أو لغز','منحوتة ورقية غير متوقعة'],'fr':['CRÉATIVITÉ · EXPÉRIMENTATION','Tu dois créer quelque chose uniquement avec du papier. Qu’est-ce qui t’inspire ?','Un prototype pratique','Un design visuel marquant','Une courte histoire ou énigme','Une sculpture en papier inattendue']},
'c_block': {'ar':['الإبداع · الفضول','فكرتك لا تنجح. ماذا تجرب بعد ذلك؟','أعود إلى الهدف وأبسط الفكرة','أبحث عن إلهام في مجالات أخرى','أغير القصة أو زاوية النظر','أكسر القواعد وأجرب نسخة جريئة'],'fr':['CRÉATIVITÉ · CURIOSITÉ','Ton idée ne fonctionne pas. Que fais-tu ensuite ?','Revenir au but et simplifier','Chercher l’inspiration ailleurs','Changer l’histoire ou la perspective','Briser les règles et tester une version audacieuse']},
'c_collab': {'ar':['الإبداع · التعاون','قدم زميلك فكرة مختلفة تماماً. أنت…','تبحث عن جزء عملي يمكن تطويره','تدمج نقاط القوة البصرية','تستكشف القصة وراء الفكرة','تصنع نموذجاً يجمعهما بطريقة مفاجئة'],'fr':['CRÉATIVITÉ · COLLABORATION','Un collègue propose une idée très différente. Tu…','Trouves un aspect concret à développer','Mélanges les forces visuelles','Explores l’histoire derrière l’idée','Prototypes un mélange surprenant']},
'c_object': {'ar':['الإبداع · إعادة الابتكار','أصبح غرض عادي مصدر إلهامك. ماذا تفعل؟','تحسن طريقة عمله','تغير شكله ومظهره','تبتكر عالماً حوله','تمنحه استخداماً غير متوقع تماماً'],'fr':['CRÉATIVITÉ · DÉTOURNEMENT','Un objet ordinaire devient ton point de départ. Tu…','Améliores son fonctionnement','Changes son apparence','Inventes un univers autour de lui','Lui donnes un usage totalement inattendu']},
'c_inspire': {'ar':['الإبداع · الإلهام','من أين تبدأ أفضل أفكارك غالباً؟','مشكلة واقعية تحتاج إلى حل','تفصيل بصري أو تصميم','محادثة أو كتاب أو قصة','تجربة أو مصادفة سعيدة'],'fr':['CRÉATIVITÉ · INSPIRATION','D’où viennent souvent tes meilleures idées ?','Un vrai problème à résoudre','Un détail visuel ou un design','Une conversation, un livre ou une histoire','Une expérience ou un heureux hasard']},
'c_finish': {'ar':['الإبداع · الإنجاز','عند إنهاء مشروع إبداعي، ما الأهم بالنسبة لك؟','نتيجة واضحة ومفيدة','تجربة بصرية متقنة','رسالة ذات معنى','فكرة جريئة يتذكرها الناس'],'fr':['CRÉATIVITÉ · PROCESSUS','Pour terminer un projet créatif, qu’est-ce qui compte le plus ?','Un résultat clair et utile','Une expérience visuelle soignée','Un message qui a du sens','Une idée audacieuse dont on se souvient']},
'e_apology': {'ar':['العاطفة · الإصلاح','أدركت أن كلامك جرح شخصاً. أنت…','تشرح سبب قولك ذلك','تنتظر حتى يمر الموقف','تعترف بذلك وتعتذر مباشرة','تسأل عن الأثر وتبذل جهداً عملياً للإصلاح'],'fr':['ÉMOTION · RÉPARATION','Tu réalises que tes paroles ont blessé quelqu’un. Tu…','Expliques pourquoi tu as dit cela','Attends que le moment passe','Le reconnais et présentes tes excuses','Demandes quel impact cela a eu et fais un effort pour réparer']}
};

LocalizedQuestion localizedPersonalityLabQuestion(QuizQuestion question, String languageCode) {
  final data = _labTranslations[question.id]?[languageCode];
  if (data == null) return localizedQuestion(question, languageCode);
  return LocalizedQuestion(data[0],data[1],data.sublist(2));
}

class PersonalityDimensionOutcome {
  const PersonalityDimensionOutcome({
    required this.key,
    required this.preferredCode,
    required this.preferredPercent,
  });

  final String key;
  final String preferredCode;
  final int preferredPercent;
}

class PersonalityFacetOutcome {
  const PersonalityFacetOutcome({required this.key, required this.preferredCode, required this.preferredPercent});
  final String key;
  final String preferredCode;
  final int preferredPercent;
}

class PersonalityAssessmentOutcome {
  const PersonalityAssessmentOutcome({
    required this.titleKey,
    required this.descriptionKey,
    this.typeCode,
    this.dimensions = const [],
    this.facets = const [],
  });
  final String titleKey;
  final String descriptionKey;
  final String? typeCode;
  final List<PersonalityDimensionOutcome> dimensions;
  final List<PersonalityFacetOutcome> facets;
}

PersonalityAssessmentOutcome assessPersonalityLab(String assessmentId, List<int> answers) {
  if (assessmentId == 'personality') {
    if (answers.length != 80 || answers.any((answer) => answer < 0 || answer > 3)) {
      throw ArgumentError('Personality assessment requires eighty valid answers.');
    }
    const pairs = <(String, String, String)>[
      ('energy', 'E', 'I'),
      ('information', 'S', 'N'),
      ('decisions', 'T', 'F'),
      ('structure', 'J', 'P'),
    ];
    final dimensions = <PersonalityDimensionOutcome>[];
    const facetKeys = ['expression', 'communication', 'observation', 'patterns', 'analysis', 'empathy', 'planning', 'adaptability'];
    final facets = <PersonalityFacetOutcome>[];
    for (var facet = 0; facet < 8; facet++) {
      final values = answers.skip(facet * 10).take(10);
      final firstPercent = ((values.fold<int>(0, (sum, answer) => sum + 3 - answer)) / 30 * 100).round();
      final axis = facet ~/ 2;
      final firstCode = pairs[axis].$2;
      final secondCode = pairs[axis].$3;
      final firstWins = firstPercent >= 50;
      facets.add(PersonalityFacetOutcome(
        key: facetKeys[facet],
        preferredCode: firstWins ? firstCode : secondCode,
        preferredPercent: firstWins ? firstPercent : 100 - firstPercent,
      ));
    }
    for (var pair = 0; pair < pairs.length; pair++) {
      final dimensionAnswers = answers.skip(pair * 20).take(20);
      // Twenty answers contribute to each axis across two related facets.
      final firstPercent = ((dimensionAnswers.fold<int>(0, (sum, answer) => sum + 3 - answer)) / 60 * 100).round();
      final firstWins = firstPercent >= 50;
      dimensions.add(PersonalityDimensionOutcome(
        key: pairs[pair].$1,
        preferredCode: firstWins ? pairs[pair].$2 : pairs[pair].$3,
        preferredPercent: firstWins ? firstPercent : 100 - firstPercent,
      ));
    }
    return PersonalityAssessmentOutcome(
      titleKey: 'labPersonalityResult',
      descriptionKey: 'labPersonalityDescription',
      typeCode: dimensions.map((dimension) => dimension.preferredCode).join(),
      dimensions: List.unmodifiable(dimensions),
      facets: List.unmodifiable(facets),
    );
  }
  final expectedAnswers = const {'hobbies', 'reading'}.contains(assessmentId) ? 14 : 7;
  if (answers.length != expectedAnswers || answers.any((answer) => answer < 0 || answer > 3)) {
    throw ArgumentError('This assessment requires $expectedAnswers valid answers.');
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
  if (assessmentId == 'logic') {
    const correct = [2, 1, 2, 2, 1, 1, 0];
    final total = List<int>.generate(7,(index)=>answers[index]==correct[index]?1:0).fold<int>(0,(a,b)=>a+b);
    return total < 3
      ? const PersonalityAssessmentOutcome(titleKey:'labLogicWarmup',descriptionKey:'labLogicWarmupDesc')
      : total < 6
        ? const PersonalityAssessmentOutcome(titleKey:'labLogicSolver',descriptionKey:'labLogicSolverDesc')
        : const PersonalityAssessmentOutcome(titleKey:'labLogicSharp',descriptionKey:'labLogicSharpDesc');
  }
  if (assessmentId == 'creative') {
    return score < 8
      ? const PersonalityAssessmentOutcome(titleKey:'labCreativePlanner',descriptionKey:'labCreativePlannerDesc')
      : score < 15
        ? const PersonalityAssessmentOutcome(titleKey:'labCreativeExplorer',descriptionKey:'labCreativeExplorerDesc')
        : const PersonalityAssessmentOutcome(titleKey:'labCreativeExperimenter',descriptionKey:'labCreativeExperimenterDesc');
  }
  if (assessmentId == 'hobbies') {
    return const PersonalityAssessmentOutcome(
      titleKey: 'labHobbyTitle',
      descriptionKey: 'labHobbyDesc',
    );
  }
  if (assessmentId == 'reading') {
    return const PersonalityAssessmentOutcome(
      titleKey: 'labReadingTitle',
      descriptionKey: 'labReadingDesc',
    );
  }
  throw ArgumentError.value(assessmentId,'assessmentId','Unknown Personality Lab assessment');
}
