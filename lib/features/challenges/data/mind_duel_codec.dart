import 'dart:convert';

import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';

class MindDuelInvitation {
  const MindDuelInvitation({required this.questions, required this.answers});
  final List<QuizQuestion> questions;
  final List<int> answers;
}

class MindDuelCodec {
  static const prefix = 'MD2-';
  static const legacyPrefix = 'MD1-';
  static const maxLength = 8192;

  static String encode(List<QuizQuestion> questions, List<int> answers) {
    if (![5, 50].contains(questions.length) || answers.length != questions.length ||
        questions.map((q) => q.id).toSet().length != questions.length ||
        answers.any((a) => a < 0 || a > 3)) {
      throw ArgumentError('A Mind Duel needs five legacy or fifty current unique questions and valid answers.');
    }
    final payload = jsonEncode({
      'v': 2,
      'q': questions.map((q) => q.id).toList(),
      'a': answers,
    });
    return '$prefix${base64Url.encode(utf8.encode(payload)).replaceAll('=', '')}';
  }

  static MindDuelInvitation decode(String raw, List<QuizQuestion> catalog) {
    final code = raw.trim();
    if (code.length > maxLength ||
        !(code.startsWith(prefix) || code.startsWith(legacyPrefix))) {
      throw const FormatException('Invalid Mind Duel invitation.');
    }
    try {
      final isLegacy = code.startsWith(legacyPrefix);
      final encoded = code.substring(isLegacy ? legacyPrefix.length : prefix.length);
      if (encoded.isEmpty || !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(encoded)) {
        throw const FormatException('The invitation code is damaged.');
      }
      final data = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(encoded))));
      final expectedVersion = isLegacy ? 1 : 2;
      if (data is! Map<String, dynamic> || data['v'] != expectedVersion ||
          data['q'] is! List || data['a'] is! List) {
        throw const FormatException('Unsupported Mind Duel invitation.');
      }
      final ids = (data['q'] as List).cast<String>();
      final answers = (data['a'] as List).cast<int>();
      final validLength = isLegacy ? ids.length == 5 : ids.length == 50;
      if (!validLength || answers.length != ids.length || ids.toSet().length != ids.length ||
          answers.any((a) => a < 0 || a > 3)) {
        throw const FormatException('The invitation contains invalid answers.');
      }
      final byId = {for (final question in catalog) question.id: question};
      final questions = ids.map((id) => byId[id] ??
          (throw const FormatException('This question pack is not available in this version.'))).toList(growable: false);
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
    if (![5, 50].contains(actual.length) || actual.length != predicted.length ||
        actual.any((v) => v < 0 || v > 3) ||
        predicted.any((v) => v < 0 || v > 3)) {
      throw ArgumentError('Mind Duel scores require five legacy or fifty current valid answers.');
    }
    return List<int>.generate(actual.length, (i) => i)
        .where((i) => actual[i] == predicted[i]).length;
  }
}
