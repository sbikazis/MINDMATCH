import 'dart:math';

import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_catalog.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_identity_questions.dart';
import 'package:mindmatch/features/quiz/domain/models/step05_assessment_catalog.dart';

class QuizPack {
  const QuizPack({required this.id, required this.titleKey, required this.descriptionKey, required this.icon, required this.questionIds});
  final String id;
  final String titleKey;
  final String descriptionKey;
  final String icon;
  final List<String> questionIds;

  List<QuizQuestion> get questions => questionIds.map((id) {
    final core = mindMatchQuestions.where((q) => q.id == id);
    if (core.isNotEmpty) return core.first;
    final lab = personalityLabQuestions.where((q) => q.id == id);
    if (lab.isNotEmpty) return lab.first;
    final identity = personalityIdentityExtraQuestions.where((q) => q.id == id);
    if (identity.isNotEmpty) return identity.first;
    return [...emotionalIntelligenceQuestions, ...professionalInterestsQuestions, ...philosophyQuestions].firstWhere((q) => q.id == id);
  }).toList(growable: false);
}

final quizPacks = <QuizPack>[

  QuizPack(id:'emotional_intelligence',titleKey:'packEI30',descriptionKey:'packEI30Desc',icon:'💠',questionIds:List<String>.generate(30,(i)=>'ei_${(i+1).toString().padLeft(2,'0')}')),
  QuizPack(id:'professional_interests',titleKey:'packCareer30',descriptionKey:'packCareer30Desc',icon:'🧭',questionIds:List<String>.generate(30,(i)=>'pi_${(i+1).toString().padLeft(2,'0')}')),
  QuizPack(id:'philosophy',titleKey:'packPhilosophy30',descriptionKey:'packPhilosophy30Desc',icon:'📜',questionIds:List<String>.generate(30,(i)=>'ph_${(i+1).toString().padLeft(2,'0')}')),

  QuizPack(id:'personality',titleKey:'packPersonality',descriptionKey:'packPersonalityDesc',icon:'◈',questionIds:personalityIdentityQuestionIds),
  QuizPack(id:'thinking',titleKey:'packThinking',descriptionKey:'packThinkingDesc',icon:'⌘',questionIds:['t_problem','t_evidence','t_pattern','t_idea','t_decision','t_learning','t_unknown']),
  QuizPack(id:'emotional',titleKey:'packEmotional',descriptionKey:'packEmotionalDesc',icon:'◇',questionIds:['e_friend','e_conflict','e_stress','e_boundary','e_feedback','e_support','e_apology']),
  QuizPack(id:'logic',titleKey:'packLogic',descriptionKey:'packLogicDesc',icon:'∑',questionIds:['l_sequence','l_deduction','l_math','l_order','l_letters','l_probability','l_machines']),
  QuizPack(id:'creative',titleKey:'packCreative',descriptionKey:'packCreativeDesc',icon:'✧',questionIds:['c_blank','c_constraint','c_block','c_collab','c_object','c_inspire','c_finish']),
  QuizPack(id:'friendship',titleKey:'packFriendship',descriptionKey:'packFriendshipDesc',icon:'🤝',questionIds:['df_meaning','df_identity','df_truth','df_privacy','df_loyalty','df_conflict','df_apology','df_boundary','df_support','df_moral','df_success','df_difference','df_future','df_legacy']),
  QuizPack(id:'deep',titleKey:'packDeep',descriptionKey:'packDeepDesc',icon:'🌙',questionIds:['mirror','rewind','memory2','future','fear','truth','secretwish']),
  QuizPack(id:'chaos',titleKey:'packChaos',descriptionKey:'packChaosDesc',icon:'⚡',questionIds:['mystery','plot','thoughts','midnight','power','risk','risk2']),
  QuizPack(id:'social',titleKey:'packSocial',descriptionKey:'packSocialDesc',icon:'🎭',questionIds:['socialbattery','jealousy','lead','argument','creative','weekend','time']),
  QuizPack(id:'lifestyle',titleKey:'packLifestyle',descriptionKey:'packLifestyleDesc',icon:'🎧',questionIds:['roadtrip','foodmood','playlist','gift','grouptrip','textstyle','weekendplan']),
  QuizPack(id:'ambition',titleKey:'packAmbition',descriptionKey:'packAmbitionDesc',icon:'🚀',questionIds:['dreamjob','secretproject','challenge','reset','inspiration','proudmoment','learning']),
  QuizPack(id:'imagination',titleKey:'packImagination',descriptionKey:'packImaginationDesc',icon:'🪐',questionIds:['timeportal','alien','detective','impossible','gameworld','treasure','firstimpression']),
  QuizPack(id:'connection',titleKey:'packConnection',descriptionKey:'packConnectionDesc',icon:'💜',questionIds:['conflictrepair','boundaries','supportstyle','appreciation','trustbuild','forgiveness','celebration']),

  QuizPack(id:'teamwork',titleKey:'packTeamwork',descriptionKey:'packTeamworkDesc',icon:'🧩',questionIds:['teamrole','teamcredit','teamconflict','teamdeadline','teamtrust','teamidea','teamwin']),
  QuizPack(id:'creativity',titleKey:'packCreativity',descriptionKey:'packCreativityDesc',icon:'🎨',questionIds:['createblank','createblock','createinspire','createcollab','createfailure','createformat','createlegacy']),
  QuizPack(id:'travel',titleKey:'packTravel',descriptionKey:'packTravelDesc',icon:'🧭',questionIds:['travelpace','travelbag','travelplan','travelcompanion','travelmemory','travelculture','travelreturn']),
  QuizPack(id:'digital',titleKey:'packDigital',descriptionKey:'packDigitalDesc',icon:'📱',questionIds:['digitalbreak','digitalshare','digitalprivacy','digitalcreate','digitalnoise','digitallearn','digitalfuture']),
  QuizPack(id:'hobbies',titleKey:'packHobbies',descriptionKey:'packHobbiesDesc',icon:'🎨',questionIds:['playlist','gift','weekendplan','foodmood','roadtrip','createformat','gameworld','hobby_outdoors','hobby_learning','hobby_collect','hobby_weekend','hobby_create','hobby_group','hobby_motivation']),
  QuizPack(id:'reading',titleKey:'packReading',descriptionKey:'packReadingDesc',icon:'📚',questionIds:['t_problem','t_evidence','t_pattern','t_idea','t_decision','t_learning','t_unknown','read_genre','read_format','read_question','read_character','read_learn','read_reflect','read_habit']),
];

/// A short, varied solo round drawn from the full catalogue.
/// Supplying [seed] makes the selection repeatable for tests and previews.
List<QuizQuestion> quickMixQuestions({int? seed}) {
  final available = mindMatchQuestions.where((question) => !question.id.startsWith('df_')).toList(growable: false);
  final shuffled = List<QuizQuestion>.of(available)..shuffle(Random(seed));
  return shuffled.take(7).toList(growable: false);
}

/// A longer solo session with 28 distinct questions from the whole library.
/// A seed can be supplied to make a round reproducible in tests.
List<QuizQuestion> marathonQuestions({int? seed}) {
  final available = mindMatchQuestions.where((question) => !question.id.startsWith('df_')).toList(growable: false);
  final shuffled = List<QuizQuestion>.of(available)..shuffle(Random(seed));
  return shuffled.take(28).toList(growable: false);
}

List<QuizQuestion> dailyQuestions(DateTime date) {
  final dayNumber = DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(2024, 1, 1)).inDays;
  final available = mindMatchQuestions.where((question) => !question.id.startsWith('df_')).toList(growable: false);
  final start = (dayNumber * 11) % available.length;
  return List<QuizQuestion>.generate(14, (index) => available[(start + index) % available.length], growable: false);
}


/// A full 50-question Mind Duel round, sampled without repeating question IDs.
/// A seed may be supplied to reproduce the same round on both devices.
List<QuizQuestion> mindDuelQuestions({int? seed}) {
  final available = mindMatchQuestions
      .where((question) => !question.id.startsWith('df_'))
      .toList(growable: false);
  if (available.length < 50) {
    throw StateError('Mind Duel requires at least 50 available questions.');
  }
  final shuffled = List<QuizQuestion>.of(available)..shuffle(Random(seed));
  return List<QuizQuestion>.unmodifiable(shuffled.take(50));
}
