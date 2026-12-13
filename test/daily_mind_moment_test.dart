import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/daily/domain/daily_mind_moment.dart';

void main() {
  test('daily story is stable for the same local calendar date', () {
    final first = dailyMindMomentFor(DateTime(2026, 12, 13, 8, 15));
    final second = dailyMindMomentFor(DateTime(2026, 12, 13, 22, 45));

    expect(first.id, second.id);
    expect(first.title.en, second.title.en);
  });

  test('daily story rotates across the seven-day scenario cycle', () {
    final ids = List<String>.generate(
      dailyMindMomentScenarios.length,
      (index) => dailyMindMomentFor(DateTime(2026, 12, 13).add(Duration(days: index))).id,
    );

    expect(ids.toSet(), hasLength(dailyMindMomentScenarios.length));
  });

  test('each story and prompt has Arabic and French localization', () {
    for (final scenario in dailyMindMomentScenarios) {
      expect(scenario.title.forLanguage('ar'), isNotEmpty);
      expect(scenario.title.forLanguage('fr'), isNotEmpty);
      expect(scenario.setup.forLanguage('ar'), isNotEmpty);
      expect(scenario.setup.forLanguage('fr'), isNotEmpty);
    }

    for (final prompt in dailyMindMomentPrompts) {
      expect(prompt.prompt.forLanguage('ar'), isNotEmpty);
      expect(prompt.prompt.forLanguage('fr'), isNotEmpty);
      expect(prompt.options, hasLength(4));
      for (final option in prompt.options) {
        expect(option.forLanguage('ar'), isNotEmpty);
        expect(option.forLanguage('fr'), isNotEmpty);
      }
    }
  });

  test('two or more explorer choices produce an explorer reveal', () {
    final outcome = assessDailyMindMoment([0, 0, 2]);

    expect(outcome.style, DailyMindStyle.explorer);
    expect(outcome.counts, [2, 0, 1, 0]);
    expect(outcome.evidence, [0, 0, 2]);
    expect(outcome.isMixed, isFalse);
  });

  test('each of the four choice tendencies can lead the reveal', () {
    for (var choice = 0; choice < 4; choice++) {
      final outcome = assessDailyMindMoment([choice, choice, (choice + 1) % 4]);
      expect(outcome.style, DailyMindStyle.values[choice]);
    }
  });

  test('a split set of choices produces a flexible result rather than a forced label', () {
    final outcome = assessDailyMindMoment([0, 1, 2]);

    expect(outcome.style, DailyMindStyle.mixed);
    expect(outcome.isMixed, isTrue);
    expect(dailyMindMomentProfile(outcome.style).title.en, 'The Flexible Pathfinder');
  });

  test('invalid answer sets are rejected', () {
    expect(() => assessDailyMindMoment([0, 1]), throwsArgumentError);
    expect(() => assessDailyMindMoment([0, 1, 4]), throwsArgumentError);
    expect(() => assessDailyMindMoment([-1, 1, 2]), throwsArgumentError);
  });
}
