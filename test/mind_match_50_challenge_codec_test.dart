import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/data/mind_match_50_challenge_codec.dart';
import 'package:mindmatch/features/quiz/domain/models/mind_match_50_catalog.dart';

void main() {
  test('50-answer invitation round-trips with the exact immutable question order', () {
    final answers = List<int>.generate(50, (index) => index % 4);
    final code = MindMatch50ChallengeCodec.encode(answers);
    final decoded = MindMatch50ChallengeCodec.decode(code);
    expect(code.startsWith(MindMatch50ChallengeCodec.prefix), isTrue);
    expect(decoded.answers, answers);
    expect(decoded.questionIds, mindMatch50Questions.map((q) => q.id).toList());
  });

  test('invalid answer counts and out-of-range choices are rejected', () {
    expect(() => MindMatch50ChallengeCodec.encode([0, 1]), throwsArgumentError);
    final code = MindMatch50ChallengeCodec.encode(List<int>.filled(50, 0));
    expect(() => MindMatch50ChallengeCodec.decode(code + '!'), throwsFormatException);
  });

  test('unknown and malformed invitation versions are rejected', () {
    expect(() => MindMatch50ChallengeCodec.decode('MM50-invalid'), throwsFormatException);
    expect(() => MindMatch50ChallengeCodec.decode('MM1-old-code'), throwsFormatException);
  });
}
