import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_identity_questions.dart';
import 'package:mindmatch/features/quiz/domain/models/step05_assessment_catalog.dart';
import 'package:mindmatch/features/challenges/data/challenge_codec.dart';

void main() {
  test('question library contains 124 uniquely identified questions', () {
    expect(mindMatchQuestions, hasLength(124));
    expect(mindMatchQuestions.map((question) => question.id).toSet(), hasLength(124));
  });

  test('each themed pack resolves to valid questions', () {
    expect(quizPacks, hasLength(22));
    for (final pack in quizPacks) {
      expect(pack.questions, hasLength(pack.id == 'personality' ? 80 : pack.id == 'friendship' || pack.id == 'hobbies' || pack.id == 'reading' ? 14 : const {'emotional_intelligence','professional_interests','philosophy'}.contains(pack.id) ? 30 : 7));
      expect(pack.questions.every((question) => mindMatchQuestions.contains(question) || personalityLabQuestions.contains(question) || personalityIdentityExtraQuestions.contains(question) || emotionalIntelligenceQuestions.contains(question) || professionalInterestsQuestions.contains(question) || philosophyQuestions.contains(question)), isTrue);
    }
  });

  test('STEP 05 exposes three separate 30-question assessments', () {
    final expected = {
      'emotional_intelligence': 'ei_',
      'professional_interests': 'pi_',
      'philosophy': 'ph_',
    };
    for (final entry in expected.entries) {
      final pack = quizPacks.firstWhere((item) => item.id == entry.key);
      expect(pack.questions, hasLength(30));
      expect(pack.questions.map((question) => question.id).toSet(), hasLength(30));
      expect(pack.questions.every((question) => question.id.startsWith(entry.value)), isTrue);
      expect(pack.questions.every((question) => question.options.length == 4), isTrue);
    }
    expect(philosophyCurrents, hasLength(10));
  });

  test('Personality Lab exposes five focused assessments', () {
    final labPacks = quizPacks.where((pack) =>
      const {'personality', 'thinking', 'emotional', 'logic', 'creative'}.contains(pack.id)).toList();
    expect(labPacks, hasLength(5));
    expect(labPacks.map((pack) => pack.questions.length), equals([80, 7, 7, 7, 7]));
    expect(labPacks.map((pack) => pack.id).toSet(), hasLength(5));
    for (final pack in labPacks) {
      expect(pack.questions.map((question) => question.id).toSet(), hasLength(pack.id == 'personality' ? 80 : 7));
      expect(pack.questions.every((question) => personalityLabQuestions.contains(question) || personalityIdentityExtraQuestions.contains(question)), isTrue);
    }
  });


  test('hobby and reading discovery packs resolve to fourteen unique questions', () {
    for (final id in ['hobbies', 'reading']) {
      final pack = quizPacks.firstWhere((item) => item.id == id);
      expect(pack.questions, hasLength(14));
      expect(pack.questions.map((question) => question.id).toSet(), hasLength(14));
      expect(pack.questions.every((question) =>
        mindMatchQuestions.contains(question) || personalityLabQuestions.contains(question)), isTrue);
    }
    final hobby = quizPacks.firstWhere((item) => item.id == 'hobbies');
    expect(hobby.questions.map((question) => question.id),
      containsAll(['playlist', 'gift', 'weekendplan', 'foodmood', 'roadtrip', 'createformat', 'gameworld', 'hobby_outdoors', 'hobby_learning', 'hobby_collect', 'hobby_weekend', 'hobby_create', 'hobby_group', 'hobby_motivation']));
    final reading = quizPacks.firstWhere((item) => item.id == 'reading');
    expect(reading.questions.take(7).every((question) => question.id.startsWith('t_')), isTrue);
    expect(reading.questions.skip(7).every((question) => question.id.startsWith('read_')), isTrue);
    for (final question in reading.questions) {
      expect(localizedPersonalityLabQuestion(question, 'ar').prompt, isNot(question.prompt));
      expect(localizedPersonalityLabQuestion(question, 'fr').prompt, isNot(question.prompt));
    }
  });

  test('hobby and reading assessments return reflective result profiles', () {
    for (final id in ['hobbies', 'reading']) {
      final result = assessPersonalityLab(id, List<int>.generate(14, (index) => index % 4));
      expect(result.titleKey, id == 'hobbies' ? 'labHobbyTitle' : 'labReadingTitle');
      expect(result.descriptionKey, id == 'hobbies' ? 'labHobbyDesc' : 'labReadingDesc');
    }
  });

  test('every question has four choices and complete Arabic/French translations', () {
    for (final question in mindMatchQuestions) {
      expect(question.options, hasLength(4), reason: question.id);
      final arabic = localizedQuestion(question, 'ar');
      final french = localizedQuestion(question, 'fr');
      expect(arabic.prompt, isNot(question.prompt), reason: 'Arabic: ${question.id}');
      expect(french.prompt, isNot(question.prompt), reason: 'French: ${question.id}');
      expect(arabic.options, hasLength(4), reason: 'Arabic options: ${question.id}');
      expect(french.options, hasLength(4), reason: 'French options: ${question.id}');
      expect(arabic.options, everyElement(isNotEmpty), reason: 'Arabic options: ${question.id}');
      expect(french.options, everyElement(isNotEmpty), reason: 'French options: ${question.id}');
    }
  });

  test('core packs remain protocol-compatible and bonus questions join rotating rounds', () {
    final packedIds = quizPacks.expand((pack) => pack.questionIds).toSet();
    expect(packedIds, hasLength(303));
    expect(quizPacks.expand((pack) => pack.questions.map((question) => question.id)).every(packedIds.contains), isTrue);
    expect(mindMatchQuestions.map((question) => question.id).toSet(), hasLength(124));
    final bonusIds = mindMatchQuestions.map((question) => question.id).where((id) => !packedIds.contains(id)).toSet();
    expect(bonusIds, hasLength(19));
    expect(bonusIds, containsAll(bonusMindMatchQuestions.map((question) => question.id).where((id) => !packedIds.contains(id))));
  });

  test('deep friendship pack is localized and round-trips through friend challenge codes', () {
    final pack = quizPacks.firstWhere((item) => item.id == 'friendship');
    expect(pack.questions, hasLength(14));
    expect(pack.questions.every((question) => question.id.startsWith('df_')), isTrue);
    expect(pack.questions.map((question) => question.id).toSet(), hasLength(14));
    for (final question in pack.questions) {
      expect(localizedQuestion(question, 'ar').prompt, isNot(question.prompt));
      expect(localizedQuestion(question, 'fr').prompt, isNot(question.prompt));
    }

    final answers = List<int>.generate(pack.questions.length, (index) => index % 4);
    final code = ChallengeCodec.encode(
      answers,
      questionIds: pack.questions.map((question) => question.id).toList(),
    );
    final decoded = ChallengeCodec.decode(code, expectedQuestions: 14);
    expect(decoded.answers, answers);
    expect(decoded.questionIds, pack.questions.map((question) => question.id).toList());
  });


  test('deep friendship questions stay exclusive to the dedicated assessment', () {
    expect(quickMixQuestions(seed: 7).every((question) => !question.id.startsWith('df_')), isTrue);
    expect(marathonQuestions(seed: 9).every((question) => !question.id.startsWith('df_')), isTrue);
    expect(dailyQuestions(DateTime(2026, 12, 11)).every((question) => !question.id.startsWith('df_')), isTrue);
  });

  test('daily challenge is stable for a date and contains fourteen unique questions', () {
    final date = DateTime(2026, 11, 24);
    final first = dailyQuestions(date);
    final second = dailyQuestions(date);
    expect(first, hasLength(14));
    expect(first.map((question) => question.id).toList(), second.map((question) => question.id).toList());
    expect(first.map((question) => question.id).toSet(), hasLength(14));
  });

  test('daily challenge rotates across consecutive dates', () {
    final today = dailyQuestions(DateTime(2026, 11, 24)).map((question) => question.id).toSet();
    final tomorrow = dailyQuestions(DateTime(2026, 11, 25)).map((question) => question.id).toSet();
    expect(today, isNot(equals(tomorrow)));
  });

  test('quick mix is a repeatable seven-question unique round', () {
    final first = quickMixQuestions(seed: 42);
    final second = quickMixQuestions(seed: 42);
    expect(first, hasLength(7));
    expect(first.map((question) => question.id).toSet(), hasLength(7));
    expect(first.map((question) => question.id).toList(),
        second.map((question) => question.id).toList());
    expect(mindMatchQuestions, hasLength(124));
  });

  test('Mind Duel is a repeatable fifty-question round with no duplicate IDs', () {
    final first = mindDuelQuestions(seed: 120);
    final second = mindDuelQuestions(seed: 120);
    expect(first, hasLength(50));
    expect(first.map((question) => question.id).toSet(), hasLength(50));
    expect(first.map((question) => question.id).toList(),
        second.map((question) => question.id).toList());
    expect(first.every((question) => !question.id.startsWith('df_')), isTrue);
  });

  test('marathon is a repeatable 28-question unique round', () {
    final first = marathonQuestions(seed: 84);
    final second = marathonQuestions(seed: 84);
    expect(first, hasLength(28));
    expect(first.map((question) => question.id).toSet(), hasLength(28));
    expect(first.map((question) => question.id).toList(),
        second.map((question) => question.id).toList());
    expect(first.every(mindMatchQuestions.contains), isTrue);
  });
}
