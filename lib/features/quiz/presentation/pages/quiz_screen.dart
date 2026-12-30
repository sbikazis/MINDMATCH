import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/step05_assessment_catalog.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/results/presentation/pages/personality_result_screen.dart';
import 'package:mindmatch/features/results/presentation/pages/step05_result_screen.dart';
import 'package:mindmatch/features/results/presentation/pages/friendship_result_screen.dart';
import 'package:mindmatch/features/challenges/data/challenge_codec.dart';
import 'package:mindmatch/features/ads/data/mindmatch_ads.dart';
import 'package:mindmatch/features/daily/data/mindmatch_retention.dart';
import 'package:mindmatch/features/results/presentation/pages/result_screen.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key,this.incomingChallenge,this.questions,this.isDaily=false,this.assessmentId,this.onLiveAnswersSubmitted,this.onLiveQuestionSubmitted,this.onLiveRevealConfirmed,this.onLiveRoundCompleted,this.initialAnswers=const [],this.initialQuestionIndex=0,this.onLiveProgressChanged});
  final ChallengeData? incomingChallenge;
  final List<QuizQuestion>? questions;
  final bool isDaily;
  final String? assessmentId;
  final Future<void> Function(List<int> answers)? onLiveAnswersSubmitted;
  final Future<Map<String, dynamic>> Function(int questionIndex, int answer)? onLiveQuestionSubmitted;
  final Future<void> Function(int questionIndex)? onLiveRevealConfirmed;
  final Future<void> Function(List<int> answers)? onLiveRoundCompleted;
  final List<int> initialAnswers;
  final int initialQuestionIndex;
  final Future<void> Function(int currentIndex, List<int> answers)? onLiveProgressChanged;
  @override
  State<QuizScreen> createState()=>_QuizScreenState();
}
class _QuizScreenState extends State<QuizScreen>{
  late final List<int> _answers;
  @override
  void initState() {
    super.initState();
    _answers = List<int>.of(widget.initialAnswers);
    _current = widget.initialQuestionIndex.clamp(0, _questions.length - 1).toInt();
  }
  List<QuizQuestion> get _questions {
    final ids = widget.incomingChallenge?.questionIds;
    if (ids != null && ids.isNotEmpty) {
      return ids.map((id) => mindMatchQuestions.firstWhere((question) => question.id == id)).toList(growable:false);
    }
    if (widget.incomingChallenge != null) return mindMatchQuestions.take(widget.incomingChallenge!.answers.length).toList(growable:false);
    final supplied = widget.questions;
    return supplied == null || supplied.isEmpty
        ? mindMatchQuestions
        : supplied;
  }
  int _current=0;
  bool _isSubmittingLive = false;
  bool _liveCurrentQuestionRevealed = false;
  void _select(int answer){HapticFeedback.selectionClick();setState((){if(_answers.length>_current){_answers[_current]=answer;}else{_answers.add(answer);}});final save=widget.onLiveProgressChanged;if(save!=null)unawaited(save(_current,List<int>.unmodifiable(_answers)));}
  Future<void> _next() async {
    if(_answers.length<=_current || _isSubmittingLive)return;
    HapticFeedback.lightImpact();
    if (widget.onLiveQuestionSubmitted != null && !_liveCurrentQuestionRevealed) {
      setState(() => _isSubmittingLive = true);
      try {
        final save = widget.onLiveProgressChanged;
        if (save != null) {
          await save(_current, List<int>.unmodifiable(_answers));
        }
        if (!mounted) return;
        final reveal = await widget.onLiveQuestionSubmitted!(_current, _answers[_current]);
        if (!mounted) return;
        final hostAnswer = reveal['hostAnswer'] as int? ?? -1;
        final participantAnswer = reveal['participantAnswer'] as int? ?? -1;
        final matched = hostAnswer == participantAnswer;
        final language = AppStrings.of(context).languageCode;
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: mindSurfaceRaised,
            title: Text(language == 'ar' ? 'انكشفت الإجابتان' : language == 'fr' ? 'Réponses révélées' : 'Both answers revealed'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Builder(builder: (context) {
                  final localized = localizedQuestion(_questions[_current], language);
                  String answerLabel(int answer) => answer >= 0 && answer < localized.options.length
                      ? localized.options[answer]
                      : '—';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${language == 'ar' ? 'إجابة المضيف' : language == 'fr' ? 'Réponse hôte' : 'Host answer'}: ${answerLabel(hostAnswer)}'),
                      const SizedBox(height: 8),
                      Text('${language == 'ar' ? 'إجابة اللاعب' : language == 'fr' ? 'Réponse joueur' : 'Player answer'}: ${answerLabel(participantAnswer)}'),
                    ],
                  );
                }),
                const SizedBox(height: 12),
                Text(matched
                    ? (language == 'ar' ? 'تطابق!' : language == 'fr' ? 'Correspondance !' : 'Match!')
                    : (language == 'ar' ? 'اختلاف' : language == 'fr' ? 'Différence' : 'Different answers'),
                  style: TextStyle(fontWeight: FontWeight.w900, color: matched ? mindGold : mindLilac)),
              ],
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(language == 'ar' ? 'متابعة' : language == 'fr' ? 'Continuer' : 'Continue'),
              ),
            ],
          ),
        );
        if (!mounted) return;
        final confirmReveal = widget.onLiveRevealConfirmed;
        if (confirmReveal != null) {
          await confirmReveal(_current);
        }
        _liveCurrentQuestionRevealed = true;
      } catch (error) {
        if (mounted) {
          setState(() => _isSubmittingLive = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
        }
        return;
      }
      if (mounted) setState(() => _isSubmittingLive = false);
    }
    if(_current<_questions.length-1){
      setState(() {
        _current++;
        _liveCurrentQuestionRevealed = false;
      });
      final save=widget.onLiveProgressChanged;
      if(save!=null)unawaited(save(_current,List<int>.unmodifiable(_answers)));
      return;
    }
    if (widget.onLiveQuestionSubmitted != null) {
      try {
        final onCompleted = widget.onLiveRoundCompleted;
        if (onCompleted != null) {
          await onCompleted(List<int>.unmodifiable(_answers));
        }
        unawaited(_recordQuestionExploration());
        if (mounted) Navigator.of(context).pop();
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.toString())),
          );
        }
      }
      return;
    }
    if (widget.onLiveAnswersSubmitted != null) {
      try {
        await widget.onLiveAnswersSubmitted!(List<int>.unmodifiable(_answers));
        unawaited(_recordQuestionExploration());
        if (mounted) Navigator.of(context).pop();
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.toString())),
          );
        }
      }
      return;
    }
    unawaited(_recordQuestionExploration());
    await MindMatchAds.instance.showInterstitialBetweenRounds();
    if (!mounted) return;
    if (widget.isDaily) {
      await MindMatchRetention.instance.recordDailyCompletion(DateTime.now());
      if (!mounted) return;
    }
    if (_questions.first.id.startsWith('df_')) {
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => FriendshipResultScreen(
          answers: List<int>.unmodifiable(_answers),
          questions: _questions,
          incomingChallenge: widget.incomingChallenge,
        ),
      ));
      return;
    }
    if (widget.assessmentId == 'emotional_intelligence' ||
        widget.assessmentId == 'professional_interests' ||
        widget.assessmentId == 'philosophy') {
      final grouped = <String, List<int>>{};
      for (var index = 0; index < _questions.length; index++) {
        grouped.putIfAbsent(_questions[index].category, () => []).add(_answers[index]);
      }
      final dimensionScores = <String, double>{
        for (final entry in grouped.entries)
          entry.key: entry.value.reduce((a, b) => a + b) /
              (entry.value.length * 3) * 100,
      };
      final overallScore = dimensionScores.isEmpty
          ? null
          : dimensionScores.values.reduce((a, b) => a + b) /
              dimensionScores.length;
      final title = widget.assessmentId == 'emotional_intelligence'
          ? 'Emotional Intelligence Report'
          : widget.assessmentId == 'professional_interests'
              ? 'Professional Interests Report'
              : 'Philosophy Reflection Report';
      await MindMatchHistory.instance.record(
        answers: List<int>.unmodifiable(_answers),
        questionIds: _questions.map((question) => question.id).toList(growable: false),
        assessmentId: widget.assessmentId,
        assessmentTitle: title,
        overallScore: overallScore,
        dimensionScores: dimensionScores,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => Step05ResultScreen(
          assessmentId: widget.assessmentId!,
          answers: List<int>.unmodifiable(_answers),
          questions: _questions,
        ),
      ));
      return;
    }
    if (widget.assessmentId != null) {
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => PersonalityResultScreen(
          assessmentId: widget.assessmentId!,
          answers: List<int>.unmodifiable(_answers),
          questions: _questions,
        ),
      ));
      return;
    }
    Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
      pageBuilder:(_,animation,secondaryAnimation)=>ResultScreen(answers:List<int>.unmodifiable(_answers),quizQuestions:_questions,incomingChallenge:widget.incomingChallenge),
      transitionsBuilder:(_,animation,secondaryAnimation,child)=>FadeTransition(opacity:CurvedAnimation(parent:animation,curve:Curves.easeOut),child:child),
    ));
  }
  Future<void> _recordQuestionExploration() async {
    final eventId = 'quiz:${widget.assessmentId ?? "standard"}:${DateTime.now().microsecondsSinceEpoch}';
    await MindMatchJourney.instance.complete(
      eventId: eventId,
      activity: MindJourneyActivity.questionExploration,
      questionIds: _questions.map((question) => question.id),
    );
  }

  @override
  Widget build(BuildContext context){
    final s=AppStrings.of(context);
    final isArabic = s.languageCode == 'ar';
    final question=_questions[_current];
    final isPersonalityLab = const {'personality', 'thinking', 'emotional', 'reading'}.contains(widget.assessmentId);
    final localized = isPersonalityLab
        ? localizedPersonalityLabQuestion(question, s.languageCode)
        : localizedQuestion(question, s.languageCode);
    final selected=_answers.length>_current?_answers[_current]:-1;
    final progress=(_current+1)/_questions.length;
    return Scaffold(
      appBar:AppBar(leading:IconButton(icon:const Icon(Icons.close_rounded),onPressed:()=>Navigator.of(context).pop()),title:Text(s.t('mindLab'),style:TextStyle(fontSize:12,letterSpacing:isArabic?0:1.5,fontWeight:FontWeight.w900)),actions:[Padding(padding:const EdgeInsetsDirectional.only(end:21),child:Center(child:Text('${_current+1} / ${_questions.length}',style:const TextStyle(color:mindLilac,fontSize:12,fontWeight:FontWeight.w900))))]),
      body:SafeArea(child:Padding(padding:const EdgeInsets.fromLTRB(22,14,22,22),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(20),child:TweenAnimationBuilder<double>(tween:Tween(begin:0,end:progress),duration:const Duration(milliseconds:420),curve:Curves.easeOutCubic,builder:(_,value,__)=>LinearProgressIndicator(value:value,minHeight:7,backgroundColor:mindSurfaceRaised,color:mindPurple)))),const SizedBox(width:12),Text('${(progress*100).round()}%',style:const TextStyle(color:mindMuted,fontSize:10,fontWeight:FontWeight.w800))]),
        const SizedBox(height:31),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, .035), end: Offset.zero).animate(animation),
              child: child,
            ),
          ),
          child: Column(
            key: ValueKey('question-${question.id}'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:7),decoration:BoxDecoration(color:const Color(0xFF30234B),borderRadius:BorderRadius.circular(30),border:Border.all(color:const Color(0xFF574477))),child:Text(localized.category,style:TextStyle(color:mindLilac,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:isArabic?0:.8))),
              const SizedBox(height:17),
              Text(localized.prompt,style:TextStyle(fontSize:27,height:1.3,fontWeight:FontWeight.w900,letterSpacing:isArabic?0:-.5)),
              const SizedBox(height:9),
              Text(s.t('firstInstinct'),style:const TextStyle(color:mindMuted,fontSize:13,height:1.5)),
            ],
          ),
        ),
        const SizedBox(height:24),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, .025), end: Offset.zero).animate(animation),
                child: child,
              ),
            ),
            child: ListView.separated(
              key: ValueKey('options-${question.id}'),
              itemCount: localized.options.length,
              separatorBuilder: (_, __) => const SizedBox(height: 11),
              itemBuilder: (context, index) {
                final isSelected = selected == index;
                final letter = String.fromCharCode(65 + index);
                return Semantics(
                  button: true,
                  selected: isSelected,
                  label: '$letter. ${localized.options[index]}',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(19),
                    onTap: _isSubmittingLive ? null : () => _select(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 190),
                      curve: Curves.easeOut,
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 17),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(colors: [Color(0xFF3B2A5C), Color(0xFF28203C)])
                            : null,
                        color: isSelected ? null : mindSurface,
                        borderRadius: BorderRadius.circular(19),
                        border: Border.all(
                          color: isSelected ? mindPurple : const Color(0xFF352B4A),
                          width: isSelected ? 1.6 : 1,
                        ),
                        boxShadow: isSelected
                            ? [BoxShadow(color: mindPurple.withOpacity(.12), blurRadius: 18, offset: const Offset(0, 7))]
                            : [],
                      ),
                      child: Row(children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? mindPurple : mindSurfaceRaised,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Text(letter, style: TextStyle(
                            color: isSelected ? const Color(0xFF160F25) : mindLilac,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          )),
                        ),
                        const SizedBox(width: 13),
                        Expanded(child: Text(
                          localized.options[index],
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected ? Colors.white : const Color(0xFFD4CDDF),
                          ),
                        )),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 160),
                          child: isSelected
                              ? const Icon(Icons.check_circle_rounded, key: ValueKey('selected'), color: mindLilac, size: 21)
                              : const Icon(Icons.circle_outlined, key: ValueKey('unselected'), color: Color(0xFF5A506B), size: 20),
                        ),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        SizedBox(width:double.infinity,height:56,child:FilledButton(onPressed:selected<0 || _isSubmittingLive?null:_next,style:FilledButton.styleFrom(backgroundColor:mindPurple,disabledBackgroundColor:const Color(0xFF302744),foregroundColor:const Color(0xFF160F25),disabledForegroundColor:mindMuted,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(17))),child:_isSubmittingLive
          ? Row(mainAxisAlignment:MainAxisAlignment.center,children:[
              const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2,color:mindMuted)),
              const SizedBox(width:10),
              Text(s.languageCode=='ar'?'بانتظار إجابة اللاعب الآخر':s.languageCode=='fr'?'En attente de l’autre joueur':'Waiting for the other player',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),
            ])
          : Row(mainAxisAlignment:MainAxisAlignment.center,children:[Text(_current==_questions.length-1?s.t('reveal'):s.t('continue'),style:TextStyle(fontWeight:FontWeight.w900,fontSize:12,letterSpacing:isArabic?0:.4)),const SizedBox(width:8),Icon(isArabic?Icons.arrow_back_rounded:Icons.arrow_forward_rounded,size:17)]))),
      ]))),
    );
  }
}
