import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/assessment/domain/assessment_engine.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/features/challenges/data/challenge_codec.dart';
import 'package:mindmatch/features/ads/data/mindmatch_ads.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/core/assessment/assessment_record.dart';
import 'package:mindmatch/core/assessment/local_assessment_repository.dart';
import 'package:mindmatch/features/groups/data/group_challenge_store.dart';
import 'package:mindmatch/features/groups/presentation/pages/group_challenges_screen.dart';
import 'package:mindmatch/features/realtime/data/live_room_client.dart';
import 'package:mindmatch/features/realtime/presentation/pages/live_room_screen.dart';

class ResultScreen extends StatefulWidget{
  const ResultScreen({super.key,required this.answers,required this.quizQuestions,this.incomingChallenge,this.saveToHistory=true,this.showBannerAd=false});
  final List<int> answers;
  final List<QuizQuestion> quizQuestions;
  final ChallengeData? incomingChallenge;
  final bool saveToHistory;
  final bool showBannerAd;
  @override
  State<ResultScreen> createState()=>_ResultScreenState();
}
class _ResultScreenState extends State<ResultScreen>{
  final GlobalKey _resultCardKey = GlobalKey();
  bool _copied=false;
  bool _guessSubmitted = false;
  int _predictedMatches = 0;

  Map<String, int> get _categoryCounts {
    final counts = <String, int>{};
    for (final question in widget.quizQuestions) {
      final category = localizedQuestion(question, Localizations.localeOf(context).languageCode).category;
      counts.update(category, (value) => value + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  String _personalReportText() {
    final language = Localizations.localeOf(context).languageCode;
    final title = language == 'ar'
        ? 'تقريري الشخصي في MINDMATCH'
        : language == 'fr'
            ? 'Mon rapport personnel MINDMATCH'
            : 'My MINDMATCH personal report';
    final answers = widget.quizQuestions.asMap().entries.map((entry) {
      final localized = localizedQuestion(entry.value, language);
      return '${entry.key + 1}. ${localized.category}\n${localized.prompt}\n→ ${localized.options[widget.answers[entry.key]]}';
    }).join('\n\n');
    final disclaimer = language == 'ar'
        ? 'MINDMATCH — هذا ملخص لاختياراتك في هذه الجولة، وليس تشخيصاً نفسياً.'
        : language == 'fr'
            ? 'MINDMATCH — un résumé de tes choix pendant cette partie, pas un diagnostic psychologique.'
            : 'MINDMATCH — a reflection of this round’s choices, not a psychological diagnosis.';
    return '$title\n\n$answers\n\n$disclaimer';
  }

  Future<void> _sharePersonalReport() async {
    final language = Localizations.localeOf(context).languageCode;
    await Share.share(
      _personalReportText(),
      subject: language == 'ar'
          ? 'تقريري الشخصي في MINDMATCH'
          : language == 'fr'
              ? 'Mon rapport personnel MINDMATCH'
              : 'MINDMATCH — personal report',
    );
    if (!mounted) return;
    final message = language == 'ar'
        ? 'تمت مشاركة تقريرك'
        : language == 'fr'
            ? 'Rapport partagé'
            : 'Report shared';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void initState(){
    super.initState();
    if(widget.saveToHistory){
      final report = widget.incomingChallenge == null
          ? AssessmentEngine.evaluateLegacyChoices(
              assessmentId: 'quiz_reflection',
              title: 'Quiz reflection',
              questions: widget.quizQuestions,
              answers: widget.answers,
            )
          : AssessmentEngine.evaluateCompatibility(
              assessmentId: 'friendship_match',
              title: 'Friendship match',
              questions: widget.quizQuestions,
              answers: widget.answers,
              otherAnswers: widget.incomingChallenge!.answers,
            );
      final questionIds = widget.quizQuestions
          .map((question) => question.id)
          .toList(growable: false);
      unawaited(MindMatchHistory.instance.record(
        answers: widget.answers,
        questionIds: questionIds,
        friendAnswers: widget.incomingChallenge?.answers,
        assessmentId: report.assessmentId,
        assessmentTitle: report.assessmentTitle,
        overallScore: report.overallScore,
        dimensionScores: {
          for (final dimension in report.dimensions)
            dimension.key: dimension.score,
        },
        assessmentReport: report.toJson(),
      ));
      final completedAt = DateTime.now();
      unawaited(LocalAssessmentRepository.instance.save(AssessmentRecord(
        id: 'result:${completedAt.microsecondsSinceEpoch}',
        assessmentId: widget.incomingChallenge == null
            ? 'general'
            : 'challenge_response',
        completedAt: completedAt,
        questionIds: questionIds,
        answers: widget.answers,
        reportData: const {'reportType': 'answer-reflection'},
      )));
    }
  }
  String get _challengeCode=>ChallengeCodec.encode(widget.answers,questionIds:widget.quizQuestions.map((question)=>question.id).toList(growable:false));
  Future<void> _copyChallenge()async{
    await Clipboard.setData(ClipboardData(text:_challengeCode));
    if(!mounted)return;
    HapticFeedback.lightImpact();
    setState(()=>_copied=true);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(AppStrings.of(context).t('copiedToast'))));
  }
  Future<void> _copyResponseCode() async {
    await Clipboard.setData(ClipboardData(text: _challengeCode));
    if (!mounted) return;
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppStrings.of(context).t('groupResponseCopied'))),
    );
  }

  Future<void> _shareResponseCode() async {
    final s = AppStrings.of(context);
    await Share.share(
      '${s.t('groupResponseCode')}:\n$_challengeCode\n'
      '${s.t('groupResponseShareBody')}',
      subject: s.languageCode == 'ar' ? 'إجاباتي في تحدي MINDMATCH' : s.languageCode == 'fr' ? 'Mes réponses au défi MINDMATCH' : 'MINDMATCH — my challenge answers',
    );
  }

  Future<void> _createLiveRoom() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => LiveRoomScreen(
        hostQuestionIds: widget.quizQuestions.map((question) => question.id).toList(growable: false),
        hostAnswers: widget.answers,
      ),
    ));
  }

  Future<void> _createGroupChallenge() async {
    final s = AppStrings.of(context);
    final group = await GroupChallengeStore.instance.create(
      title: s.t('groupDefaultTitle'),
      questionIds: widget.quizQuestions.map((question) => question.id).toList(growable: false),
      hostAnswers: widget.answers,
    );
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => GroupChallengesScreen(initialGroupId: group.id),
    ));
  }

  Future<void> _shareChallenge() async {
    final s = AppStrings.of(context);
    final language = s.languageCode;
    final inviteUrl = Uri.https(
      'sbikazis.github.io',
      '/MINDMATCH/challenge.html',
      {'code': _challengeCode},
    );
    final invitation = language == 'ar'
        ? '${s.t('heroTitle').replaceAll('\n', ' ')}\n'
            'MINDMATCH — ${s.t('heroBody')}\n\n'
            '${s.t('invite')}:\n$_challengeCode\n\n'
            'افتح الدعوة: $inviteUrl\n'
            'هل أنت جديد؟ افتح MINDMATCH، واختر «انضم إلى صديق»، ثم أدخل الرمز.'
        : language == 'fr'
            ? '${s.t('heroTitle').replaceAll('\n', ' ')}\n'
                'MINDMATCH — ${s.t('heroBody')}\n\n'
                '${s.t('invite')}:\n$_challengeCode\n\n'
                'Ouvre l’invitation : $inviteUrl\n'
                'Nouveau sur MINDMATCH ? Choisis « Rejoindre un ami » et colle le code.'
            : '${s.t('heroTitle').replaceAll('\n', ' ')}\n'
                'MINDMATCH — ${s.t('heroBody')}\n\n'
                '${s.t('invite')}:\n$_challengeCode\n\n'
                'Open the invitation: $inviteUrl\n'
                'New here? Open MINDMATCH, choose “Join a friend”, and paste the code.';
    await Share.share(
      invitation,
      subject: language == 'ar'
          ? 'تحدٍ جديد من MINDMATCH'
          : language == 'fr'
              ? 'Un défi MINDMATCH pour toi'
              : 'MINDMATCH — a friend challenged you',
    );
  }

  Future<void> _shareResult(int score) async {
    final s = AppStrings.of(context);
    final language = s.languageCode;
    final detail = widget.quizQuestions.asMap().entries.map((entry) {
      final localized = localizedQuestion(entry.value, language);
      final index = entry.key;
      return '${index + 1}. ${localized.category}: ${localized.prompt}\n'
          '${s.t('you')}: ${localized.options[widget.answers[index]]}\n'
          '${s.t('friend')}: ${localized.options[widget.incomingChallenge!.answers[index]]}';
    }).join('\n\n');
    final message = '${s.scoreShare(score)}\nMINDMATCH — ${s.verdict(score)}\n'
        '${s.t('where')}: $score%\n\n$detail';
    final subject = language == 'ar'
        ? 'نتيجتي في MINDMATCH'
        : language == 'fr'
            ? 'Mon résultat MINDMATCH'
            : 'My MINDMATCH result';
    try {
      await WidgetsBinding.instance.endOfFrame;
      final renderObject = _resultCardKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        await Share.share(message, subject: subject);
        return;
      }
      final ui.Image image = await renderObject.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) throw StateError('Could not render the result card.');
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/mindmatch-result.png');
      await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: message,
        subject: subject,
      );
    } catch (_) {
      await Share.share(message, subject: subject);
    }
    if (!mounted) return;
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.t('sharedToast'))),
    );
  }


  Widget _guessBeforeReveal(AppStrings s) {
    final rtl = s.languageCode == 'ar';
    return SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF382852), Color(0xFF171326)]),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF725A9B)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.visibility_outlined, color: mindGold, size: 34),
          const SizedBox(height: 15),
          Text(rtl ? 'قبل أن ترى النتيجة…' : s.languageCode == 'fr' ? 'AVANT LE RÉSULTAT…' : 'BEFORE THE REVEAL…',
            style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 10),
          Text(rtl ? 'كم إجابة تعتقد أنها تطابقت؟' : s.languageCode == 'fr' ? 'Combien de réponses seront identiques ?' : 'How many answers do you think matched?',
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, height: 1.3)),
          const SizedBox(height: 8),
          Text(rtl ? 'سجّل توقعك أولاً، ثم اكشف المقارنة الحقيقية. هذا التوقع لا يغيّر نتيجة التطابق.' : s.languageCode == 'fr' ? 'Enregistre ta prédiction avant la comparaison. Elle ne modifie pas le score réel.' : 'Lock in your prediction before the comparison. It will not change the actual match score.',
            style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.5)),
          const SizedBox(height: 22),
          Center(child: Text('$_predictedMatches / ${widget.answers.length}',
            style: const TextStyle(color: mindLilac, fontSize: 34, fontWeight: FontWeight.w900))),
          Slider(value: _predictedMatches.toDouble(), min: 0, max: widget.answers.length.toDouble(),
            divisions: widget.answers.length, label: '$_predictedMatches',
            onChanged: (value) => setState(() => _predictedMatches = value.round())),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('0', style: TextStyle(color: mindMuted)),
            Text('${widget.answers.length}', style: const TextStyle(color: mindMuted)),
          ]),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, height: 52, child: FilledButton.icon(
            onPressed: () => setState(() => _guessSubmitted = true),
            icon: const Icon(Icons.auto_awesome_rounded),
            label: Text(rtl ? 'اكشف النتيجة' : s.languageCode == 'fr' ? 'RÉVÉLER' : 'REVEAL THE MATCH'),
          )),
        ]),
      ),
    )));
  }

  @override
  Widget build(BuildContext context){
    final s=AppStrings.of(context);
    final isArabic = s.languageCode == 'ar';
    final other=widget.incomingChallenge;
    final score=other==null?null:calculateMatchPercent(widget.answers,other.answers);
    final matches=other==null?0:List<int>.generate(widget.answers.length,(i)=>i).where((i)=>widget.answers[i]==other.answers[i]).length;
    return Scaffold(
      bottomNavigationBar: widget.showBannerAd ? const MindMatchBannerAd() : null,
      appBar:AppBar(automaticallyImplyLeading:false,title:Text(s.t('report'),style:TextStyle(fontSize:12,letterSpacing:isArabic?0:1,fontWeight:FontWeight.w900)),actions:[IconButton(onPressed:()=>Navigator.of(context).popUntil((route)=>route.isFirst),icon:const Icon(Icons.close_rounded))]),
      body: other != null && !_guessSubmitted ? _guessBeforeReveal(s) : SafeArea(child:ListView(padding:const EdgeInsets.fromLTRB(22,14,22,30),children:[
        RepaintBoundary(key: _resultCardKey, child: Container(padding:const EdgeInsets.fromLTRB(20,27,20,25),decoration:BoxDecoration(borderRadius:BorderRadius.circular(29),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF49316F),Color(0xFF211832),Color(0xFF15121F)]),border:Border.all(color:const Color(0xFF8065B4).withOpacity(.8)),boxShadow:[BoxShadow(color:mindPurple.withOpacity(.12),blurRadius:30,offset:const Offset(0,12))]),child:Column(children:[
          const Icon(Icons.auto_awesome_rounded,color:mindGold,size:27),const SizedBox(height:13),
          Text(score==null?s.t('yourMind'):'$score%',textAlign:TextAlign.center,style:TextStyle(fontSize:score==null?40:58,height:1.05,fontWeight:FontWeight.w900,letterSpacing:-1.5)),
          const SizedBox(height:10),
          Text(score==null?s.t('firstHalf'):s.verdict(score),style:TextStyle(color:mindLilac,fontSize:11,fontWeight:FontWeight.w900,letterSpacing:isArabic?0:.8)),
          const SizedBox(height:18),Container(height:1,width:70,color:const Color(0xFF8B73B4).withOpacity(.5)),const SizedBox(height:16),
          Text(score==null?s.t('firstDescription'):'$matches / ${widget.answers.length}  ·  ${score==100?s.t('sameDescription'):s.t('diffDescription')}',textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFFD2C8E2),height:1.55,fontSize:13)),
        ]))),
        if (other != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(16), border: Border.all(color: mindBorder)),
            child: Row(children: [
              const Icon(Icons.visibility_rounded, color: mindLilac, size: 19),
              const SizedBox(width: 10),
              Expanded(child: Text(
                isArabic
                  ? 'توقعك: $_predictedMatches من ${widget.answers.length} — الفرق: ${(_predictedMatches - matches).abs()}'
                  : s.languageCode == 'fr'
                    ? 'Ta prédiction : $_predictedMatches / ${widget.answers.length} — écart : ${(_predictedMatches - matches).abs()}'
                    : 'Your prediction: $_predictedMatches / ${widget.answers.length} — off by ${(_predictedMatches - matches).abs()}',
                style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w800),
              )),
            ]),
          ),
        ],
        const SizedBox(height:24),
        ...[
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF493B60))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.psychology_alt_rounded, color: mindGold, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(s.languageCode == 'ar' ? 'ملف اختياراتك في هذه الجولة' : s.languageCode == 'fr' ? 'TON PROFIL DE CETTE PARTIE' : 'YOUR CHOICES THIS ROUND', style: TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: isArabic ? 0 : .6))),
              ]),
              const SizedBox(height: 8),
              Text(s.languageCode == 'ar'
                ? 'هذا ملخص لما اخترته فعلياً، وليس تشخيصاً نفسياً أو حكماً ثابتاً على شخصيتك.'
                : s.languageCode == 'fr'
                  ? 'Un résumé de tes choix réels, pas un diagnostic psychologique ni une étiquette définitive.'
                  : 'A transparent summary of the choices you made — not a psychological diagnosis or a fixed personality label.',
                style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.55)),
              const SizedBox(height: 13),
              ..._categoryCounts.entries.map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  Expanded(child: Text(entry.key, style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w800))),
                  Text('${entry.value} ${s.languageCode == 'ar' ? 'إجابات' : s.languageCode == 'fr' ? 'réponses' : 'answers'}', style: const TextStyle(fontSize: 10, color: mindLilac, fontWeight: FontWeight.w800)),
                ]),
              )),
              const Divider(color: Color(0xFF493B60), height: 17),
              Text(s.languageCode == 'ar' ? 'إجاباتك بالتفصيل' : s.languageCode == 'fr' ? 'TES RÉPONSES EN DÉTAIL' : 'YOUR ANSWERS, IN DETAIL', style: TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: isArabic ? 0 : .5)),
              const SizedBox(height: 10),
              ...List.generate(widget.answers.length, (index) {
                final localized = localizedQuestion(widget.quizQuestions[index], s.languageCode);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${index + 1}. ${localized.category}', style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text(localized.prompt, style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('✦ ${localized.options[widget.answers[index]]}', style: const TextStyle(color: Color(0xFFB9E8D4), fontSize: 11, height: 1.45)),
                  ]),
                );
              }),
              SizedBox(width: double.infinity, height: 48, child: OutlinedButton.icon(
                onPressed: _sharePersonalReport,
                icon: const Icon(Icons.ios_share_rounded, size: 17),
                label: Text(s.languageCode == 'ar' ? 'شارك تقريري الشخصي' : s.languageCode == 'fr' ? 'PARTAGER MON RAPPORT' : 'SHARE MY PERSONAL REPORT'),
                style: OutlinedButton.styleFrom(foregroundColor: mindLilac, side: const BorderSide(color: Color(0xFF66518D)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              )),
            ]),
          ),
        ],
        if(score==null)...[
          Text(s.t('invite'),style:TextStyle(fontSize:11,letterSpacing:isArabic?0:1,color:mindLilac,fontWeight:FontWeight.w900)),
          const SizedBox(height:10),
          Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:18),decoration:BoxDecoration(color:mindSurface,borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFF493B60))),child:SelectableText(_challengeCode,textAlign:TextAlign.center,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w900,letterSpacing:1.3,color:Colors.white))),
          const SizedBox(height:12),
          SizedBox(height:53,child:FilledButton.icon(onPressed:_copyChallenge,icon:Icon(_copied?Icons.check_rounded:Icons.copy_rounded),label:Text(_copied?s.t('copied'):s.t('copyCode')),style:FilledButton.styleFrom(backgroundColor:mindPurple,foregroundColor:const Color(0xFF160F25),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(17))))),
          const SizedBox(height:9),
          SizedBox(height:51,child:OutlinedButton.icon(onPressed:_shareChallenge,icon:const Icon(Icons.ios_share_rounded),label:Text(s.t('shareChallenge')),style:OutlinedButton.styleFrom(foregroundColor:mindLilac,side:const BorderSide(color:Color(0xFF66518D)),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))))),
          SizedBox(height:49,width:double.infinity,child:OutlinedButton.icon(
            onPressed: () => showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
              backgroundColor: mindSurfaceRaised,
              title: Text(s.t('qrTitle'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                  child: QrImageView(data: _challengeCode, version: QrVersions.auto, size: 220, backgroundColor: Colors.white)),
                const SizedBox(height: 12),
                SelectableText(_challengeCode, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: mindLilac, fontWeight: FontWeight.w800)),
              ]),
              actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(s.t('back')))],
            )),
            icon: const Icon(Icons.qr_code_2_rounded), label: Text(s.t('showQr')),
            style: OutlinedButton.styleFrom(foregroundColor: mindLilac, side: const BorderSide(color: Color(0xFF66518D)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          )),
          const SizedBox(height:12),
          Text(s.t('howTo'),textAlign:TextAlign.center,style:const TextStyle(color:mindMuted,fontSize:11,height:1.5)),
          if (LiveRoomClient.isConfigured) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 51,
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _createLiveRoom,
                icon: const Icon(Icons.wifi_tethering_rounded),
                label: Text(s.t('liveRoomCreate')),
                style: FilledButton.styleFrom(backgroundColor: mindGold, foregroundColor: const Color(0xFF211832), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 51,
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _createGroupChallenge,
              icon: const Icon(Icons.groups_2_rounded),
              label: Text(s.t('groupCreate')),
              style: OutlinedButton.styleFrom(
                foregroundColor: mindGold,
                side: const BorderSide(color: Color(0xFF8A7041)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ]else...[
          Text(s.t('where'),style:TextStyle(fontSize:11,letterSpacing:isArabic?0:1,color:mindLilac,fontWeight:FontWeight.w900)),
          const SizedBox(height:12),
          ...List.generate(widget.answers.length,(index){
            final matched=widget.answers[index]==other!.answers[index];
            final localized=localizedQuestion(widget.quizQuestions[index],s.languageCode);
            final myAnswer=localized.options[widget.answers[index]];
            final friendAnswer=localized.options[other.answers[index]];
            final statusColor=matched?const Color(0xFF83D9B7):mindGold;
            return Container(
              margin:const EdgeInsets.only(bottom:11),
              padding:const EdgeInsets.all(15),
              decoration:BoxDecoration(
                color:mindSurface,
                borderRadius:BorderRadius.circular(18),
                border:Border.all(color:matched?const Color(0xFF426B60):const Color(0xFF3B304D)),
              ),
              child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Row(children:[
                  Container(width:29,height:29,alignment:Alignment.center,decoration:BoxDecoration(color:matched?const Color(0xFF24463D):mindSurfaceRaised,borderRadius:BorderRadius.circular(9)),child:Text('${index+1}',style:TextStyle(color:matched?const Color(0xFF9CE2C8):mindLilac,fontWeight:FontWeight.w900,fontSize:10))),
                  const SizedBox(width:9),
                  Expanded(child:Text(localized.category,style:TextStyle(color:mindLilac,fontWeight:FontWeight.w900,fontSize:10,letterSpacing:isArabic?0:.5))),
                  Icon(matched?Icons.check_circle_rounded:Icons.bolt_rounded,color:statusColor,size:17),
                  const SizedBox(width:5),
                  Text(matched?s.t('match'):s.t('different'),style:TextStyle(color:statusColor,fontSize:9,fontWeight:FontWeight.w900,letterSpacing:isArabic?0:.3)),
                ]),
                const SizedBox(height:10),
                Text(localized.prompt,style:const TextStyle(color:Colors.white,fontSize:12,height:1.4,fontWeight:FontWeight.w700)),
                const SizedBox(height:10),
                if(matched)
                  Container(width:double.infinity,padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:const Color(0xFF1E3B34),borderRadius:BorderRadius.circular(12)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                    Text(s.t('youBoth'),style:TextStyle(color:const Color(0xFF9CE2C8),fontSize:9,fontWeight:FontWeight.w900,letterSpacing:isArabic?0:.4)),
                    const SizedBox(height:4),
                    Text(myAnswer,style:const TextStyle(color:Colors.white,fontSize:11,height:1.35,fontWeight:FontWeight.w700)),
                  ]))
                else
                  Container(width:double.infinity,padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:mindSurfaceRaised,borderRadius:BorderRadius.circular(12)),child:Column(children:[
                    Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
                      SizedBox(width:88,child:Text(s.t('you'),style:const TextStyle(color:mindLilac,fontSize:9,fontWeight:FontWeight.w900))),
                      Expanded(child:Text(myAnswer,style:const TextStyle(color:Colors.white,fontSize:11,height:1.45))),
                    ]),
                    const Padding(padding:EdgeInsets.symmetric(vertical:8),child:Divider(height:1,color:Color(0xFF493B60))),
                    Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
                      SizedBox(width:88,child:Text(s.t('friend'),style:const TextStyle(color:mindLilac,fontSize:8,fontWeight:FontWeight.w900))),
                      Expanded(child:Text(friendAnswer,style:const TextStyle(color:Colors.white,fontSize:10,height:1.35))),
                    ]),
                  ])),
              ]),
            );
          }),
          const SizedBox(height:8),
          SizedBox(height:53,child:OutlinedButton.icon(onPressed:()=>_shareResult(score),icon:const Icon(Icons.ios_share_rounded,size:18),label:Text(s.t('shareScore')),style:OutlinedButton.styleFrom(foregroundColor:mindLilac,side:const BorderSide(color:Color(0xFF66518D)),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))))),
          const SizedBox(height: 9),
          SizedBox(
            height: 51,
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _copyResponseCode,
              icon: const Icon(Icons.copy_rounded),
              label: Text(s.t('groupResponseCode')),
              style: OutlinedButton.styleFrom(
                foregroundColor: mindLilac,
                side: const BorderSide(color: Color(0xFF66518D)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 51,
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _shareResponseCode,
              icon: const Icon(Icons.ios_share_rounded),
              label: Text(s.t('groupResponseShare')),
              style: OutlinedButton.styleFrom(
                foregroundColor: mindLilac,
                side: const BorderSide(color: Color(0xFF66518D)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
        const SizedBox(height:18),
        TextButton(onPressed:()=>Navigator.of(context).popUntil((route)=>route.isFirst),child:Text(s.t('back'),style:const TextStyle(color:mindMuted,letterSpacing:1,fontSize:10,fontWeight:FontWeight.w900))),
      ])),
    );
  }
}
