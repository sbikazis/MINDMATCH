import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/mystery/domain/mind_mystery.dart';

class MindMysteryScreen extends StatefulWidget {
  const MindMysteryScreen({super.key});

  @override
  State<MindMysteryScreen> createState() => _MindMysteryScreenState();
}

class _MindMysteryScreenState extends State<MindMysteryScreen> {
  late final DateTime _date = DateTime.now();
  late final MindMysteryPuzzle _puzzle = mindMysteryFor(_date);
  int? _selected;
  bool _showHint = false;

  String _copy(String en, String ar, String fr, String language) =>
      language == 'ar' ? ar : language == 'fr' ? fr : en;

  String get _dayKey =>
      '${_date.year.toString().padLeft(4, '0')}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';

  void _answer(int index) {
    if (_selected != null) return;
    HapticFeedback.selectionClick();
    setState(() => _selected = index);
    unawaited(MindMatchJourney.instance.complete(
      eventId: 'mystery:$_dayKey',
      activity: MindJourneyActivity.mindMystery,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final rtl = language == 'ar';
    final selected = _selected;
    final isCorrect = selected == _puzzle.answerIndex;

    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: mindBackground,
        appBar: AppBar(
          backgroundColor: mindBackground,
          title: Text(
            _copy('MIND MYSTERY', 'لغز العقول', 'MYSTÈRE MENTAL', language),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 30),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF49336C), Color(0xFF211A35), Color(0xFF151120)],
                  ),
                  border: Border.all(color: const Color(0xFF725B9B)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded, color: mindGold, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          _copy('TODAY’S PUZZLE', 'لغز اليوم', 'ÉNIGME DU JOUR', language),
                          style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8),
                        ),
                        const Spacer(),
                        Text(_dayKey, style: const TextStyle(color: mindMuted, fontSize: 9)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: mindLilac.withOpacity(.12),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: mindLilac.withOpacity(.28)),
                        ),
                        child: const Icon(Icons.psychology_alt_rounded, color: mindLilac, size: 36),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _puzzle.title.forLanguage(language),
                      style: const TextStyle(fontSize: 25, height: 1.15, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _puzzle.prompt.forLanguage(language),
                      style: const TextStyle(color: Color(0xFFD8CFE7), fontSize: 14, height: 1.65),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 17),
              if (selected == null)
                OutlinedButton.icon(
                  onPressed: () => setState(() => _showHint = !_showHint),
                  icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                  label: Text(_copy('REVEAL A HINT', 'اعرض تلميحاً', 'VOIR UN INDICE', language)),
                ),
              if (_showHint && selected == null)
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: mindGold.withOpacity(.08),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: mindGold.withOpacity(.25)),
                  ),
                  child: Text(_puzzle.hint.forLanguage(language), style: const TextStyle(color: mindGold, fontSize: 12, height: 1.5)),
                ),
              const SizedBox(height: 16),
              ...List<Widget>.generate(_puzzle.options.length, (index) {
                final chosen = selected == index;
                final correct = index == _puzzle.answerIndex;
                final revealed = selected != null;
                final color = revealed && correct
                    ? mindSuccess
                    : chosen
                        ? mindDanger
                        : mindBorder;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: revealed && correct
                        ? mindSuccess.withOpacity(.09)
                        : chosen
                            ? mindDanger.withOpacity(.09)
                            : mindSurface,
                    borderRadius: BorderRadius.circular(17),
                    child: InkWell(
                      onTap: selected == null ? () => _answer(index) : null,
                      borderRadius: BorderRadius.circular(17),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(color: color, width: chosen || (revealed && correct) ? 1.5 : 1),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: color.withOpacity(.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: revealed && correct
                                  ? const Icon(Icons.check_rounded, color: mindSuccess, size: 17)
                                  : Text(String.fromCharCode(65 + index), style: TextStyle(color: chosen ? mindDanger : mindLilac, fontWeight: FontWeight.w900, fontSize: 11)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(_puzzle.options[index].forLanguage(language), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, height: 1.4))),
                            if (revealed && correct) const Icon(Icons.verified_rounded, color: mindSuccess, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              if (selected != null) ...[
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: isCorrect ? mindSuccess.withOpacity(.09) : mindSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: isCorrect ? mindSuccess.withOpacity(.35) : mindBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCorrect
                            ? _copy('WELL SOLVED', 'إجابة موفقة', 'BIEN RÉSOLU', language)
                            : _copy('HERE IS THE ANSWER', 'إليك الإجابة', 'VOICI LA RÉPONSE', language),
                        style: TextStyle(color: isCorrect ? mindSuccess : mindGold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8),
                      ),
                      const SizedBox(height: 9),
                      Text(_puzzle.explanation.forLanguage(language), style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.6)),
                      const SizedBox(height: 10),
                      Text(
                        _copy('A new mystery arrives tomorrow.', 'لغز جديد ينتظرك غداً.', 'Une nouvelle énigme arrivera demain.', language),
                        style: const TextStyle(color: mindMuted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
