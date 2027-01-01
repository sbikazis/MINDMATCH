import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_identity_questions.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_identity_profiles.dart';

void main() {
  test('Personality Lab contains the full assessment catalogue and 80 unique identity questions', () {
    expect(personalityLabQuestions, hasLength(44));
    expect(personalityIdentityExtraQuestions, hasLength(64));
    final completeCatalog = [...personalityLabQuestions, ...personalityIdentityExtraQuestions];
    expect(completeCatalog, hasLength(108));
    expect(completeCatalog.map((question) => question.id).toSet(), hasLength(108));
    expect(personalityLabQuestions.where((question) => question.id.startsWith('p_')), hasLength(16));
    expect(personalityLabQuestions.where((question) => question.id.startsWith('t_')), hasLength(7));
    expect(personalityLabQuestions.where((question) => question.id.startsWith('e_')), hasLength(7));
    expect(personalityLabQuestions.where((question) => question.id.startsWith('l_')), hasLength(7));
    expect(personalityLabQuestions.where((question) => question.id.startsWith('c_')), hasLength(7));
    for (final question in personalityLabQuestions) {
      expect(question.options, hasLength(4), reason: question.id);
    }
  });

  test('all Personality Lab questions have complete Arabic and French versions', () {
    for (final question in personalityLabQuestions.where((question) => !question.id.startsWith('pi_'))) {
      for (final language in ['ar', 'fr']) {
        final localized = localizedPersonalityLabQuestion(question, language);
        expect(localized.prompt, isNot(question.prompt), reason: '${question.id} / $language');
        expect(localized.options, hasLength(4), reason: question.id);
        expect(localized.options, everyElement(isNotEmpty), reason: question.id);
      }
    }
  });

  test('personality pattern scoring returns the expected four-letter preferences', () {
    expect(assessPersonalityLab('personality', List.filled(80, 0)).typeCode, 'ESTJ');
    expect(assessPersonalityLab('personality', List.filled(80, 3)).typeCode, 'INFP');
  });

  test('personality assessment can return all sixteen four-letter combinations', () {
    final codes = <String>{};
    for (var mask = 0; mask < 16; mask++) {
      final answers = List<int>.generate(80, (index) =>
        ((mask >> (index ~/ 20)) & 1) == 0 ? 0 : 3);
      codes.add(assessPersonalityLab('personality', answers).typeCode!);
    }
    expect(codes, hasLength(16));
  });

  test('the identity assessment contains eight facets of ten questions each', () {
    expect(personalityIdentityQuestionIds, hasLength(80));
    expect(personalityIdentityQuestionIds.toSet(), hasLength(80));
    expect(personalityIdentityQuestionIds.every((id) => [...personalityLabQuestions, ...personalityIdentityExtraQuestions].any((question) => question.id == id)), isTrue);
    expect(personalityIdentityProfiles, hasLength(16));
  });

  test('thinking assessment maps answer patterns to distinct reflection profiles', () {
    expect(assessPersonalityLab('thinking', List.filled(7, 0)).titleKey, 'labThinkingAnalyst');
    expect(assessPersonalityLab('thinking', List.filled(7, 2)).titleKey, 'labThinkingExplorer');
    expect(assessPersonalityLab('thinking', List.filled(7, 3)).titleKey, 'labThinkingInnovator');
  });

  test('emotional awareness assessment maps answer patterns to distinct profiles', () {
    expect(assessPersonalityLab('emotional', List.filled(7, 0)).titleKey, 'labEmotionalBuilder');
    expect(assessPersonalityLab('emotional', List.filled(7, 2)).titleKey, 'labEmotionalAware');
    expect(assessPersonalityLab('emotional', List.filled(7, 3)).titleKey, 'labEmotionalAttuned');
  });

  test('logic and creative assessments produce separate result profiles', () {
    expect(assessPersonalityLab('logic', [2,1,2,2,1,1,0]).titleKey, 'labLogicSharp');
    expect(assessPersonalityLab('logic', List.filled(7, 0)).titleKey, 'labLogicWarmup');
    expect(assessPersonalityLab('creative', List.filled(7, 0)).titleKey, 'labCreativePlanner');
    expect(assessPersonalityLab('creative', List.filled(7, 3)).titleKey, 'labCreativeExperimenter');
  });

  test('assessment scoring rejects incomplete and unknown assessment requests', () {
    expect(() => assessPersonalityLab('personality', [0, 1]), throwsArgumentError);
    expect(() => assessPersonalityLab('thinking', [0, 1]), throwsArgumentError);
    expect(() => assessPersonalityLab('unknown', List.filled(7, 0)), throwsArgumentError);
  });
}
