import 'package:flutter/material.dart';

import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/assessment/domain/assessment_engine.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/history/presentation/assessment_report_review_screen.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

/// Reusable runner for every supported assessment question type.
class AssessmentRunnerScreen extends StatefulWidget {
  const AssessmentRunnerScreen({
    super.key,
    required this.definition,
  });

  final AssessmentDefinition definition;

  @override
  State<AssessmentRunnerScreen> createState() => _AssessmentRunnerScreenState();
}

class _AssessmentRunnerScreenState extends State<AssessmentRunnerScreen> {
  final Map<String, AssessmentAnswer> _answers = {};
  int _currentIndex = 0;
  bool _saving = false;

  AssessmentQuestionDefinition get _current =>
      widget.definition.questions[_currentIndex];

  AssessmentAnswer? get _currentAnswer => _answers[_current.id];

  String _copy(String en, String ar, String fr) {
    final language = AppStrings.of(context).languageCode;
    return language == 'ar' ? ar : language == 'fr' ? fr : en;
  }

  bool get _currentIsAnswered {
    final answer = _currentAnswer;
    if (answer == null) return false;
    switch (_current.type) {
      case AssessmentQuestionType.singleChoice:
      case AssessmentQuestionType.multipleChoice:
        return answer.selectedOptions.isNotEmpty;
      case AssessmentQuestionType.ratingScale:
        return answer.scaleValue != null;
      case AssessmentQuestionType.freeText:
        return answer.text?.trim().isNotEmpty ?? false;
    }
  }

  void _setAnswer(AssessmentAnswer answer) {
    setState(() => _answers[answer.questionId] = answer);
  }

  void _next() {
    if (_current.required && !_currentIsAnswered) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_copy('Please answer this question first.', 'أجب عن هذا السؤال أولاً.', 'Réponds d’abord à cette question.')),
      ));
      return;
    }
    if (_currentIndex < widget.definition.questions.length - 1) {
      setState(() => _currentIndex++);
      return;
    }
    _complete();
  }

  Future<void> _complete() async {
    if (_saving) return;
    final answers = List<AssessmentAnswer>.unmodifiable(_answers.values);
    final errors = AssessmentEngine.validate(widget.definition, answers);
    if (errors.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errors.first)));
      return;
    }
    setState(() => _saving = true);
    try {
      final report = AssessmentEngine.evaluate(widget.definition, answers);
      await MindMatchHistory.instance.recordReport(report);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => AssessmentReportReviewScreen(report: report.toJson()),
      ));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _current;
    final answer = _currentAnswer;
    final progress = (_currentIndex + 1) / widget.definition.questions.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.definition.title),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: _saving ? null : () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text(
                      _copy('QUESTION', 'السؤال', 'QUESTION'),
                      style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                    )),
                    Text('${_currentIndex + 1} / ${widget.definition.questions.length}',
                        style: const TextStyle(color: mindMuted, fontSize: 11, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 9),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: mindSurfaceRaised,
                      valueColor: const AlwaysStoppedAnimation<Color>(mindLilac),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  Text(question.prompt,
                      style: const TextStyle(color: Colors.white, fontSize: 21, height: 1.4, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 22),
                  _buildInput(question, answer),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Row(children: [
                if (_currentIndex > 0)
                  OutlinedButton(
                    onPressed: _saving ? null : () => setState(() => _currentIndex--),
                    child: Text(_copy('BACK', 'السابق', 'RETOUR')),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: _saving ? null : _next,
                  child: _saving
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_currentIndex == widget.definition.questions.length - 1
                          ? _copy('FINISH', 'إنهاء', 'TERMINER')
                          : _copy('NEXT', 'التالي', 'SUIVANT')),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(
    AssessmentQuestionDefinition question,
    AssessmentAnswer? answer,
  ) {
    switch (question.type) {
      case AssessmentQuestionType.singleChoice:
        final selected = answer?.selectedOptions.isNotEmpty == true
            ? answer!.selectedOptions.first
            : null;
        return Column(
          children: List.generate(question.options.length, (index) {
            final isSelected = selected == index;
            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              decoration: BoxDecoration(
                color: isSelected ? mindPurple.withOpacity(.22) : mindSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isSelected ? mindLilac : mindBorder),
              ),
              child: ListTile(
                onTap: () => _setAnswer(AssessmentAnswer(
                  questionId: question.id,
                  selectedOptions: [index],
                )),
                leading: Icon(
                  isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  color: isSelected ? mindGold : mindMuted,
                ),
                title: Text(question.options[index],
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            );
          }),
        );
      case AssessmentQuestionType.multipleChoice:
        final selected = answer?.selectedOptions.toSet() ?? <int>{};
        return Column(
          children: List.generate(question.options.length, (index) {
            final isSelected = selected.contains(index);
            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              decoration: BoxDecoration(
                color: isSelected ? mindPurple.withOpacity(.22) : mindSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isSelected ? mindLilac : mindBorder),
              ),
              child: CheckboxListTile(
                value: isSelected,
                onChanged: (checked) {
                  final next = {...selected};
                  if (checked == true) {
                    next.add(index);
                  } else {
                    next.remove(index);
                  }
                  _setAnswer(AssessmentAnswer(
                    questionId: question.id,
                    selectedOptions: next.toList()..sort(),
                  ));
                },
                activeColor: mindPurple,
                checkColor: Colors.white,
                title: Text(question.options[index],
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            );
          }),
        );
      case AssessmentQuestionType.ratingScale:
        final selected = answer?.scaleValue ?? question.minimum;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Text('$selected',
                style: const TextStyle(color: mindGold, fontSize: 28, fontWeight: FontWeight.w900))),
            Slider(
              value: selected.toDouble(),
              min: question.minimum.toDouble(),
              max: question.maximum.toDouble(),
              divisions: question.maximum - question.minimum,
              label: '$selected',
              onChanged: (value) => _setAnswer(AssessmentAnswer(
                questionId: question.id,
                scaleValue: value.round(),
              )),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${question.minimum}', style: const TextStyle(color: mindMuted, fontSize: 10)),
                Text('${question.maximum}', style: const TextStyle(color: mindMuted, fontSize: 10)),
              ],
            ),
          ],
        );
      case AssessmentQuestionType.freeText:
        return TextFormField(
          key: ValueKey(question.id),
          initialValue: answer?.text ?? '',
          minLines: 4,
          maxLines: 8,
          maxLength: 2000,
          textDirection: AppStrings.of(context).languageCode == 'ar'
              ? TextDirection.rtl
              : TextDirection.ltr,
          decoration: InputDecoration(
            hintText: _copy('Write your response…', 'اكتب إجابتك…', 'Écris ta réponse…'),
            filled: true,
            fillColor: mindSurface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onChanged: (value) => _setAnswer(AssessmentAnswer(
            questionId: question.id,
            text: value,
          )),
        );
    }
  }
}
