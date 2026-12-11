import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_catalog.dart';
import 'package:mindmatch/features/challenges/domain/custom_challenge_builder.dart';
import 'package:mindmatch/features/quiz/presentation/pages/quiz_screen.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

class CustomChallengeScreen extends StatefulWidget {
  const CustomChallengeScreen({super.key});

  @override
  State<CustomChallengeScreen> createState() => _CustomChallengeScreenState();
}

class _CustomChallengeScreenState extends State<CustomChallengeScreen> {
  final Set<String> _selected = <String>{};

  int get _questionCount => quizPacks
      .where((pack) => _selected.contains(pack.id))
      .fold(0, (total, pack) => total + pack.questions.length);

  bool get _canStart => CustomChallengeBuilder.buildQuestions(_selected) != null;

  void _toggle(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else if (id == 'friendship') {
        _selected
          ..clear()
          ..add(id);
      } else {
        _selected.remove('friendship');
        if (_selected.length < 4) _selected.add(id);
      }
    });
  }

  void _start() {
    if (!_canStart) return;
    final questions = CustomChallengeBuilder.buildQuestions(_selected);
    if (questions == null) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(questions: questions),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final isArabic = s.languageCode == 'ar';
    final selectedPacks = quizPacks
        .where((pack) => _selected.contains(pack.id))
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.t('customChallengeTitle'),
          style: TextStyle(fontSize: 12, letterSpacing: isArabic ? 0 : 1, fontWeight: FontWeight.w900),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                children: [
                  Text(s.t('customChallengeBody'), style: const TextStyle(color: mindMuted, fontSize: 13, height: 1.55)),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: mindSurface,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: const Color(0xFF51416D)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.tune_rounded, color: mindLilac),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.t('customChallengeRule'),
                            style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.5),
                          ),
                        ),
                        Text('${_questionCount}', style: const TextStyle(color: mindGold, fontSize: 22, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  ...quizPacks.map((pack) {
                    final selected = _selected.contains(pack.id);
                    final disabled = !selected && _selected.length >= 4;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Semantics(
                        button: true,
                        selected: selected,
                        enabled: !disabled,
                        label: '${s.t(pack.titleKey)}, ${pack.questions.length} ${s.t('questionsShort')}',
                        child: Material(
                          color: selected ? const Color(0xFF2D2342) : mindSurface,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: disabled ? null : () => _toggle(pack.id),
                            borderRadius: BorderRadius.circular(16),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: selected ? mindPurple : const Color(0xFF352B4A),
                                  width: selected ? 1.4 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(color: mindPurple.withOpacity(.14), borderRadius: BorderRadius.circular(13)),
                                    child: Text(pack.icon, style: const TextStyle(fontSize: 21)),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(s.t(pack.titleKey), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                                        const SizedBox(height: 3),
                                        Text(s.t(pack.descriptionKey), style: const TextStyle(color: mindMuted, fontSize: 9, height: 1.35)),
                                        const SizedBox(height: 4),
                                        Text('${pack.questions.length} ${s.t('questionsShort')}', style: const TextStyle(color: mindLilac, fontSize: 9, fontWeight: FontWeight.w800)),
                                      ],
                                    ),
                                  ),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 160),
                                    child: Icon(
                                      selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                                      key: ValueKey(selected),
                                      color: selected ? mindLilac : (disabled ? mindMuted.withOpacity(.35) : mindMuted),
                                      size: 21,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  if (_selected.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      s.t('customChallengeSelected').replaceAll('{count}', '${selectedPacks.length}'),
                      style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w800),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: _canStart ? _start : null,
                  icon: const Icon(Icons.bolt_rounded, size: 18),
                  label: Text(s.t('customChallengeStart'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: .5)),
                  style: FilledButton.styleFrom(
                    backgroundColor: mindPurple,
                    foregroundColor: const Color(0xFF160F25),
                    disabledBackgroundColor: mindSurfaceRaised,
                    disabledForegroundColor: mindMuted,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
