import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/challenges/data/mind_duel_codec.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';

void main() {
  const questions = [
    QuizQuestion(id: 'q1', prompt: 'Q1', options: ['A','B','C','D'], category: 'TEST'),
    QuizQuestion(id: 'q2', prompt: 'Q2', options: ['A','B','C','D'], category: 'TEST'),
    QuizQuestion(id: 'q3', prompt: 'Q3', options: ['A','B','C','D'], category: 'TEST'),
    QuizQuestion(id: 'q4', prompt: 'Q4', options: ['A','B','C','D'], category: 'TEST'),
    QuizQuestion(id: 'q5', prompt: 'Q5', options: ['A','B','C','D'], category: 'TEST'),
  ];
  test('MD1 invitation round-trips five stable question IDs and answers', () {
    final code = MindDuelCodec.encode(questions, [0, 1, 2, 3, 0]);
    final decoded = MindDuelCodec.decode(code, questions);
    expect(decoded.questions.map((q) => q.id), questions.map((q) => q.id));
    expect(decoded.answers, [0, 1, 2, 3, 0]);
  });
  test('MD1 remains separate from MM1', () {
    final code = MindDuelCodec.encode(questions, [0, 1, 2, 3, 0]);
    expect(code.startsWith('MD1-'), isTrue);
    expect(() => MindDuelCodec.decode('MD1-', questions), throwsFormatException);
  });
  test('score returns correct prediction count', () {
    expect(MindDuelCodec.score([0,1,2,3,0], [0,3,2,1,0]), 3);
  });
  test('rejects duplicate question IDs and invalid answers', () {
    expect(() => MindDuelCodec.encode([questions[0], questions[0], ...questions.skip(2)], [0,1,2,3,0]), throwsArgumentError);
    expect(() => MindDuelCodec.encode(questions, [0,1,2,3,4]), throwsArgumentError);
  });
}
