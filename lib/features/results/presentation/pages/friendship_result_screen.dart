import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/assessment/domain/assessment_engine.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/challenges/data/challenge_codec.dart';
import 'package:mindmatch/core/assessment/assessment_record.dart';
import 'package:mindmatch/core/assessment/local_assessment_repository.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

/// A reflective friendship report. It describes answers and differences;
/// it never presents a clinical diagnosis or a scientifically validated score.
class FriendshipResultScreen extends StatefulWidget {
  const FriendshipResultScreen({
    super.key,
    required this.answers,
    required this.questions,
    this.incomingChallenge,
    this.saveToHistory = true,
  });

  final List<int> answers;
  final List<QuizQuestion> questions;
  final ChallengeData? incomingChallenge;
  final bool saveToHistory;

  @override
  State<FriendshipResultScreen> createState() => _FriendshipResultScreenState();
}

class _FriendshipResultScreenState extends State<FriendshipResultScreen> {
  bool _copied = false;
  int? _predictedMatches;
  bool _guessSubmitted = false;

  @override
  void initState() {
    super.initState();
    final otherAnswers = widget.incomingChallenge?.answers;
    final report = otherAnswers == null
        ? AssessmentEngine.evaluateLegacyChoices(
            assessmentId: 'deep_friendship',
            title: 'Deep Friendship',
            questions: widget.questions,
            answers: widget.answers,
          )
        : AssessmentEngine.evaluateCompatibility(
            assessmentId: 'deep_friendship',
            title: 'Deep Friendship',
            questions: widget.questions,
            answers: widget.answers,
            otherAnswers: otherAnswers,
          );
    if (widget.saveToHistory) unawaited(MindMatchHistory.instance.record(
      answers: widget.answers,
      questionIds: widget.questions.map((question) => question.id).toList(growable: false),
      friendAnswers: otherAnswers,
      assessmentId: report.assessmentId,
      assessmentTitle: report.assessmentTitle,
      overallScore: report.overallScore,
      dimensionScores: {
        for (final dimension in report.dimensions)
          dimension.key: dimension.score,
      },
      assessmentReport: report.toJson(),
    ));
  }

  @override
  void initState() {
    super.initState();
    final questionIds = widget.questions
        .map((question) => question.id)
        .toList(growable: false);
    unawaited(MindMatchHistory.instance.record(
      answers: widget.answers,
      questionIds: questionIds,
      friendAnswers: widget.incomingChallenge?.answers,
    ));
    final completedAt = DateTime.now();
    unawaited(LocalAssessmentRepository.instance.save(AssessmentRecord(
      id: 'result:${completedAt.microsecondsSinceEpoch}',
      assessmentId: 'deep_friendship',
      completedAt: completedAt,
      questionIds: questionIds,
      answers: widget.answers,
      reportData: const {'reportType': 'friendship-reflection'},
    )));
  }

  String _t(String en, String ar, String fr, [String? language]) {
    final code = language ?? AppStrings.of(context).languageCode;
    return code == 'ar' ? ar : code == 'fr' ? fr : en;
  }

  String get _code => ChallengeCodec.encode(
        widget.answers,
        questionIds: widget.questions.map((question) => question.id).toList(growable: false),
      );

  int get _matches => widget.incomingChallenge == null
      ? 0
      : List<int>.generate(widget.answers.length, (index) => index)
          .where((index) => widget.answers[index] == widget.incomingChallenge!.answers[index])
          .length;

  Map<String, List<int>> _groups(String language) {
    final groups = <String, List<int>>{};
    for (var index = 0; index < widget.questions.length; index++) {
      final category = localizedQuestion(widget.questions[index], language).category;
      groups.putIfAbsent(category, () => <int>[]).add(index);
    }
    return groups;
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: _code));
    if (!mounted) return;
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_t('Challenge code copied', 'تم نسخ رمز التحدي', 'Code du défi copié', AppStrings.of(context).languageCode)),
    ));
  }

  Future<void> _shareInvite() async {
    final language = AppStrings.of(context).languageCode;
    final message = _t(
      'I completed the MINDMATCH Deep Friendship reflection. Answer the same 14 questions so we can compare perspectives.\n\nCode: $_code',
      'أنهيت اختبار الصداقة العميقة في MINDMATCH. أجب عن الأسئلة الأربعة عشر نفسها لنقارن وجهات نظرنا.\n\nالرمز: $_code',
      'J’ai terminé le questionnaire Amitié profonde de MINDMATCH. Réponds aux 14 mêmes questions pour comparer nos perspectives.\n\nCode : $_code',
      language,
    );
    await Share.share(message, subject: 'MINDMATCH · Deep Friendship');
  }

  Future<void> _sharePairSummary() async {
    final language = AppStrings.of(context).languageCode;
    final total = widget.answers.length;
    final message = _t(
      'MINDMATCH — Deep Friendship\n${_matches} of $total answers aligned.\nWe explored values, honesty, boundaries, conflict repair and future outlook. Differences are conversation starters, not a verdict on the friendship.',
      'MINDMATCH — الصداقة العميقة\nتطابقت اختياراتنا في $_matches من أصل $total سؤالاً.\nتأملنا القيم والصدق والحدود وإصلاح الخلافات والرؤية المستقبلية. الاختلافات بداية لحوار، وليست حكماً على الصداقة.',
      'MINDMATCH — Amitié profonde\n$_matches réponses sur $total étaient identiques.\nNous avons exploré les valeurs, l’honnêteté, les limites, la réparation des conflits et la vision de l’avenir. Les différences ouvrent le dialogue, elles ne jugent pas l’amitié.',
      language,
    );
    await Share.share(message, subject: 'MINDMATCH · Deep Friendship');
  }

  Widget _profileSummaryPanel({
    required String heading,
    required List<int> answers,
    required String language,
  }) {
    String answerFor(String id) {
      final index = widget.questions.indexWhere((question) => question.id == id);
      if (index < 0 || index >= answers.length) return '';
      final localized = localizedQuestion(widget.questions[index], language);
      return localized.options[answers[index]];
    }

    final sections = <(String, String)>[
      (
        _t('Meaning & values', 'المعنى والقيم', 'Sens et valeurs', language),
        _t('Your starting point: {a}. Your view of personal growth: {b}.', 'نقطة انطلاقك: {a}. ونظرتك إلى تطور الإنسان: {b}.', 'Ton point de départ : {a}. Ta vision de l’évolution personnelle : {b}.', language)
            .replaceAll('{a}', answerFor('df_meaning'))
            .replaceAll('{b}', answerFor('df_identity')),
      ),
      (
        _t('Honesty & trust', 'الصدق والثقة', 'Honnêteté et confiance', language),
        _t('You approach honesty with: {a}. Your privacy boundary is: {b}. Loyalty means: {c}.', 'تتعامل مع الصراحة عبر: {a}. وحدود الخصوصية لديك: {b}. والوفاء يعني: {c}.', 'Ta façon d’être honnête : {a}. Ta limite de confidentialité : {b}. Pour toi, la loyauté signifie : {c}.', language)
            .replaceAll('{a}', answerFor('df_truth'))
            .replaceAll('{b}', answerFor('df_privacy'))
            .replaceAll('{c}', answerFor('df_loyalty')),
      ),
      (
        _t('Conflict & repair', 'الخلاف والإصلاح', 'Désaccord et réparation', language),
        _t('When tension appears, you prefer: {a}. A meaningful apology includes: {b}.', 'عند حدوث خلاف، تفضّل: {a}. والاعتذار ذو المعنى بالنسبة إليك يتضمن: {b}.', 'Quand un désaccord survient, tu préfères : {a}. Des excuses sincères incluent : {b}.', language)
            .replaceAll('{a}', answerFor('df_conflict'))
            .replaceAll('{b}', answerFor('df_apology')),
      ),
      (
        _t('Care & boundaries', 'الرعاية والحدود', 'Attention et limites', language),
        _t('You would handle expectations by: {a}. When someone struggles, your first response is: {b}.', 'تتعامل مع التوقعات عبر: {a}. وعندما يمر شخص بصعوبة، تكون استجابتك الأولى: {b}.', 'Tu gérerais les attentes ainsi : {a}. Face à une difficulté, ton premier réflexe est : {b}.', language)
            .replaceAll('{a}', answerFor('df_boundary'))
            .replaceAll('{b}', answerFor('df_support')),
      ),
      (
        _t('Principles & future', 'المبادئ والمستقبل', 'Principes et avenir', language),
        _t('In a moral dilemma, you consider: {a}. You hope friendship will: {b}.', 'في المعضلات الأخلاقية، تراعي: {a}. وتأمل أن تحقق الصداقة: {b}.', 'Face à un dilemme, tu considères : {a}. Tu espères que l’amitié permettra de : {b}.', language)
            .replaceAll('{a}', answerFor('df_moral'))
            .replaceAll('{b}', answerFor('df_future')),
      ),
    ];

    return _panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(heading, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        ...sections.map((section) => Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(section.$1, style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Text(section.$2, style: const TextStyle(color: Colors.white, fontSize: 11, height: 1.55)),
          ]),
        )),
        Text(
          _t('This profile reflects the choices made in this round; it is not a fixed label.', 'يعكس هذا الملف اختيارات هذه الجولة، وليس تصنيفاً ثابتاً للشخص.', 'Ce profil reflète les choix de cette partie, pas une étiquette définitive.'),
          style: const TextStyle(color: mindMuted, fontSize: 9, height: 1.45),
        ),
      ]),
    );
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: Text(title, style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .5)),
      );

  Widget _panel({required Widget child}) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: mindSurface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0xFF493B60)),
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final language = s.languageCode;
    final other = widget.incomingChallenge;
    final groups = _groups(language);
    final total = widget.questions.length;
    final different = total - _matches;
    final firstDifferentIndex = other == null
        ? -1
        : List<int>.generate(total, (index) => index).firstWhere(
            (index) => widget.answers[index] != other.answers[index],
            orElse: () => -1,
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(_t('DEEP FRIENDSHIP REPORT', 'تقرير الصداقة العميقة', 'RAPPORT D’AMITIÉ', language),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
            tooltip: _t('Close', 'إغلاق', 'Fermer', language),
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
          children: [
            _panel(
              child: Column(
                children: [
                  const Icon(Icons.diversity_3_rounded, color: mindGold, size: 30),
                  const SizedBox(height: 10),
                  Text(
                    other == null
                        ? _t('A closer look at your perspective', 'قراءة أعمق لوجهة نظرك', 'Un regard plus profond sur ta perspective', language)
                        : !_guessSubmitted
                            ? _t('Before the reveal, make your prediction.', 'قبل الكشف، توقّع النتيجة.', 'Avant la révélation, fais ta prédiction.', language)
                            : _t('Two perspectives. One honest conversation.', 'وجهتا نظر وحوار صادق واحد', 'Deux perspectives. Un dialogue sincère.', language),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, height: 1.3),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    other == null
                        ? _t('Your answers are a starting point for understanding what you value in friendship.', 'إجاباتك نقطة بداية لفهم ما تقدّره في الصداقة.', 'Tes réponses ouvrent une réflexion sur ce qui compte dans une amitié.', language)
                        : !_guessSubmitted
                            ? _t('How many of the $total answers do you think will match? Your prediction will not change the actual match score.', 'كم إجابة تتوقع أن تتطابق من أصل $total؟ توقّعك لن يغيّر نتيجة التطابق الفعلية.', 'Combien de réponses sur $total penses-tu être identiques ? Ta prédiction ne changera pas le score réel.')
                            : _t('$_matches of $total answers were the same. $different opened a different perspective.', 'تطابقت اختياراتكما في $_matches من أصل $total سؤالاً، واختلفتما في $different أسئلة فتحت زاوية أخرى للنقاش.', '$_matches réponses sur $total étaient identiques. $different révèlent une autre perspective.', language),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.6),
                  ),
                  if (other != null && _guessSubmitted) ...[
                    const SizedBox(height: 17),
                    Row(children: [
                      Expanded(child: _stat('$_matches', _t('Shared answers', 'اختيارات متشابهة', 'Réponses communes', language))),
                      const SizedBox(width: 9),
                      Expanded(child: _stat('$different', _t('Different views', 'وجهات مختلفة', 'Points de vue différents', language))),
                    ]),
                  ],
                ],
              ),
            ),
            if (other != null && !_guessSubmitted)
              _panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    _t('GUESS BEFORE REVEAL', 'توقّع قبل الكشف', 'DEVINE AVANT LA RÉVÉLATION', language),
                    style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    _t('How many answers do you think you and your friend matched?', 'كم إجابة تتوقع أن تكون متطابقة بينك وبين صديقك؟', 'Combien de réponses penses-tu avoir en commun avec ton ami ?', language),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  Slider(
                    value: (_predictedMatches ?? (total / 2).round()).toDouble(),
                    min: 0,
                    max: total.toDouble(),
                    divisions: total,
                    label: _predictedMatches == null ? null : '$_predictedMatches/$total',
                    onChanged: (value) => setState(() => _predictedMatches = value.round()),
                  ),
                  Align(
                    alignment: AlignmentDirectional.center,
                    child: Text(
                      _predictedMatches == null
                          ? _t('Move the slider to make your prediction', 'حرّك المؤشر لتسجيل توقّعك', 'Déplace le curseur pour faire ta prédiction', language)
                          : _t('Your prediction: $_predictedMatches of $total', 'توقّعك: $_predictedMatches من $total', 'Ta prédiction : $_predictedMatches sur $total', language),
                      style: const TextStyle(color: mindLilac, fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: _predictedMatches == null ? null : () => setState(() => _guessSubmitted = true),
                      icon: const Icon(Icons.visibility_rounded),
                      label: Text(_t('REVEAL THE MATCH', 'اكشف نتيجة التطابق', 'RÉVÉLER LE MATCH', language)),
                    ),
                  ),
                ]),
              ),
            if (other != null && _guessSubmitted && _predictedMatches != null)
              _panel(
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.insights_rounded, color: mindGold, size: 21),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _predictedMatches == _matches
                          ? _t('Exact prediction! You guessed the number of shared answers correctly. Your match score remains $_matches/$total.', 'توقّع دقيق! خمّنت عدد الإجابات المتطابقة بشكل صحيح. نتيجة التطابق الفعلية هي $_matches/$total.', 'Prédiction exacte ! Tu as deviné le nombre de réponses communes. Le score réel reste $_matches/$total.')
                          : _t('You predicted $_predictedMatches shared answers; the actual result is $_matches/$total (off by ${(_predictedMatches! - _matches).abs()}). Prediction accuracy is separate from the match score.', 'توقّعت $_predictedMatches إجابة متطابقة؛ والنتيجة الفعلية $_matches/$total (الفارق ${(_predictedMatches! - _matches).abs()}). دقة التوقّع منفصلة عن نتيجة التطابق.', 'Tu avais prévu $_predictedMatches réponses communes ; le résultat réel est $_matches/$total (écart de ${(_predictedMatches! - _matches).abs()}). La précision de ta prédiction est distincte du score du match.'),
                      style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.55),
                    ),
                  ),
                ]),
              ),
            if (other != null && _guessSubmitted && firstDifferentIndex >= 0)
              _panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    _t('A DIFFERENT PERSPECTIVE', 'وجهة نظر مختلفة', 'UNE AUTRE PERSPECTIVE', language),
                    style: const TextStyle(color: mindCyan, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    localizedQuestion(widget.questions[firstDifferentIndex], language).prompt,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, height: 1.45),
                  ),
                  const SizedBox(height: 10),
                  _answerLine(
                    _t('You', 'أنت', 'Toi', language),
                    localizedQuestion(widget.questions[firstDifferentIndex], language).options[widget.answers[firstDifferentIndex]],
                  ),
                  _answerLine(
                    _t('Friend', 'صديقك', 'Ami', language),
                    localizedQuestion(widget.questions[firstDifferentIndex], language).options[other.answers[firstDifferentIndex]],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _t('A useful question to explore together—not a disagreement to win.', 'سؤال مفيد لاستكشاف وجهتي نظركما، وليس خلافاً يجب أن ينتصر فيه أحد.', 'Une question à explorer ensemble, pas un désaccord à gagner.'),
                    style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.45),
                  ),
                ]),
              ),
            if (other != null && _guessSubmitted && firstDifferentIndex < 0)
              _panel(
                child: Row(children: [
                  const Icon(Icons.auto_awesome_rounded, color: mindSuccess),
                  const SizedBox(width: 10),
                  Expanded(child: Text(
                    _t('All answers aligned in this round. You can still explore why each choice mattered to you.', 'تطابقت جميع الإجابات في هذه الجولة. لا يزال بإمكانكما استكشاف سبب أهمية كل اختيار لكل منكما.', 'Toutes les réponses concordent dans cette partie. Vous pouvez tout de même explorer ce qui rend chaque choix important.'),
                    style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5),
                  )),
                ]),
              ),
            _sectionTitle(_t('YOUR INDIVIDUAL REFLECTION', 'قراءتك الشخصية', 'TA RÉFLEXION PERSONNELLE')),
            _profileSummaryPanel(
              heading: _t('Your friendship profile', 'ملفك في الصداقة', 'Ton profil en amitié', language),
              answers: widget.answers,
              language: language,
            ),
            if (other != null && _guessSubmitted) _profileSummaryPanel(
              heading: _t('Your friend’s profile', 'ملف صديقك في الصداقة', 'Le profil de ton ami', language),
              answers: other.answers,
              language: language,
            ),
            _panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  _t('What your answers bring into focus', 'ما الذي تبرزه إجاباتك', 'Ce que tes réponses mettent en lumière', language),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 7),
                Text(
                  _t('Read each theme as a preference you expressed in this quiz, not as a fixed personality label.', 'اقرأ كل محور بوصفه تفضيلاً عبّرت عنه في هذا الاختبار، لا صفة ثابتة تحكم شخصيتك.', 'Chaque thème reflète une préférence exprimée ici, pas une étiquette définitive.', language),
                  style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5),
                ),
                const SizedBox(height: 13),
                ...groups.entries.map((entry) {
                  final answers = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 13),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(entry.key, style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6),
                      ...answers.map((index) {
                        final question = localizedQuestion(widget.questions[index], language);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(question.prompt, style: const TextStyle(color: Colors.white, fontSize: 11, height: 1.45, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 3),
                            Text('• ${question.options[widget.answers[index]]}', style: const TextStyle(color: Color(0xFFB9E8D4), fontSize: 11, height: 1.45)),
                          ]),
                        );
                      }),
                    ]),
                  );
                }),
              ]),
            ),
            if (other != null && _guessSubmitted) ...[
              _sectionTitle(_t('HOW YOUR PERSPECTIVES MEET', 'كيف تلتقي وجهتا نظركما', 'COMMENT VOS PERSPECTIVES SE RENCONTRENT')),
              ...groups.entries.map((entry) {
                final indices = entry.value;
                final same = indices.where((index) => widget.answers[index] == other.answers[index]).length;
                return _panel(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(entry.key, style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    Text(
                      _t('$same of ${indices.length} answers aligned in this theme.', 'تطابقت اختياراتكما في $same من أصل ${indices.length} ضمن هذا المحور.', '$same réponses sur ${indices.length} concordent dans ce thème.', language),
                      style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 9),
                    ...indices.map((index) {
                      final question = localizedQuestion(widget.questions[index], language);
                      final matched = widget.answers[index] == other.answers[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(question.prompt, style: const TextStyle(color: Colors.white, fontSize: 11, height: 1.45, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 5),
                          _answerLine(_t('You', 'أنت', 'Toi', language), question.options[widget.answers[index]]),
                          _answerLine(_t('Friend', 'صديقك', 'Ami', language), question.options[other.answers[index]]),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Text(
                              matched ? _t('Shared view', 'وجهة نظر مشتركة', 'Point de vue partagé') : _t('Different perspective', 'وجهة نظر مختلفة', 'Perspective différente'),
                              style: TextStyle(color: matched ? const Color(0xFF83D9B7) : mindGold, fontSize: 9, fontWeight: FontWeight.w900),
                            ),
                          ),
                        ]),
                      );
                    }),
                  ]),
                );
              }),
              _panel(
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.forum_rounded, color: mindGold, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(
                    _t('Conversation idea: choose one question where you answered differently. Ask what experience or value led each of you to that choice. Listen to understand before trying to persuade.', 'فكرة للحوار: اختارا سؤالاً اختلفتما فيه، واسأل كل منكما الآخر عن التجربة أو القيمة التي قادته إلى اختياره. استمعا للفهم قبل محاولة الإقناع.', 'Idée de discussion : choisissez une question où vos réponses diffèrent. Demandez-vous quelle expérience ou valeur a guidé ce choix. Écoutez pour comprendre avant de convaincre.', language),
                    style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.6),
                  )),
                ]),
              ),
              SizedBox(height: 51, child: OutlinedButton.icon(
                onPressed: _sharePairSummary,
                icon: const Icon(Icons.ios_share_rounded),
                label: Text(_t('SHARE OUR REFLECTION', 'شارك ملخصنا', 'PARTAGER NOTRE RÉFLEXION', language)),
              )),
            ] else if (other == null) ...[
              _sectionTitle(_t('INVITE YOUR FRIEND', 'ادعُ صديقك', 'INVITE TON AMI')),
              _panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_t('Let your friend answer the same 14 questions', 'دع صديقك يجيب عن الأسئلة الأربعة عشر نفسها', 'Invite ton ami à répondre aux 14 mêmes questions', language),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 7),
                  Text(_t('Their answers stay separate until they enter your challenge code on their device.', 'تبقى إجاباته منفصلة حتى يدخل رمز التحدي على جهازه.', 'Ses réponses restent séparées jusqu’à ce qu’il saisisse ton code sur son appareil.', language),
                      style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5)),
                  const SizedBox(height: 13),
                  SelectableText(_code, textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                  const SizedBox(height: 12),
                  SizedBox(width: double.infinity, height: 48, child: FilledButton.icon(
                    onPressed: _copyCode,
                    icon: Icon(_copied ? Icons.check_rounded : Icons.copy_rounded),
                    label: Text(_copied ? _t('COPIED', 'تم النسخ', 'COPIÉ') : _t('COPY CHALLENGE CODE', 'انسخ رمز التحدي', 'COPIER LE CODE')),
                  )),
                  const SizedBox(height: 8),
                  SizedBox(width: double.infinity, height: 48, child: OutlinedButton.icon(
                    onPressed: _shareInvite,
                    icon: const Icon(Icons.share_rounded),
                    label: Text(_t('SHARE INVITATION', 'شارك الدعوة', 'PARTAGER L’INVITATION')),
                  )),
                ]),
              ),
            ],
            _panel(
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.info_outline_rounded, color: mindGold, size: 18),
                const SizedBox(width: 9),
                Expanded(child: Text(
                  _t('This is a reflective conversation tool, not a psychological test, diagnosis, or professional mental-health service. Similarity is not a measure of friendship quality.', 'هذه أداة للتأمل والحوار، وليست اختباراً نفسياً معتمداً أو تشخيصاً أو خدمة علاجية. تشابه الإجابات لا يقيس جودة الصداقة.', 'Cet outil sert à réfléchir et dialoguer. Ce n’est ni un test psychologique validé, ni un diagnostic, ni un service de santé mentale. La similarité ne mesure pas la qualité d’une amitié.', language),
                  style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.55),
                )),
              ]),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              child: Text(_t('BACK TO MINDMATCH', 'العودة إلى MINDMATCH', 'RETOUR À MINDMATCH')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String value, String label) => Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(color: mindSurfaceRaised, borderRadius: BorderRadius.circular(13)),
        child: Column(children: [
          Text(value, style: const TextStyle(color: mindGold, fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(color: mindMuted, fontSize: 9, fontWeight: FontWeight.w800)),
        ]),
      );

  Widget _answerLine(String label, String answer) => Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 54, child: Text(label, style: const TextStyle(color: mindLilac, fontSize: 9, fontWeight: FontWeight.w900))),
          Expanded(child: Text(answer, style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.4))),
        ]),
      );
}
