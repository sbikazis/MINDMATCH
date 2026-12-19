import 'package:flutter/material.dart';

import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

/// Read-only review of a saved, versioned assessment report snapshot.
class AssessmentReportReviewScreen extends StatelessWidget {
  const AssessmentReportReviewScreen({
    super.key,
    required this.report,
  });

  final Map<String, Object?> report;

  String _copy(String en, String ar, String fr, String language) =>
      language == 'ar' ? ar : language == 'fr' ? fr : en;

  String _string(Object? value, [String fallback = '']) =>
      value is String ? value : fallback;

  double? _number(Object? value) =>
      value is num ? value.toDouble() : null;

  List<dynamic> _list(Object? value) =>
      value is List ? value : const [];

  Map<String, dynamic> _map(Object? value) {
    if (value is! Map) return const {};
    return {
      for (final entry in value.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
  }

  @override
  Widget build(BuildContext context) {
    final language = AppStrings.of(context).languageCode;
    final title = _string(report['assessmentTitle'], _copy('Assessment report', 'تقرير الاختبار', 'Rapport du questionnaire', language));
    final dimensions = _list(report['dimensions']).map(_map).toList(growable: false);
    final questions = _list(report['questionDefinitions']).map(_map).toList(growable: false);
    final answers = _list(report['answers']).map(_map).toList(growable: false);
    final answerById = {
      for (final answer in answers)
        _string(answer['questionId']): answer,
    };
    final score = _number(report['overallScore']);
    final date = DateTime.tryParse(_string(report['completedAt']));

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
        children: [
          if (score != null)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: mindSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: mindBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_copy('OVERALL RESULT', 'النتيجة العامة', 'RÉSULTAT GLOBAL', language),
                      style: TextStyle(color: mindMuted, fontSize: 10, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text('${score.round()}%',
                      style: const TextStyle(color: mindGold, fontSize: 30, fontWeight: FontWeight.w900)),
                  if (date != null)
                    Text(
                      '${date.toLocal().day.toString().padLeft(2, '0')}/${date.toLocal().month.toString().padLeft(2, '0')}/${date.toLocal().year}',
                      style: const TextStyle(color: mindMuted, fontSize: 10),
                    ),
                ],
              ),
            ),
          if (dimensions.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(_copy('DIMENSIONS', 'الأبعاد', 'DIMENSIONS', language),
                style: TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
            const SizedBox(height: 9),
            ...dimensions.map((dimension) {
              final value = (_number(dimension['score']) ?? 0).clamp(0, 100).toDouble();
              final label = _string(dimension['label'], _string(dimension['key']));
              return Container(
                margin: const EdgeInsets.only(bottom: 9),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: mindSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: mindBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(label,
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800))),
                      Text('${value.round()}%',
                          style: const TextStyle(color: mindGold, fontSize: 12, fontWeight: FontWeight.w900)),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: value / 100,
                        minHeight: 7,
                        backgroundColor: mindSurfaceRaised,
                        valueColor: const AlwaysStoppedAnimation<Color>(mindLilac),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          const SizedBox(height: 18),
          Text(_copy('ANSWER REVIEW', 'مراجعة الإجابات', 'RÉVISION DES RÉPONSES', language),
              style: TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 9),
          ...questions.asMap().entries.map((entry) {
            final question = entry.value;
            final id = _string(question['id']);
            final answer = answerById[id];
            final prompt = _string(question['prompt'], id);
            final options = _list(question['options']).map((item) => item.toString()).toList(growable: false);
            final selected = _list(answer?['selectedOptions'])
                .whereType<num>()
                .map((item) => item.toInt())
                .where((index) => index >= 0 && index < options.length)
                .map((index) => options[index])
                .toList(growable: false);
            final scale = answer?['scaleValue'];
            final text = _string(answer?['text']);
            final response = selected.isNotEmpty
                ? selected.join(' · ')
                : scale is num
                    ? scale.toString()
                    : text.isNotEmpty
                        ? text
                        : _copy('No response saved', 'لم تُحفظ إجابة', 'Aucune réponse enregistrée', language);
            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: mindSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: mindBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${entry.key + 1}. $prompt',
                      style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.45, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(response,
                      style: const TextStyle(color: mindGold, fontSize: 11, height: 1.45)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
