import 'dart:convert';

import '../domain/models/mind_match_50_catalog.dart';

class MindMatch50Challenge {
  const MindMatch50Challenge({required this.answers, required this.questionIds});
  final List<int> answers;
  final List<String> questionIds;
}

class MindMatch50ChallengeCodec {
  static const prefix = 'MM50-';
  static const maxCodeLength = 2048;

  static String encode(List<int> answers) {
    if (answers.length != 50 || answers.any((answer) => answer < 0 || answer > 3)) {
      throw ArgumentError('A MINDMATCH 50 invitation needs exactly 50 valid answers.');
    }
    final payload = jsonEncode({
      'v': 1,
      'q': mindMatch50Questions.map((question) => question.id).toList(),
      'a': answers,
    });
    return '$prefix${base64Url.encode(utf8.encode(payload)).replaceAll('=', '')}';
  }

  static MindMatch50Challenge decode(String raw) {
    final code = raw.trim();
    if (code.length > maxCodeLength || !code.startsWith(prefix)) {
      throw const FormatException('This is not a valid MINDMATCH 50 invitation.');
    }
    try {
      final encoded = code.substring(prefix.length);
      if (encoded.isEmpty || !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(encoded)) {
        throw const FormatException('The invitation code contains invalid characters.');
      }
      final decoded = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(encoded))));
      if (decoded is! Map<String, dynamic> || decoded['v'] != 1 ||
          decoded['q'] is! List || decoded['a'] is! List) {
        throw const FormatException('This invitation version is not supported.');
      }
      final ids = (decoded['q'] as List).cast<String>();
      final answers = (decoded['a'] as List).cast<int>();
      final expected = mindMatch50Questions.map((q) => q.id).toList();
      if (ids.length != 50 || answers.length != 50 ||
          ids.asMap().entries.any((entry) => entry.value != expected[entry.key]) ||
          answers.any((answer) => answer < 0 || answer > 3)) {
        throw const FormatException('The invitation does not match the current 50-question set.');
      }
      return MindMatch50Challenge(
        answers: List<int>.unmodifiable(answers),
        questionIds: List<String>.unmodifiable(ids),
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('The invitation code is damaged or incomplete.');
    }
  }
}
