import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';

class _Mystery {
  const _Mystery(this.question, this.options, this.answer, this.explanation);
  final String question;
  final List<String> options;
  final int answer;
  final String explanation;
}

const _mysteries = <_Mystery>[
  _Mystery('A room has 4 corners. A cat sits in each corner. Each cat sees 3 cats. How many cats are there?', ['4', '8', '12', '16'], 0, 'There is one cat in each of the four corners. Each sees the other three.'),
  _Mystery('Which number comes next: 2, 4, 8, 16, …?', ['18', '24', '30', '32'], 3, 'Each number is doubled: 16 × 2 = 32.'),
  _Mystery('You pass the person in second place in a race. What place are you in?', ['First', 'Second', 'Third', 'Fourth'], 1, 'You take the position of the person you passed: second.'),
  _Mystery('A book has pages numbered 1 to 20. How many times does the digit 1 appear?', ['10', '11', '12', '13'], 2, 'It appears in 1, 10–19 (ten times including 10), and 11 has an extra 1: total 12.'),
  _Mystery('What has keys but cannot open a lock?', ['A map', 'A piano', 'A river', 'A window'], 1, 'A piano has musical keys, not lock keys.'),
  _Mystery('If yesterday was Monday, what day is the day after tomorrow?', ['Tuesday', 'Wednesday', 'Thursday', 'Friday'], 2, 'Yesterday Monday means today Tuesday; the day after tomorrow is Thursday.'),
  _Mystery('Which is the odd one out?', ['Triangle', 'Square', 'Circle', 'Cube'], 3, 'A cube is three-dimensional; the others are flat 2D shapes.'),
  _Mystery('A farmer has 17 sheep. All but 9 wander away. How many remain?', ['8', '9', '17', '0'], 1, '“All but 9” means 9 remain.'),
  _Mystery('What comes next: 1, 1, 2, 3, 5, 8, …?', ['10', '11', '12', '13'], 3, 'Each term is the sum of the previous two: 5 + 8 = 13.'),
  _Mystery('You have one match and enter a dark room with a candle, a lamp and a fireplace. What do you light first?', ['Candle', 'Lamp', 'Fireplace', 'The match'], 3, 'You must light the match first.'),
];

class MindMysteryScreen extends StatefulWidget {
  const MindMysteryScreen({super.key});

  @override
  State<MindMysteryScreen> createState() => _MindMysteryScreenState();
}

class _MindMysteryScreenState extends State<MindMysteryScreen> {
  int _index = 0;
  int? _selected;
  int _score = 0;
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final item = _mysteries[_index];
    final finished = _index >= _mysteries.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Mind Mystery')),
      body: SafeArea(
        child: finished ? _result() : ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(children: [
              const Icon(Icons.extension_rounded, color: mindLilac),
              const SizedBox(width: 9),
              Text('MYSTERY ${_index + 1} / ${_mysteries.length}', style: const TextStyle(color: mindLilac, fontWeight: FontWeight.w900, letterSpacing: 1)),
            ]),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: (_index + 1) / _mysteries.length, color: mindPurple, backgroundColor: mindSurfaceRaised),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(22), border: Border.all(color: mindBorder)),
              child: Text(item.question, style: const TextStyle(fontSize: 20, height: 1.45, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 18),
            for (var i = 0; i < item.options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: _revealed ? null : () => setState(() => _selected = i),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _selected == i ? mindPurple.withOpacity(.18) : mindSurface,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: _selected == i ? mindLilac : mindBorder),
                    ),
                    child: Row(children: [
                      CircleAvatar(radius: 13, backgroundColor: mindSurfaceRaised, child: Text(String.fromCharCode(65 + i), style: const TextStyle(fontSize: 11))),
                      const SizedBox(width: 12),
                      Expanded(child: Text(item.options[i], style: const TextStyle(fontWeight: FontWeight.w700))),
                      if (_revealed && i == item.answer) const Icon(Icons.check_circle_rounded, color: mindSuccess),
                      if (_revealed && _selected == i && i != item.answer) const Icon(Icons.info_outline_rounded, color: mindGold),
                    ]),
                  ),
                ),
              ),
            if (_revealed) Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: mindSuccess.withOpacity(.08), borderRadius: BorderRadius.circular(15), border: Border.all(color: mindSuccess.withOpacity(.3))),
              child: Text(item.explanation, style: const TextStyle(height: 1.5)),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: !_revealed
                  ? (_selected == null ? null : () => setState(() { _revealed = true; if (_selected == item.answer) _score++; }))
                  : () => setState(() { _index++; _selected = null; _revealed = false; }),
              child: Text(_revealed ? (_index == _mysteries.length - 1 ? 'SEE RESULT' : 'NEXT MYSTERY') : 'REVEAL ANSWER'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _result() => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.auto_awesome_rounded, color: mindGold, size: 54),
        const SizedBox(height: 18),
        const Text('Mystery complete', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Text('$_score / ${_mysteries.length}', style: const TextStyle(color: mindLilac, fontSize: 34, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        const Text('A playful puzzle score, not a measure of intelligence or ability.', textAlign: TextAlign.center, style: TextStyle(color: mindMuted, height: 1.5)),
        const SizedBox(height: 24),
        FilledButton(onPressed: () => setState(() { _index = 0; _selected = null; _score = 0; _revealed = false; }), child: const Text('PLAY AGAIN')),
      ]),
    ),
  );
}
