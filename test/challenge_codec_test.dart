import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/challenges/data/challenge_codec.dart';

void main() {
  group('ChallengeCodec', () {
    test('round trips a twenty-eight-answer challenge', () {
      final answers = List<int>.generate(28, (index) => index % 4);
      final code = ChallengeCodec.encode(answers);
      final decoded = ChallengeCodec.decode(code);
      expect(decoded.answers, answers);
    });

    test('preserves the selected question set for daily and themed challenges', () {
      const ids = ['midnight', 'mystery', 'power', 'weekend', 'truth', 'time', 'choice'];
      final answers = [1, 3, 2, 0, 1, 2, 3];
      final decoded = ChallengeCodec.decode(ChallengeCodec.encode(answers, questionIds: ids));
      expect(decoded.answers, answers);
      expect(decoded.questionIds, ids);
    });

    test('rejects a code with the wrong prefix', () {
      expect(() => ChallengeCodec.decode('NOT-A-CODE'), throwsA(isA<FormatException>()));
    });

    test('rejects an incomplete answer set', () {
      final payload = jsonEncode({'v': 1, 'a': [0, 1, 2]});
      final code = 'MM1-${base64Url.encode(utf8.encode(payload)).replaceAll('=', '')}';
      expect(() => ChallengeCodec.decode(code), throwsA(isA<FormatException>()));
    });

    test('rejects an answer outside the supported option range', () {
      final payload = jsonEncode({'v': 1, 'a': [0, 1, 2, 3, 0, 1, 4]});
      final code = 'MM1-${base64Url.encode(utf8.encode(payload)).replaceAll('=', '')}';
      expect(() => ChallengeCodec.decode(code), throwsA(isA<FormatException>()));
    });

    test('rejects duplicate question IDs in encoded and decoded challenges', () {
      expect(
        () => ChallengeCodec.encode(
          [0, 1, 2, 3, 0, 1, 2],
          questionIds: ['same', 'same', 'q3', 'q4', 'q5', 'q6', 'q7'],
        ),
        throwsArgumentError,
      );
      final payload = jsonEncode({
        'v': 1,
        'a': [0, 1, 2, 3, 0, 1, 2],
        'q': ['same', 'same', 'q3', 'q4', 'q5', 'q6', 'q7'],
      });
      final code = 'MM1-${base64Url.encode(utf8.encode(payload)).replaceAll('=', '')}';
      expect(() => ChallengeCodec.decode(code), throwsA(isA<FormatException>()));
    });

    test('rejects oversized and malformed code input', () {
      expect(
        () => ChallengeCodec.decode('MM1-' + List<String>.filled(8200, 'A').join()),
        throwsA(isA<FormatException>()),
      );
      expect(() => ChallengeCodec.decode('MM1-%%%'), throwsA(isA<FormatException>()));
    });

    test('encode rejects malformed answer lengths and values', () {
      expect(() => ChallengeCodec.encode([0, 1, 2]), throwsArgumentError);
      expect(() => ChallengeCodec.encode([0, 1, 2, 3, 0, 1, 4]), throwsArgumentError);
    });
  });

  group('calculateMatchPercent', () {
    test('returns 100 for identical answers', () {
      expect(calculateMatchPercent([0, 1, 2], [0, 1, 2]), 100);
    });

    test('returns the rounded percentage for partial matches', () {
      expect(calculateMatchPercent([0, 1, 2, 3], [0, 1, 0, 0]), 50);
    });

    test('rejects different answer lengths', () {
      expect(() => calculateMatchPercent([0], [0, 1]), throwsArgumentError);
    });
  });
}
