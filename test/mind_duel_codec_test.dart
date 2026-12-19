import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/challenges/data/mind_duel_codec.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';

void main() {
  final questions = List<QuizQuestion>.generate(
    50,
    (index) => QuizQuestion(
      id: 'q${index + 1}',
      prompt: 'Question ${index + 1}',
      options: const ['A', 'B', 'C', 'D'],
      category: 'TEST',
    ),
    growable: false,
  );
  final answers = List<int>.generate(50, (index) => index % 4);

  String legacyCode() {
    final payload = jsonEncode({
      'v': 1,
      'q': questions.take(5).map((question) => question.id).toList(),
      'a': [0, 1, 2, 3, 0],
    });
    return 'MD1-${base64Url.encode(utf8.encode(payload)).replaceAll('=', '')}';
  }

  test('MD2 invitation round-trips fifty stable question IDs and answers', () {
    final code = MindDuelCodec.encode(questions, answers);
    final decoded = MindDuelCodec.decode(code, questions);
    expect(code.startsWith('MD2-'), isTrue);
    expect(decoded.questions.map((q) => q.id), questions.map((q) => q.id));
    expect(decoded.answers, answers);
  });

  test('MD1 legacy invitations remain decodable without being generated as MD2', () {
    final decoded = MindDuelCodec.decode(legacyCode(), questions);
    expect(decoded.questions.map((q) => q.id), questions.take(5).map((q) => q.id));
    expect(decoded.answers, [0, 1, 2, 3, 0]);
    expect(() => MindDuelCodec.decode('MD1-', questions), throwsFormatException);
  });

  test('MD2 refuses to generate an incomplete five-question invitation', () {
    expect(
      () => MindDuelCodec.encode(questions.take(5).toList(), [0, 1, 2, 3, 0]),
      throwsArgumentError,
    );
  });

  test('score returns the number of matching predictions', () {
    final predicted = List<int>.of(answers);
    predicted[1] = (predicted[1] + 1) % 4;
    predicted[8] = (predicted[8] + 1) % 4;
    expect(MindDuelCodec.score(answers, predicted), 48);
  });

  test('rejects duplicate question IDs and invalid answers', () {
    final duplicateQuestions = List<QuizQuestion>.of(questions);
    duplicateQuestions[49] = duplicateQuestions[0];
    expect(
      () => MindDuelCodec.encode(duplicateQuestions, answers),
      throwsArgumentError,
    );
    final invalidAnswers = List<int>.of(answers);
    invalidAnswers[49] = 4;
    expect(
      () => MindDuelCodec.encode(questions, invalidAnswers),
      throwsArgumentError,
    );
  });
}
