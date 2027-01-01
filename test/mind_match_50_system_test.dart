import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/domain/models/mind_match_50_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/mind_match_room_protocol.dart';

void main() {
  test('the curated Mind Match set has exactly fifty unique four-choice questions', () {
    expect(mindMatch50Questions, hasLength(50));
    expect(mindMatch50Questions.map((q) => q.id).toSet(), hasLength(50));
    final categoryCounts = <String, int>{};
    for (final question in mindMatch50Questions) {
      categoryCounts.update(question.category, (count) => count + 1, ifAbsent: () => 1);
    }
    expect(categoryCounts.values.toSet(), {5}, reason: 'Each of the ten dimensions must have five questions.');
    expect(categoryCounts, hasLength(10));
    for (final question in mindMatch50Questions) {
      expect(question.prompt, isNotEmpty, reason: question.id);
      expect(question.options, hasLength(4), reason: question.id);
      for (final option in question.options) {
        expect(option.label, isNotEmpty, reason: question.id);
        expect(option.profile, isNotEmpty, reason: question.id);
        for (final strength in option.profile.values) {
          expect(strength, inInclusiveRange(1, 3), reason: question.id);
        }
      }
    }
  });

  test('identical answers produce full overlap and a complete comparison', () {
    final answers = [
      for (final question in mindMatch50Questions)
        MindMatchAnswer(questionId: question.id, optionIndex: 0),
    ];
    final report = compareMindMatchAnswers(answers, answers);

    expect(report.matchPercent, 100);
    expect(report.comparedAnswers, 50);
    expect(report.sameChoiceCount, 50);
    expect(report.differentChoiceCount, 0);
    expect(report.dimensions, hasLength(MindMatchDimension.values.length));
    expect(report.sharedMoments, hasLength(5));
    expect(report.differentMoments, isEmpty);
  });

  test('comparison uses only common valid question answers', () {
    final first = [
      const MindMatchAnswer(questionId: 'mm01', optionIndex: 0),
      const MindMatchAnswer(questionId: 'mm02', optionIndex: 1),
      const MindMatchAnswer(questionId: 'unknown', optionIndex: 0),
    ];
    final second = [
      const MindMatchAnswer(questionId: 'mm01', optionIndex: 0),
      const MindMatchAnswer(questionId: 'mm02', optionIndex: 3),
    ];
    final report = compareMindMatchAnswers(first, second);

    expect(report.comparedAnswers, 2);
    expect(report.sameChoiceCount, 1);
    expect(report.differentChoiceCount, 1);
  });

  test('a room hides answers until both people have answered', () {
    var room = const MindMatchRoomSnapshot(roomCode: 'AB12CD', hostId: 'host');
    room = room.join('friend');
    room = room.start('host');
    room = room.submitAnswer('host', 1);

    expect(room.phase, MindMatchRoomPhase.answering);
    expect(room.answersVisibleTo('host'), isNull);
    expect(room.answersVisibleTo('friend'), isNull);

    room = room.submitAnswer('friend', 2);
    expect(room.phase, MindMatchRoomPhase.revealing);
    expect(room.answersVisibleTo('host'), {'host': 1, 'friend': 2});
    expect(room.answersVisibleTo('friend'), {'host': 1, 'friend': 2});
  });

  test('the room rejects duplicate answers and premature question advancement', () {
    var room = const MindMatchRoomSnapshot(roomCode: 'AB12CD', hostId: 'host')
        .join('friend')
        .start('host')
        .submitAnswer('host', 0);

    expect(() => room.submitAnswer('host', 1), throwsStateError);
    expect(() => room.advance('host'), throwsStateError);

    room = room.submitAnswer('friend', 0);
    room = room.acknowledgeReveal('host');
    expect(() => room.advance('host'), throwsStateError);
    room = room.acknowledgeReveal('friend');
    room = room.advance('host');

    expect(room.questionIndex, 1);
    expect(room.phase, MindMatchRoomPhase.answering);
  });

  test('only two participants can join and only the host can start or advance', () {
    var room = const MindMatchRoomSnapshot(roomCode: 'AB12CD', hostId: 'host');
    expect(() => room.start('host'), throwsStateError);
    room = room.join('friend');
    expect(() => room.join('stranger'), throwsStateError);
    expect(() => room.start('friend'), throwsStateError);
  });

  test('the fiftieth reveal completes the match instead of indexing question 51', () {
    var room = const MindMatchRoomSnapshot(
      roomCode: 'AB12CD', hostId: 'host', guestId: 'friend',
      questionIndex: 49, phase: MindMatchRoomPhase.answering,
    );
    room = room.submitAnswer('host', 0).submitAnswer('friend', 0);
    room = room.acknowledgeReveal('host').acknowledgeReveal('friend');
    room = room.advance('host');
    expect(room.phase, MindMatchRoomPhase.completed);
    expect(room.questionIndex, 49);
  });
}
