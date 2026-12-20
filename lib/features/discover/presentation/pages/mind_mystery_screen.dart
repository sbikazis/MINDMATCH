import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';

class _Mystery {
  const _Mystery({
    required this.en, required this.ar, required this.fr,
    required this.optionsEn, required this.optionsAr, required this.optionsFr,
    required this.answer, required this.explanationEn,
    required this.explanationAr, required this.explanationFr,
  });
  final String en, ar, fr;
  final List<String> optionsEn, optionsAr, optionsFr;
  final int answer;
  final String explanationEn, explanationAr, explanationFr;
  String question(String lang) => lang == 'ar' ? ar : lang == 'fr' ? fr : en;
  List<String> options(String lang) => lang == 'ar' ? optionsAr : lang == 'fr' ? optionsFr : optionsEn;
  String explanation(String lang) => lang == 'ar' ? explanationAr : lang == 'fr' ? explanationFr : explanationEn;
}

const _mysteries = <_Mystery>[
  _Mystery(en:'A room has 4 corners. A cat sits in each corner. Each cat sees 3 cats. How many cats are there?',
    ar:'غرفة لها أربعة أركان، وفي كل ركن قطة. ترى كل قطة ثلاث قطط أخرى. كم قطة في الغرفة؟',
    fr:'Une pièce a quatre coins. Un chat est assis dans chaque coin. Chaque chat voit trois chats. Combien y a-t-il de chats ?',
    optionsEn:['4','8','12','16'], optionsAr:['4','8','12','16'], optionsFr:['4','8','12','16'], answer:0,
    explanationEn:'There is one cat in each of the four corners. Each sees the other three.',
    explanationAr:'توجد قطة واحدة في كل ركن من الأركان الأربعة، وترى كل واحدة القطط الثلاث الأخرى.',
    explanationFr:'Il y a un chat dans chacun des quatre coins. Chacun voit les trois autres.'),
  _Mystery(en:'Which number comes next: 2, 4, 8, 16, …?', ar:'ما العدد التالي في المتتالية: 2، 4، 8، 16، ...؟', fr:'Quel nombre vient ensuite : 2, 4, 8, 16, … ?',
    optionsEn:['18','24','30','32'], optionsAr:['18','24','30','32'], optionsFr:['18','24','30','32'], answer:3,
    explanationEn:'Each number is doubled: 16 × 2 = 32.', explanationAr:'كل عدد يساوي ضعف العدد السابق: 16 × 2 = 32.', explanationFr:'Chaque nombre est le double du précédent : 16 × 2 = 32.'),
  _Mystery(en:'You pass the person in second place in a race. What place are you in?', ar:'في سباق، تجاوزت الشخص الذي يحتل المركز الثاني. ما مركزك الآن؟', fr:'Dans une course, tu dépasses la personne en deuxième position. Quelle est ta place ?',
    optionsEn:['First','Second','Third','Fourth'], optionsAr:['الأول','الثاني','الثالث','الرابع'], optionsFr:['Premier','Deuxième','Troisième','Quatrième'], answer:1,
    explanationEn:'You take the position of the person you passed: second.', explanationAr:'أنت تأخذ مركز الشخص الذي تجاوزته، أي المركز الثاني.', explanationFr:'Tu prends la place de la personne dépassée : la deuxième.'),
  _Mystery(en:'A book has pages numbered 1 to 20. How many times does the digit 1 appear?', ar:'كتاب صفحاته مرقمة من 1 إلى 20. كم مرة يظهر الرقم 1 في أرقام الصفحات؟', fr:'Un livre a des pages numérotées de 1 à 20. Combien de fois le chiffre 1 apparaît-il ?',
    optionsEn:['10','11','12','13'], optionsAr:['10','11','12','13'], optionsFr:['10','11','12','13'], answer:2,
    explanationEn:'It appears once in 1, ten times across 10–19, with an extra 1 in 11: 12 in total.', explanationAr:'يظهر مرة في 1، وعشر مرات في الأعداد من 10 إلى 19، مع ظهور إضافي في 11: المجموع 12.', explanationFr:'Il apparaît une fois dans 1, dix fois de 10 à 19, avec un 1 supplémentaire dans 11 : 12 au total.'),
  _Mystery(en:'What has keys but cannot open a lock?', ar:'ما الشيء الذي يحتوي على مفاتيح لكنه لا يفتح قفلاً؟', fr:'Qu’est-ce qui possède des touches mais ne peut ouvrir aucune serrure ?',
    optionsEn:['A map','A piano','A river','A window'], optionsAr:['خريطة','بيانو','نهر','نافذة'], optionsFr:['Une carte','Un piano','Une rivière','Une fenêtre'], answer:1,
    explanationEn:'A piano has musical keys, not keys for locks.', explanationAr:'البيانو يحتوي على مفاتيح موسيقية، لا مفاتيح للأقفال.', explanationFr:'Un piano possède des touches musicales, pas des clés de serrure.'),
  _Mystery(en:'If yesterday was Monday, what day is the day after tomorrow?', ar:'إذا كان أمس يوم الاثنين، فما اليوم الذي يأتي بعد غد؟', fr:'Si hier était lundi, quel jour serons-nous après-demain ?',
    optionsEn:['Tuesday','Wednesday','Thursday','Friday'], optionsAr:['الثلاثاء','الأربعاء','الخميس','الجمعة'], optionsFr:['Mardi','Mercredi','Jeudi','Vendredi'], answer:2,
    explanationEn:'Yesterday was Monday, so today is Tuesday. The day after tomorrow is Thursday.', explanationAr:'إذا كان أمس الاثنين، فاليوم الثلاثاء، وبعد غد الخميس.', explanationFr:'Si hier était lundi, aujourd’hui est mardi. Après-demain sera jeudi.'),
  _Mystery(en:'Which is the odd one out?', ar:'أي عنصر يختلف عن العناصر الأخرى؟', fr:'Quel élément est différent des autres ?',
    optionsEn:['Triangle','Square','Circle','Cube'], optionsAr:['مثلث','مربع','دائرة','مكعب'], optionsFr:['Triangle','Carré','Cercle','Cube'], answer:3,
    explanationEn:'A cube is three-dimensional; the others are flat, two-dimensional shapes.', explanationAr:'المكعب مجسم ثلاثي الأبعاد، أما الأشكال الأخرى فمسطحة وثنائية الأبعاد.', explanationFr:'Le cube est en trois dimensions ; les autres formes sont planes et en deux dimensions.'),
  _Mystery(en:'A farmer has 17 sheep. All but 9 wander away. How many remain?', ar:'لدى مزارع 17 خروفاً. ابتعدت كلها ما عدا 9. كم خروفاً بقي؟', fr:'Un fermier a 17 moutons. Tous s’éloignent sauf 9. Combien en reste-t-il ?',
    optionsEn:['8','9','17','0'], optionsAr:['8','9','17','0'], optionsFr:['8','9','17','0'], answer:1,
    explanationEn:'“All but 9” means that 9 remain.', explanationAr:'عبارة «كلها ما عدا 9» تعني أن تسعة خراف بقيت.', explanationFr:'« Tous sauf 9 » signifie que 9 moutons restent.'),
  _Mystery(en:'What comes next: 1, 1, 2, 3, 5, 8, …?', ar:'ما العدد التالي: 1، 1، 2، 3، 5، 8، ...؟', fr:'Quel nombre vient ensuite : 1, 1, 2, 3, 5, 8, … ?',
    optionsEn:['10','11','12','13'], optionsAr:['10','11','12','13'], optionsFr:['10','11','12','13'], answer:3,
    explanationEn:'Each term is the sum of the previous two: 5 + 8 = 13.', explanationAr:'كل حد يساوي مجموع الحدين السابقين: 5 + 8 = 13.', explanationFr:'Chaque terme est la somme des deux précédents : 5 + 8 = 13.'),
  _Mystery(en:'You have one match and enter a dark room with a candle, a lamp and a fireplace. What do you light first?', ar:'معك عود ثقاب واحد ودخلت غرفة مظلمة فيها شمعة ومصباح ومدفأة. ما أول شيء تشعله؟', fr:'Tu as une seule allumette et entres dans une pièce sombre avec une bougie, une lampe et une cheminée. Qu’allumes-tu d’abord ?',
    optionsEn:['Candle','Lamp','Fireplace','The match'], optionsAr:['الشمعة','المصباح','المدفأة','عود الثقاب'], optionsFr:['La bougie','La lampe','La cheminée','L’allumette'], answer:3,
    explanationEn:'You must light the match first.', explanationAr:'يجب أن تشعل عود الثقاب أولاً.', explanationFr:'Tu dois d’abord allumer l’allumette.'),
];

class MindMysteryScreen extends StatefulWidget {
  const MindMysteryScreen({super.key});

  @override
  State<MindMysteryScreen> createState() => _MindMysteryScreenState();
}

class _MindMysteryScreenState extends State<MindMysteryScreen> {
  int _index = 0;
  int? _selected;
  int _score = 0;
  bool _revealed = false;
  bool _recorded = false;

  String _copy(String en, String ar, String fr, String lang) => lang == 'ar' ? ar : lang == 'fr' ? fr : en;

  Future<void> _saveResult() async {
    if (_recorded) return;
    _recorded = true;
    final answers = <int>[
      for (var i = 0; i < _mysteries.length; i++)
        i == _index ? (_selected ?? 0) : _answerFor(i),
    ];
    await MindMatchHistory.instance.record(
      answers: answers,
      questionIds: List<String>.generate(_mysteries.length, (i) => 'mind_mystery_${i + 1}'),
      assessmentId: 'mind_mystery',
      assessmentTitle: 'Mind Mystery',
      overallScore: _score * 100 / _mysteries.length,
      dimensionScores: {'puzzle_accuracy': _score * 100 / _mysteries.length},
      assessmentReport: {
        'version': 1,
        'kind': 'recreational_puzzle_round',
        'score': _score,
        'total': _mysteries.length,
        'answers': [
          for (var i = 0; i < _mysteries.length; i++)
            {'questionId': 'mind_mystery_${i + 1}', 'selectedIndex': i == _index ? _selected : _answerFor(i), 'correctIndex': _mysteries[i].answer},
        ],
        'questionDefinitions': [
          for (var i = 0; i < _mysteries.length; i++) {'id': 'mind_mystery_${i + 1}'},
        ],
        'disclaimer': 'Recreational puzzle score only; not an intelligence or psychological assessment.',
      },
    );
  }

  final Map<int, int> _chosen = {};
  int _answerFor(int index) => _chosen[index] ?? 0;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final rtl = lang == 'ar';
    final finished = _index >= _mysteries.length;
    final item = finished ? _mysteries.last : _mysteries[_index];
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(_copy('Mind Mystery', 'لغز العقل', 'Mystère mental', lang))),
        body: SafeArea(
          child: finished ? _result(lang) : ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(children: [
                const Icon(Icons.extension_rounded, color: mindLilac),
                const SizedBox(width: 9),
                Text(_copy('MYSTERY ${_index + 1} / ${_mysteries.length}', 'اللغز ${_index + 1} / ${_mysteries.length}', 'ÉNIGME ${_index + 1} / ${_mysteries.length}', lang),
                  style: const TextStyle(color: mindLilac, fontWeight: FontWeight.w900, letterSpacing: 1)),
              ]),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: (_index + 1) / _mysteries.length, color: mindPurple, backgroundColor: mindSurfaceRaised),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(22), border: Border.all(color: mindBorder)),
                child: Text(item.question(lang), style: const TextStyle(fontSize: 20, height: 1.45, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 18),
              for (var i = 0; i < item.options(lang).length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: _revealed ? null : () => setState(() => _selected = i),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _selected == i ? mindPurple.withOpacity(.18) : mindSurface,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: _selected == i ? mindLilac : mindBorder),
                      ),
                      child: Row(children: [
                        CircleAvatar(radius: 13, backgroundColor: mindSurfaceRaised, child: Text(String.fromCharCode(65 + i), style: const TextStyle(fontSize: 11))),
                        const SizedBox(width: 12),
                        Expanded(child: Text(item.options(lang)[i], style: const TextStyle(fontWeight: FontWeight.w700))),
                        if (_revealed && i == item.answer) const Icon(Icons.check_circle_rounded, color: mindSuccess),
                        if (_revealed && _selected == i && i != item.answer) const Icon(Icons.info_outline_rounded, color: mindGold),
                      ]),
                    ),
                  ),
                ),
              if (_revealed) Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(color: mindSuccess.withOpacity(.08), borderRadius: BorderRadius.circular(15), border: Border.all(color: mindSuccess.withOpacity(.3))),
                child: Text(item.explanation(lang), style: const TextStyle(height: 1.5)),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: !_revealed
                    ? (_selected == null ? null : () => setState(() { _chosen[_index] = _selected!; _revealed = true; if (_selected == item.answer) _score++; }))
                    : () {
                        if (_index == _mysteries.length - 1) {
                          _saveResult();
                          setState(() { _index++; _selected = null; _revealed = false; });
                        } else {
                          setState(() { _index++; _selected = null; _revealed = false; });
                        }
                      },
                child: Text(!_revealed
                    ? _copy('REVEAL ANSWER', 'اكشف الإجابة', 'RÉVÉLER', lang)
                    : _copy(_index == _mysteries.length - 1 ? 'SEE RESULT' : 'NEXT MYSTERY', _index == _mysteries.length - 1 ? 'عرض النتيجة' : 'اللغز التالي', _index == _mysteries.length - 1 ? 'VOIR LE RÉSULTAT' : 'SUIVANTE', lang)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _result(String lang) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.auto_awesome_rounded, color: mindGold, size: 54),
        const SizedBox(height: 18),
        Text(_copy('Mystery complete', 'اكتمل تحدي الألغاز', 'Énigmes terminées', lang), style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Text('$_score / ${_mysteries.length}', style: const TextStyle(color: mindLilac, fontSize: 34, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Text(_copy('A playful puzzle score, not a measure of intelligence or ability.',
          'نتيجة ترفيهية للألغاز، وليست مقياساً للذكاء أو القدرات.',
          'Un score ludique, qui ne mesure ni l’intelligence ni les capacités.', lang),
          textAlign: TextAlign.center, style: const TextStyle(color: mindMuted, height: 1.5)),
        const SizedBox(height: 24),
        FilledButton(onPressed: () => setState(() { _index = 0; _selected = null; _score = 0; _revealed = false; _recorded = false; _chosen.clear(); }),
          child: Text(_copy('PLAY AGAIN', 'العب مجدداً', 'REJOUER', lang))),
      ]),
    ),
  );
}
