import 'dart:math';

import 'package:mindmatch/features/quiz/domain/models/quiz_question.dart';

class QuizPack {
  const QuizPack({required this.id, required this.titleKey, required this.descriptionKey, required this.icon, required this.questionIds});
  final String id;
  final String titleKey;
  final String descriptionKey;
  final String icon;
  final List<String> questionIds;

  List<QuizQuestion> get questions => questionIds.map((id) => mindMatchQuestions.firstWhere((q) => q.id == id)).toList(growable: false);
}

const quizPacks = <QuizPack>[
  QuizPack(id:'personality',titleKey:'packPersonality',descriptionKey:'packPersonalityDesc',icon:'◈',questionIds:['socialbattery','lead','firstmove','weekend','time','jealousy','teamrole']),
  QuizPack(id:'thinking',titleKey:'packThinking',descriptionKey:'packThinkingDesc',icon:'⌘',questionIds:['detective','truth','teamidea','challenge','learning','risk','future']),
  QuizPack(id:'emotional',titleKey:'packEmotional',descriptionKey:'packEmotionalDesc',icon:'◇',questionIds:['conflictrepair','supportstyle','trustbuild','boundaries','appreciation','forgiveness','secret']),
  QuizPack(id:'friendship',titleKey:'packFriendship',descriptionKey:'packFriendshipDesc',icon:'🤝',questionIds:['betrayal','firstmove','secret','loyalty','romance','island','choice']),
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
];

/// A short, varied solo round drawn from the full catalogue.
/// Supplying [seed] makes the selection repeatable for tests and previews.
List<QuizQuestion> quickMixQuestions({int? seed}) {
  final shuffled = List<QuizQuestion>.of(mindMatchQuestions)
    ..shuffle(Random(seed));
  return shuffled.take(7).toList(growable: false);
}

/// A longer solo session with 28 distinct questions from the whole library.
/// A seed can be supplied to make a round reproducible in tests.
List<QuizQuestion> marathonQuestions({int? seed}) {
  final shuffled = List<QuizQuestion>.of(mindMatchQuestions)
    ..shuffle(Random(seed));
  return shuffled.take(28).toList(growable: false);
}

List<QuizQuestion> dailyQuestions(DateTime date) {
  final dayNumber = DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(2024, 1, 1)).inDays;
  final start = (dayNumber * 11) % mindMatchQuestions.length;
  return List<QuizQuestion>.generate(14, (index) => mindMatchQuestions[(start + index) % mindMatchQuestions.length], growable:false);
}
