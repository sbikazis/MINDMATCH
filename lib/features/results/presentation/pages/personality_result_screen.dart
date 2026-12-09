import 'dart:async';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

class PersonalityResultScreen extends StatefulWidget {
  const PersonalityResultScreen({super.key,required this.assessmentId,required this.answers,required this.questions,this.saveToHistory=true});
  final String assessmentId;
  final List<int> answers;
  final List<QuizQuestion> questions;
  final bool saveToHistory;

  @override
  State<PersonalityResultScreen> createState()=>_PersonalityResultScreenState();
}

class _PersonalityResultScreenState extends State<PersonalityResultScreen> {
  late final PersonalityAssessmentOutcome outcome;

  @override
  void initState() {
    super.initState();
    outcome=assessPersonalityLab(widget.assessmentId,widget.answers);
    if(widget.saveToHistory) {
      unawaited(MindMatchHistory.instance.record(
        answers:widget.answers,
        questionIds:widget.questions.map((question)=>question.id).toList(growable:false),
      ));
    }
  }

  Future<void> _share() async {
    final s=AppStrings.of(context);
    final code=outcome.typeCode==null?'': ' — ${outcome.typeCode}';
    await Share.share('${s.t(outcome.titleKey)}$code\n\n${s.t(outcome.descriptionKey)}\n\n${s.t('labDisclaimer')}\n\nMINDMATCH');
  }

  @override
  Widget build(BuildContext context) {
    final s=AppStrings.of(context);
    final code=outcome.typeCode;
    return Scaffold(
      appBar:AppBar(automaticallyImplyLeading:false,title:Text(s.t('personalityLabTitle'),style:const TextStyle(fontSize:11,letterSpacing:1.5,fontWeight:FontWeight.w900)),actions:[IconButton(onPressed:()=>Navigator.of(context).popUntil((route)=>route.isFirst),icon:const Icon(Icons.close_rounded))]),
      body:SafeArea(child:ListView(padding:const EdgeInsets.fromLTRB(22,28,22,30),children:[
        Container(
          padding:const EdgeInsets.fromLTRB(22,28,22,25),
          decoration:BoxDecoration(borderRadius:BorderRadius.circular(28),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF49316F),Color(0xFF211832),Color(0xFF15121F)]),border:Border.all(color:const Color(0xFF8065B4).withOpacity(.8)),boxShadow:[BoxShadow(color:mindPurple.withOpacity(.12),blurRadius:30,offset:const Offset(0,12))]),
          child:Column(children:[
            const Icon(Icons.psychology_alt_rounded,color:mindGold,size:31),
            const SizedBox(height:18),
            Text(s.t(outcome.titleKey),textAlign:TextAlign.center,style:const TextStyle(color:mindLilac,fontSize:11,fontWeight:FontWeight.w900,letterSpacing:1.2)),
            if(code!=null)...[
              const SizedBox(height:13),
              Text(code,textAlign:TextAlign.center,style:const TextStyle(fontSize:48,fontWeight:FontWeight.w900,letterSpacing:2.5)),
            ],
            const SizedBox(height:15),
            Text(s.t(outcome.descriptionKey),textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFFE0D7EB),fontSize:14,height:1.6)),
          ]),
        ),
        const SizedBox(height:18),
        Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:mindSurface,borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFF493B60))),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Icon(Icons.info_outline_rounded,color:mindGold,size:19),
          const SizedBox(width:11),
          Expanded(child:Text(s.t('labDisclaimer'),style:const TextStyle(color:mindMuted,fontSize:11,height:1.5))),
        ])),
        const SizedBox(height:24),
        SizedBox(height:54,child:FilledButton.icon(onPressed:_share,icon:const Icon(Icons.share_rounded),label:Text(s.t('labShareResult')))),
        const SizedBox(height:10),
        SizedBox(height:50,child:OutlinedButton(onPressed:()=>Navigator.of(context).popUntil((route)=>route.isFirst),child:Text(s.t('labBackDiscover')))),
      ])),
    );
  }
}
