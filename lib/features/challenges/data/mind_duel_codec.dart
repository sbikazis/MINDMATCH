import 'dart:convert';

import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';

class MindDuelInvitation {
  const MindDuelInvitation({required this.questions, required this.answers});
  final List<QuizQuestion> questions;
  final List<int> answers;
}

class MindDuelCodec {
  static const prefix = 'MD1-';
  static const maxLength = 4096;

  static String encode(List<QuizQuestion> questions, List<int> answers) {
    if (questions.length != 5 || answers.length != 5 ||
        questions.map((q) => q.id).toSet().length != 5 ||
        answers.any((a) => a < 0 || a > 3)) {
      throw ArgumentError('A Mind Duel needs five unique questions and five valid answers.');
    }
    final payload = jsonEncode({
      'v': 1,
      'q': questions.map((q) => q.id).toList(),
      'a': answers,
    });
    return '$prefix${base64Url.encode(utf8.encode(payload)).replaceAll('=', '')}';
  }

  static MindDuelInvitation decode(String raw, List<QuizQuestion> catalog) {
    final code = raw.trim();
    if (code.length > maxLength || !code.startsWith(prefix)) {
      throw const FormatException('Invalid Mind Duel invitation.');
    }
    try {
      final encoded = code.substring(prefix.length);
      if (encoded.isEmpty || !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(encoded)) {
        throw const FormatException('The invitation code is damaged.');
      }
      final data = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(encoded))));
      if (data is! Map<String, dynamic> || data['v'] != 1 ||
          data['q'] is! List || data['a'] is! List ||
          (data['q'] as List).length != 5 || (data['a'] as List).length != 5) {
        throw const FormatException('Unsupported Mind Duel invitation.');
      }
      final ids = (data['q'] as List).cast<String>();
      final answers = (data['a'] as List).cast<int>();
      if (ids.toSet().length != 5 || answers.any((a) => a < 0 || a > 3)) {
        throw const FormatException('The invitation contains invalid answers.');
      }
      final questions = ids.map((id) {
        return catalog.firstWhere((q) => q.id == id,
            orElse: () => throw const FormatException('This question pack is not available in this version.'));
      }).toList(growable: false);
      return MindDuelInvitation(
        questions: List.unmodifiable(questions),
        answers: List.unmodifiable(answers),
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('The invitation is damaged or incomplete.');
    }
  }

  static int score(List<int> actual, List<int> predicted) {
    if (actual.length != 5 || predicted.length != 5 ||
        actual.any((v) => v < 0 || v > 3) ||
        predicted.any((v) => v < 0 || v > 3)) {
      throw ArgumentError('Mind Duel scores require five valid answers.');
    }
    return List.generate(5, (i) => i).where((i) => actual[i] == predicted[i]).length;
  }
}
