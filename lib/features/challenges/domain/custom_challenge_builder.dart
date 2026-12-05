import 'package:mindmatch/features/quiz/domain/models/quiz_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';

/// Builds a challenge from catalog packs while enforcing MM1's supported sizes.
abstract final class CustomChallengeBuilder {
  static List<QuizQuestion>? buildQuestions(Set<String> packIds) {
    if (!const {1, 2, 4}.contains(packIds.length)) return null;
    final selected = quizPacks.where((pack) => packIds.contains(pack.id));
    if (selected.length != packIds.length) return null;

    final questions = selected.expand((pack) => pack.questions).toList(growable: false);
    if (!const {7, 14, 28}.contains(questions.length)) return null;
    final ids = questions.map((question) => question.id).toSet();
    if (ids.length != questions.length) return null;
    return questions;
  }
}
