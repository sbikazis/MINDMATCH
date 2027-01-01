import 'package:flutter/material.dart';

import 'package:mindmatch/shared/l10n/app_strings.dart';
import 'package:mindmatch/core/assessment/assessment_record.dart';
import 'package:mindmatch/core/assessment/local_assessment_repository.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/step05_assessment_catalog.dart';
import 'package:mindmatch/features/results/presentation/pages/personality_result_screen.dart';
import 'package:mindmatch/features/results/presentation/pages/step05_result_screen.dart';
import 'package:mindmatch/features/results/presentation/pages/friendship_result_screen.dart';
import 'package:mindmatch/features/challenges/data/challenge_codec.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/history/presentation/assessment_report_review_screen.dart';
import 'package:mindmatch/features/results/presentation/pages/result_screen.dart';
import 'package:mindmatch/features/groups/presentation/pages/group_challenges_screen.dart';
import 'package:mindmatch/features/history/presentation/pages/weekly_wrapped_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: strings.languageCode == 'ar' ? 'ملخص الأسبوع' : strings.languageCode == 'fr' ? 'Récap de la semaine' : 'Weekly Wrapped',
            icon: const Icon(Icons.auto_awesome_motion_rounded, color: mindLilac),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const WeeklyWrappedScreen(),
            )),
          ),
          IconButton(
            tooltip: strings.t('groupChallengesTitle'),
            icon: const Icon(Icons.groups_2_rounded),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const GroupChallengesScreen(),
            )),
          ),
          IconButton(
            tooltip: strings.t('historyClear'),
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  backgroundColor: mindSurfaceRaised,
                  title: Text(strings.t('historyClear')),
                  content: Text(strings.t('historyClearConfirm')),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: Text(strings.t('cancel')),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: Text(strings.t('historyClear')),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                await MindMatchHistory.instance.clear();
                await LocalAssessmentRepository.instance.clear();
              }
            },
          ),
        ],
        title: Text(
          strings.t('historyTitle'),
          style: const TextStyle(fontSize: 15, letterSpacing: .6, fontWeight: FontWeight.w900),
        ),
      ),
      body: Column(
        children: [
          const _AssessmentRecordsSection(),
          Expanded(
            child: ValueListenableBuilder<List<QuizHistoryEntry>>(
        valueListenable: MindMatchHistory.instance.entries,
        builder: (context, entries, _) {
          if (entries.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_stories_rounded, color: mindLilac, size: 42),
                    const SizedBox(height: 16),
                    Text(strings.t('historyEmpty'), textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
                    const SizedBox(height: 8),
                    Text(strings.t('historySubtitle'), textAlign: TextAlign.center,
                        style: const TextStyle(color: mindMuted, height: 1.5, fontSize: 12)),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final entry = entries[index];
              final score = entry.matchPercent?.toDouble() ?? entry.overallScore;
              final date = entry.completedAt;
              final dateLabel = '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
              final timeLabel = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
              return Material(
                color: mindSurface,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    final savedReport = entry.assessmentReport;
                    final rawDefinitions = savedReport?['questionDefinitions'];
                    final hasExtendedQuestion = rawDefinitions is List &&
                        rawDefinitions.any((item) =>
                            item is Map && item['type'] != 'singleChoice');
                    if (savedReport != null && (entry.answers.isEmpty || hasExtendedQuestion)) {
                      Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => AssessmentReportReviewScreen(report: savedReport),
                      ));
                      return;
                    }
                    if (const {
                      'emotional_intelligence',
                      'professional_interests',
                      'philosophy',
                    }.contains(entry.assessmentId)) {
                      final catalog = [
                        ...emotionalIntelligenceQuestions,
                        ...professionalInterestsQuestions,
                        ...philosophyQuestions,
                      ];
                      final step05Questions = <QuizQuestion>[];
                      for (final id in entry.questionIds) {
                        final matches = catalog.where((question) => question.id == id);
                        if (matches.isEmpty) return;
                        step05Questions.add(matches.first);
                      }
                      Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => Step05ResultScreen(
                          assessmentId: entry.assessmentId!,
                          answers: entry.answers,
                          questions: step05Questions,
                        ),
                      ));
                      return;
                    }
                    final isPersonalityLab = entry.questionIds.isNotEmpty &&
                        entry.questionIds.every((id) => personalityLabQuestions.any((question) => question.id == id));
                    if (isPersonalityLab) {
                      final firstId = entry.questionIds.first;
                      final assessmentId = entry.assessmentId ??
                          (firstId.startsWith('p_') ? 'personality' :
                           firstId.startsWith('t_') ? 'thinking' :
                           firstId.startsWith('e_') ? 'emotional' :
                           firstId.startsWith('l_') ? 'logic' : 'creative');
                      final labQuestions = entry.questionIds.map((id) => personalityLabQuestions.firstWhere((question) => question.id == id)).toList(growable: false);
                      Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => PersonalityResultScreen(
                          assessmentId: assessmentId,
                          answers: entry.answers,
                          questions: labQuestions,
                          saveToHistory: false,
                        ),
                      ));
                      return;
                    }
                    final questions = <QuizQuestion>[];
                    for (final id in entry.questionIds) {
                      final matches = mindMatchQuestions.where((question) => question.id == id);
                      if (matches.isEmpty) return;
                      questions.add(matches.first);
                    }
                    final friendAnswers = entry.friendAnswers;
                    if (entry.assessmentId == 'deep_friendship' ||
                        entry.questionIds.every((id) => id.startsWith('df_'))) {
                      Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => FriendshipResultScreen(
                          answers: entry.answers,
                          questions: questions,
                          incomingChallenge: friendAnswers == null
                              ? null
                              : ChallengeData(answers: friendAnswers, questionIds: entry.questionIds),
                          saveToHistory: false,
                        ),
                      ));
                      return;
                    }
                    Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => ResultScreen(
                        answers: entry.answers,
                        quizQuestions: questions,
                        saveToHistory: false,
                        incomingChallenge: friendAnswers == null
                            ? null
                            : ChallengeData(answers: friendAnswers, questionIds: entry.questionIds),
                      ),
                    ));
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      children: [
                        Container(
                          width: 43,
                          height: 43,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: mindSurfaceRaised,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            score == null ? Icons.send_rounded : Icons.compare_arrows_rounded,
                            color: mindLilac,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.assessmentTitle ?? (score == null ? strings.t('historySolo') : strings.t('historyMatched')),
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${entry.questionIds.length} ${strings.t('questionsShort')}  ·  $dateLabel  ·  $timeLabel',
                                style: const TextStyle(color: mindMuted, fontSize: 10),
                              ),
                              if (entry.dimensionScores.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                ...entry.dimensionScores.entries.take(3).map((dimension) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(children: [
                                    SizedBox(width: 82, child: Text(dimension.key.replaceAll('_', ' '),
                                      maxLines: 1, overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: mindMuted, fontSize: 9))),
                                    Expanded(child: ClipRRect(
                                      borderRadius: BorderRadius.circular(5),
                                      child: LinearProgressIndicator(
                                        value: (dimension.value / 100).clamp(0, 1).toDouble(),
                                        minHeight: 5,
                                        backgroundColor: mindSurfaceRaised,
                                        valueColor: const AlwaysStoppedAnimation<Color>(mindLilac),
                                      ),
                                    )),
                                  ]),
                                )),
                              ],
                            ],
                          ),
                        ),
                        if (score != null)
                          Text('${score.round()}%', style: const TextStyle(color: mindGold, fontSize: 20, fontWeight: FontWeight.w900))
                        else
                          const Icon(Icons.chevron_right_rounded, color: mindMuted),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
            ),
          ),
        ],
      ),
    );
  }
}

class _AssessmentRecordsSection extends StatelessWidget {
  const _AssessmentRecordsSection();

  String _name(String id, String language) {
    const names = <String, List<String>>{
      'personality': ['Personality Lab', 'مختبر الشخصية', 'Laboratoire de personnalité'],
      'emotional_intelligence': ['Emotional Intelligence', 'الذكاء العاطفي', 'Intelligence émotionnelle'],
      'career': ['Career Inclinations', 'الميول المهنية', 'Intérêts professionnels'],
      'philosophy': ['Philosophical Type', 'النمط الفلسفي', 'Profil philosophique'],
      'mind_compatibility': ['Mind Compatibility', 'توافق العقول', 'Compatibilité mentale'],
    };
    final values = names[id] ?? [id.replaceAll('_', ' '), id.replaceAll('_', ' '), id.replaceAll('_', ' ')];
    return values[language == 'ar' ? 1 : language == 'fr' ? 2 : 0];
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final title = language == 'ar' ? 'نتائج الاختبارات الأخرى' : language == 'fr' ? 'Autres évaluations' : 'Other assessment results';
    return FutureBuilder<List<AssessmentRecord>>(
      future: LocalAssessmentRepository.instance.load(),
      builder: (context, snapshot) {
        final records = snapshot.data ?? const <AssessmentRecord>[];
        if (records.isEmpty) return const SizedBox.shrink();
        return Container(
          constraints: const BoxConstraints(maxHeight: 230),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(title, style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900)),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: records.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final record = records[index];
                  final date = record.completedAt;
                  final dateLabel = '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(13), border: Border.all(color: mindBorder)),
                    child: Row(children: [
                      const Icon(Icons.analytics_outlined, color: mindLilac, size: 19),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_name(record.assessmentId, language), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 3),
                        Text('${record.answers.length} ${language == 'ar' ? 'سؤالاً' : language == 'fr' ? 'questions' : 'questions'} · $dateLabel', style: const TextStyle(color: mindMuted, fontSize: 9)),
                      ])),
                      const Icon(Icons.verified_outlined, color: mindSuccess, size: 17),
                    ]),
                  );
                },
              ),
            ),
          ]),
        );
      },
    );
  }
}
