import 'package:flutter/material.dart';
import 'package:mindmatch/core/assessment/assessment_record.dart';
import 'package:mindmatch/core/assessment/local_assessment_repository.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/quiz/domain/models/philosophy_30.dart';

const _phGold = Color(0xFFE7C27A);
const _phBlue = Color(0xFF9BB8FF);
const _phRose = Color(0xFFE7A3C2);

class Philosophy30Screen extends StatefulWidget {
  const Philosophy30Screen({super.key});
  @override
  State<Philosophy30Screen> createState() => _Philosophy30ScreenState();
}
class _Philosophy30ScreenState extends State<Philosophy30Screen> {
  final List<int> _answers=[];
  int _index=0;
  String _pick(String en,String ar,String fr){final l=Localizations.localeOf(context).languageCode;return l=='ar'?ar:l=='fr'?fr:en;}
  Future<void> _next() async {
    if(_answers.length<=_index)return;
    if(_index<29){setState(()=>_index++);return;}
    final result=assessPhilosophy30(_answers);
    final now=DateTime.now();
    await LocalAssessmentRepository.instance.save(AssessmentRecord(
      id:'philosophy30:${now.microsecondsSinceEpoch}',assessmentId:'philosophy_type_30',completedAt:now,
      questionIds:philosophy30Questions.map((q)=>q.id).toList(growable:false),
      answers:List<int>.unmodifiable(_answers),
      reportData:<String,Object?>{'approaches':result.percentages,'leading':result.leading},
    ));
    if(!mounted)return;
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder:(_)=>Philosophy30ReportScreen(answers:List<int>.unmodifiable(_answers))));
  }
  @override Widget build(BuildContext context){
    final l=Localizations.localeOf(context).languageCode;final rtl=l=='ar';
    final q=philosophy30Questions[_index];final selected=_answers.length>_index?_answers[_index]:-1;
    final labels=[_pick('Not like me','لا يشبهني','Pas comme moi'),_pick('A little like me','يشبهني قليلاً','Un peu comme moi'),_pick('Often like me','يشبهني غالباً','Souvent comme moi'),_pick('Very much like me','يشبهني كثيراً','Tout à fait moi')];
    return Directionality(textDirection:rtl?TextDirection.rtl:TextDirection.ltr,child:Scaffold(backgroundColor:mindBackground,
      appBar:AppBar(backgroundColor:mindBackground,title:Text(_pick('PHILOSOPHICAL EXPLORER','استكشاف التوجهات الفلسفية','EXPLORER PHILOSOPHIQUE'),style:const TextStyle(fontSize:11,fontWeight:FontWeight.w900)),actions:[TextButton(onPressed:()=>Navigator.of(context).maybePop(),child:Text(_pick('Exit','خروج','Quitter')))]),
      body:SafeArea(child:Padding(padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(20),child:LinearProgressIndicator(value:(_index+1)/30,minHeight:8,color:_phGold,backgroundColor:mindSurfaceRaised))),const SizedBox(width:12),Text('${_index+1}/30',style:const TextStyle(color:_phGold,fontWeight:FontWeight.w900))]),
        const SizedBox(height:24),
        Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),gradient:const LinearGradient(colors:[Color(0xFF443A2B),Color(0xFF211D2A)]),border:Border.all(color:_phGold.withOpacity(.35))),
          child:Row(children:[const Icon(Icons.auto_awesome_rounded,color:_phGold,size:27),const SizedBox(width:12),Expanded(child:Text(_pick('Explore how you approach ideas, knowledge and choices.','استكشف طريقتك في التعامل مع الأفكار والمعرفة والاختيارات.','Explore ta manière d’aborder les idées, le savoir et les choix.'),style:const TextStyle(fontSize:12,height:1.45,color:Colors.white70)))])),
        const SizedBox(height:30),
        Text(q.localized(l),style:const TextStyle(fontSize:24,height:1.35,fontWeight:FontWeight.w900)),
        const SizedBox(height:12),
        Text(_pick('Choose how closely this statement reflects your usual approach. There are no right answers.','اختر مدى تعبير العبارة عن طريقتك المعتادة. لا توجد إجابات صحيحة أو خاطئة.','Indique à quel point cette phrase reflète ton approche habituelle. Il n’y a pas de bonne ou mauvaise réponse.'),style:const TextStyle(color:mindMuted,height:1.5)),
        const SizedBox(height:20),
        Expanded(child:ListView.separated(itemCount:4,separatorBuilder:(_,__)=>const SizedBox(height:10),itemBuilder:(context,i){final active=selected==i;return InkWell(borderRadius:BorderRadius.circular(16),onTap:()=>setState((){if(_answers.length>_index){_answers[_index]=i;}else{_answers.add(i);}}),child:AnimatedContainer(duration:const Duration(milliseconds:160),padding:const EdgeInsets.symmetric(horizontal:16,vertical:18),decoration:BoxDecoration(color:active?const Color(0xFF403629):mindSurface,borderRadius:BorderRadius.circular(16),border:Border.all(color:active?_phGold:mindBorder,width:active?1.7:1)),child:Row(children:[Icon(active?Icons.radio_button_checked:Icons.radio_button_off,color:active?_phGold:mindMuted),const SizedBox(width:12),Expanded(child:Text(labels[i],style:TextStyle(fontWeight:active?FontWeight.w800:FontWeight.w600)))])));})),
        SizedBox(width:double.infinity,height:54,child:FilledButton(onPressed:selected<0?null:_next,style:FilledButton.styleFrom(backgroundColor:_phGold,foregroundColor:const Color(0xFF211A10)),child:Text(_index==29?_pick('REVEAL MY PHILOSOPHY MAP','اكتشف خريطتي الفلسفية','VOIR MA CARTE PHILOSOPHIQUE'):_pick('CONTINUE','متابعة','CONTINUER'),style:const TextStyle(fontWeight:FontWeight.w900))))
      ])))));
  }
}

class Philosophy30ReportScreen extends StatelessWidget {
  const Philosophy30ReportScreen({super.key,required this.answers});
  final List<int> answers;
  String _pick(BuildContext c,String en,String ar,String fr){final l=Localizations.localeOf(c).languageCode;return l=='ar'?ar:l=='fr'?fr:en;}
  @override Widget build(BuildContext context){
    final l=Localizations.localeOf(context).languageCode;final rtl=l=='ar';final result=assessPhilosophy30(answers);
    String name(PhilosophyApproach a)=>l=='ar'?a.nameAr:l=='fr'?a.nameFr:a.name;
    String summary(PhilosophyApproach a)=>l=='ar'?a.summaryAr:l=='fr'?a.summaryFr:a.summary;
    List<String> thinkers(PhilosophyApproach a)=>l=='ar'?a.thinkersAr:l=='fr'?a.thinkersFr:a.thinkers;
    List<String> principles(PhilosophyApproach a)=>l=='ar'?a.principlesAr:l=='fr'?a.principlesFr:a.principles;
    List<String> agreements(PhilosophyApproach a)=>l=='ar'?a.agreementsAr:l=='fr'?a.agreementsFr:a.agreements;
    List<String> tensions(PhilosophyApproach a)=>l=='ar'?a.tensionsAr:l=='fr'?a.tensionsFr:a.tensions;
    String prompt(PhilosophyApproach a)=>l=='ar'?a.promptAr:l=='fr'?a.promptFr:a.prompt;
    final palette=[_phGold,_phBlue,_phRose,const Color(0xFF8FD5C7),const Color(0xFFB8A1E8),const Color(0xFFE69A78),const Color(0xFF9DC1D9),const Color(0xFFD0B3A1)];
    final top=result.ranked.take(3).map((e)=>philosophyApproaches.firstWhere((a)=>a.id==e.key)).toList();
    Widget bullet(String value,Color color)=>Padding(padding:const EdgeInsets.only(bottom:6),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.circle,size:6,color:color),const SizedBox(width:9),Expanded(child:Text(value,style:const TextStyle(color:mindMuted,fontSize:11,height:1.45)))]));
    return Directionality(textDirection:rtl?TextDirection.rtl:TextDirection.ltr,child:Scaffold(backgroundColor:mindBackground,
      appBar:AppBar(backgroundColor:mindBackground,title:Text(_pick(context,'YOUR PHILOSOPHY MAP','خريطتك الفلسفية','TA CARTE PHILOSOPHIQUE'),style:const TextStyle(fontSize:12,fontWeight:FontWeight.w900))),
      body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[
        Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF625039),Color(0xFF292337),Color(0xFF171521)]),border:Border.all(color:_phGold.withOpacity(.45))),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.auto_awesome_rounded,color:_phGold,size:34),const SizedBox(height:14),Text(_pick(context,'A LANDSCAPE OF IDEAS','خريطة من الأفكار','UN PAYSAGE D’IDÉES'),style:const TextStyle(color:_phGold,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1.2)),const SizedBox(height:8),Text(_pick(context,'Several traditions can speak to you','قد تقترب من أكثر من تيار','Plusieurs courants peuvent te parler'),style:const TextStyle(fontSize:24,height:1.2,fontWeight:FontWeight.w900)),const SizedBox(height:9),Text(_pick(context,'These scores reflect your answers in this questionnaire. They are exploratory signals, not a fixed identity or a scientific measurement.','تعكس هذه النسب إجاباتك في هذا الاستبيان فقط. إنها مؤشرات للاستكشاف وليست هوية ثابتة أو قياساً علمياً.','Ces scores reflètent uniquement tes réponses à ce questionnaire. Ce sont des pistes, pas une identité fixe ni une mesure scientifique.'),style:const TextStyle(color:Colors.white70,fontSize:11,height:1.5))])),
        const SizedBox(height:24),Text(_pick(context,'ALL EIGHT APPROACHES','التوجهات الثمانية','LES HUIT APPROCHES'),style:const TextStyle(color:_phGold,fontSize:11,fontWeight:FontWeight.w900,letterSpacing:.8)),const SizedBox(height:14),
        ...result.ranked.asMap().entries.map((item){final i=item.key;final entry=item.value;final a=philosophyApproaches.firstWhere((v)=>v.id==entry.key);final color=palette[i];return Padding(padding:const EdgeInsets.only(bottom:12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:Text(name(a),style:const TextStyle(fontWeight:FontWeight.w800))),Text('${entry.value}%',style:TextStyle(color:color,fontWeight:FontWeight.w900))]),const SizedBox(height:7),ClipRRect(borderRadius:BorderRadius.circular(20),child:LinearProgressIndicator(value:entry.value/100,minHeight:8,color:color,backgroundColor:mindSurfaceRaised))]));}),
        const SizedBox(height:18),Text(_pick(context,'YOUR CLOSEST THREE CURRENTS','أقرب ثلاثة تيارات إليك','TES TROIS COURANTS LES PLUS PROCHES'),style:const TextStyle(color:_phGold,fontSize:11,fontWeight:FontWeight.w900,letterSpacing:.8)),const SizedBox(height:13),
        ...List.generate(top.length,(i){final a=top[i];final color=palette[i];final score=result.percentages[a.id]!;return Container(margin:const EdgeInsets.only(bottom:15),padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:mindSurface,borderRadius:BorderRadius.circular(21),border:Border.all(color:color.withOpacity(.4))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[Container(width:34,height:34,alignment:Alignment.center,decoration:BoxDecoration(color:color.withOpacity(.14),borderRadius:BorderRadius.circular(11)),child:Text('${i+1}',style:TextStyle(color:color,fontWeight:FontWeight.w900))),const SizedBox(width:10),Expanded(child:Text(name(a),style:const TextStyle(fontSize:16,fontWeight:FontWeight.w900))),Text('$score%',style:TextStyle(color:color,fontWeight:FontWeight.w900))]),
          const SizedBox(height:11),Text(summary(a),style:const TextStyle(color:mindMuted,fontSize:12,height:1.55)),
          const SizedBox(height:14),Text(_pick(context,'KEY THINKERS','أبرز المفكرين','PENSEURS MARQUANTS'),style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.w900)),const SizedBox(height:7),Wrap(spacing:6,runSpacing:6,children:thinkers(a).map((v)=>Chip(label:Text(v,style:const TextStyle(fontSize:10)),backgroundColor:mindSurfaceRaised,side:BorderSide(color:color.withOpacity(.2)))).toList()),
          const SizedBox(height:13),Text(_pick(context,'CORE IDEAS','الأفكار الأساسية','IDÉES CLÉS'),style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.w900)),const SizedBox(height:8),...principles(a).map((v)=>bullet(v,color)),
          const SizedBox(height:13),Text(_pick(context,'POINTS OF CONNECTION','نقاط التقارب','POINTS DE CONVERGENCE'),style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.w900)),const SizedBox(height:8),...agreements(a).map((v)=>bullet(v,color)),
          const SizedBox(height:13),Text(_pick(context,'IMPORTANT DIFFERENCES','أوجه الاختلاف','DIFFÉRENCES IMPORTANTES'),style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.w900)),const SizedBox(height:8),...tensions(a).map((v)=>bullet(v,color)),
          const SizedBox(height:13),Container(width:double.infinity,padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:color.withOpacity(.09),borderRadius:BorderRadius.circular(14)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(_pick(context,'A QUESTION TO EXPLORE','سؤال للتأمل','QUESTION À EXPLORER'),style:TextStyle(color:color,fontSize:9,fontWeight:FontWeight.w900)),const SizedBox(height:6),Text(prompt(a),style:const TextStyle(fontSize:11,height:1.45))]))
        ]));}),
        const SizedBox(height:5),Text(_pick(context,'Historical note: these traditions are diverse and have changed across centuries. The thinkers listed are influential representatives, not necessarily founders; some thinkers overlap several traditions.','ملاحظة تاريخية: هذه التيارات متنوعة وتطورت عبر قرون. الأسماء المذكورة من أبرز ممثليها وليست بالضرورة مؤسسين، وقد يتقاطع بعض المفكرين مع أكثر من تيار.','Note historique : ces traditions sont diverses et ont évolué au fil des siècles. Les personnes citées sont des représentants influents, pas nécessairement des fondateurs ; certains penseurs se rattachent à plusieurs traditions.'),style:const TextStyle(color:mindMuted,fontSize:10,height:1.55)),
        const SizedBox(height:10),Text(_pick(context,'This is an educational self-reflection activity, not a validated philosophical, psychological or diagnostic test. It does not determine your identity or beliefs.','هذا نشاط تعليمي للتأمل الذاتي، وليس اختباراً فلسفياً أو نفسياً معتمداً أو أداة تشخيص. لا يحدد هويتك أو معتقداتك.','Cette activité éducative n’est pas un test philosophique ou psychologique validé ni un outil diagnostique. Elle ne définit ni ton identité ni tes convictions.'),style:const TextStyle(color:mindMuted,fontSize:10,height:1.55)),
        const SizedBox(height:20),SizedBox(height:52,child:FilledButton(onPressed:()=>Navigator.of(context).popUntil((r)=>r.isFirst),style:FilledButton.styleFrom(backgroundColor:_phGold,foregroundColor:const Color(0xFF211A10)),child:Text(_pick(context,'BACK TO HOME','العودة للرئيسية','RETOUR À L’ACCUEIL'),style:const TextStyle(fontWeight:FontWeight.w900))))
      ]))));
  }
}
