import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class StoryCopy {
  const StoryCopy(this.en, this.ar, this.fr);
  final String en;
  final String ar;
  final String fr;
  String forLanguage(String language) =>
      language == 'ar' ? ar : language == 'fr' ? fr : en;
}

class StoryChoice {
  const StoryChoice({
    required this.id,
    required this.title,
    required this.detail,
    required this.nextNodeId,
    required this.consequences,
  });
  final String id;
  final StoryCopy title;
  final StoryCopy detail;
  final String nextNodeId;
  final Set<String> consequences;
}

class StoryNode {
  const StoryNode({
    required this.id,
    required this.title,
    required this.body,
    required this.choices,
    this.dialogue = const StoryCopy('', '', ''),
  });
  final String id;
  final StoryCopy title;
  final StoryCopy body;
  final List<StoryChoice> choices;
  final StoryCopy dialogue;
}

class StoryDefinition {
  const StoryDefinition({
    required this.id,
    required this.title,
    required this.intro,
    required this.startNodeId,
    required this.nodes,
    required this.endings,
    this.characters = const [],
    this.illustrationPrompts = const [],
    this.reportFocus = '',
  });
  final String id;
  final StoryCopy title;
  final StoryCopy intro;
  final String startNodeId;
  final Map<String, StoryNode> nodes;
  final Map<String, StoryCopy> endings;
  final List<String> characters;
  final List<String> illustrationPrompts;
  final String reportFocus;
}

const lastTrainStory = StoryDefinition(
  id: 'last_train_v2',
  title: StoryCopy('The Last Train', 'القطار الأخير', 'Le dernier train'),
  intro: StoryCopy(
    'A quiet station. A train that should not be here. Three decisions will shape what happens next.',
    'محطة هادئة وقطار لا يفترض أن يكون هنا. ثلاثة قرارات ستحدد ما سيحدث بعد ذلك.',
    'Une gare silencieuse et un train qui ne devrait pas être là. Trois décisions façonneront la suite.',
  ),
  startNodeId: 'arrival',
  nodes: {
    'arrival': StoryNode(
      id: 'arrival',
      title: StoryCopy('A message or a map?', 'رسالة أم خريطة؟', 'Un message ou une carte ?'),
      body: StoryCopy(
        'An envelope rests on a bench. The conductor is studying a route map with one unnamed stop.',
        'يوجد ظرف على المقعد، بينما يتفحص المراقب خريطة طريق تتضمن محطة بلا اسم.',
        'Une enveloppe repose sur un banc. Le contrôleur étudie une carte où figure un arrêt sans nom.',
      ),
      choices: [
        StoryChoice(
          id: 'inspect_envelope',
          title: StoryCopy('Inspect the envelope', 'افحص الظرف', 'Examiner l’enveloppe'),
          detail: StoryCopy('Look for the person and meaning behind the message.', 'ابحث عن صاحب الرسالة ومعناها.', 'Chercher l’auteur et le sens du message.'),
          nextNodeId: 'envelope',
          consequences: {'curiosity', 'personal_connection'},
        ),
        StoryChoice(
          id: 'ask_conductor',
          title: StoryCopy('Speak to the conductor', 'تحدث إلى المراقب', 'Parler au contrôleur'),
          detail: StoryCopy('Understand the route before making a commitment.', 'افهم الطريق قبل اتخاذ القرار.', 'Comprendre le trajet avant de décider.'),
          nextNodeId: 'conductor',
          consequences: {'caution', 'information_seeking'},
        ),
      ],
    ),
    'envelope': StoryNode(
      id: 'envelope',
      title: StoryCopy('A familiar name', 'اسم مألوف', 'Un nom familier'),
      body: StoryCopy(
        'The note is from an old friend. It says the train can take you somewhere you have been avoiding.',
        'الرسالة من صديق قديم، وتقول إن القطار قد يأخذك إلى مكان كنت تتجنب مواجهته.',
        'Le mot vient d’un vieil ami. Il dit que le train peut t’emmener là où tu évites d’aller.',
      ),
      choices: [
        StoryChoice(
          id: 'board_train',
          title: StoryCopy('Board the train', 'اصعد إلى القطار', 'Monter dans le train'),
          detail: StoryCopy('Accept the invitation and face the unknown.', 'اقبل الدعوة وواجه المجهول.', 'Accepter l’invitation et affronter l’inconnu.'),
          nextNodeId: 'final_choice',
          consequences: {'boldness', 'openness'},
        ),
        StoryChoice(
          id: 'stay_platform',
          title: StoryCopy('Stay on the platform', 'ابقَ في المحطة', 'Rester sur le quai'),
          detail: StoryCopy('Find out who sent the note before leaving.', 'اعرف من أرسل الرسالة قبل الرحيل.', 'Découvrir qui a envoyé le mot avant de partir.'),
          nextNodeId: 'final_choice',
          consequences: {'care', 'patience'},
        ),
      ],
    ),
    'conductor': StoryNode(
      id: 'conductor',
      title: StoryCopy('The unlisted destination', 'الوجهة غير المدرجة', 'La destination inconnue'),
      body: StoryCopy(
        'The conductor explains that the unnamed stop is real, but its purpose is known only to those who reach it.',
        'يوضح المراقب أن المحطة المجهولة حقيقية، لكن سبب وجودها لا يعرفه إلا من يصل إليها.',
        'Le contrôleur explique que l’arrêt existe, mais que seuls ceux qui l’atteignent en connaissent le but.',
      ),
      choices: [
        StoryChoice(
          id: 'trust_route',
          title: StoryCopy('Trust the route', 'ثق بالطريق', 'Faire confiance au trajet'),
          detail: StoryCopy('Continue despite incomplete information.', 'تابع رغم نقص المعلومات.', 'Continuer malgré les informations incomplètes.'),
          nextNodeId: 'final_choice',
          consequences: {'trust', 'exploration'},
        ),
        StoryChoice(
          id: 'request_details',
          title: StoryCopy('Ask for more details', 'اطلب مزيداً من التفاصيل', 'Demander plus de détails'),
          detail: StoryCopy('Seek clarity before deciding.', 'اطلب الوضوح قبل اتخاذ القرار.', 'Chercher la clarté avant de décider.'),
          nextNodeId: 'final_choice',
          consequences: {'analysis', 'caution'},
        ),
      ],
    ),
    'final_choice': StoryNode(
      id: 'final_choice',
      title: StoryCopy('The last moment', 'اللحظة الأخيرة', 'Le dernier instant'),
      body: StoryCopy(
        'The doors begin to close. A traveller nearby asks for help with a small case. You have one final decision.',
        'بدأت الأبواب تُغلق. يطلب منك مسافر قريب المساعدة في حقيبة صغيرة. أمامك قرار أخير.',
        'Les portes commencent à se fermer. Un voyageur demande de l’aide avec une petite valise. Il reste une dernière décision.',
      ),
      choices: [
        StoryChoice(
          id: 'help_traveller',
          title: StoryCopy('Help the traveller', 'ساعد المسافر', 'Aider le voyageur'),
          detail: StoryCopy('Put another person’s immediate need first.', 'قدّم حاجة شخص آخر في هذه اللحظة.', 'Faire passer le besoin immédiat d’autrui en premier.'),
          nextNodeId: 'ending_help',
          consequences: {'empathy', 'responsibility'},
        ),
        StoryChoice(
          id: 'keep_promise',
          title: StoryCopy('Keep your plan', 'التزم بخطتك', 'Suivre ton plan'),
          detail: StoryCopy('Protect the commitment you already made.', 'حافظ على الالتزام الذي اتخذته.', 'Respecter l’engagement déjà pris.'),
          nextNodeId: 'ending_plan',
          consequences: {'commitment', 'focus'},
        ),
      ],
    ),
  },
  endings: {
    'ending_help': StoryCopy(
      'The train leaves without you. You help the traveller reach a nearby shelter, where you discover that the journey was also about noticing who needed you along the way.',
      'يغادر القطار من دونك. تساعد المسافر على الوصول إلى مأوى قريب، وتكتشف أن الرحلة كانت أيضاً فرصة لملاحظة من يحتاج إليك.',
      'Le train part sans toi. Tu aides le voyageur à rejoindre un refuge proche et comprends que le voyage consistait aussi à remarquer ceux qui avaient besoin de toi.',
    ),
    'ending_plan': StoryCopy(
      'You board just in time. The journey is uncertain, but you kept faith with the decision you made. At the final stop, a new chapter is waiting.',
      'تصعد في اللحظة الأخيرة. الرحلة غير مؤكدة، لكنك حافظت على قرارك. وفي المحطة الأخيرة ينتظرك فصل جديد.',
      'Tu montes juste à temps. Le voyage reste incertain, mais tu as respecté ta décision. Un nouveau chapitre t’attend au dernier arrêt.',
    ),
  },
);

class StoryPathProgress {
  const StoryPathProgress({
    required this.storyId,
    required this.nodeId,
    this.choiceIds = const [],
    this.consequences = const {},
    this.endingId,
    this.completed = false,
    this.updatedAt,
  });

  final String storyId;
  final String nodeId;
  final List<String> choiceIds;
  final Set<String> consequences;
  final String? endingId;
  final bool completed;
  final DateTime? updatedAt;

  Map<String, Object?> toJson() => {
    'storyId': storyId,
    'nodeId': nodeId,
    'choiceIds': choiceIds,
    'consequences': consequences.toList(),
    'endingId': endingId,
    'completed': completed,
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory StoryPathProgress.fromJson(Map<String, dynamic> json) => StoryPathProgress(
    storyId: json['storyId'] is String ? json['storyId'] as String : '',
    nodeId: json['nodeId'] is String ? json['nodeId'] as String : '',
    choiceIds: (json['choiceIds'] as List? ?? const []).whereType<String>().toList(),
    consequences: (json['consequences'] as List? ?? const []).whereType<String>().toSet(),
    endingId: json['endingId'] is String ? json['endingId'] as String : null,
    completed: json['completed'] == true,
    updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
  );
}

/// Local-first story engine. Every choice is persisted before the next scene is shown.
class StoryPathEngine {
  StoryPathEngine._();
  static final instance = StoryPathEngine._();

  Future<File> _file(String storyId) async {
    final directory = await getApplicationDocumentsDirectory();
    final safeId = storyId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return File('${directory.path}/mindmatch-story-$safeId.json');
  }

  Future<StoryPathProgress?> load(String storyId) async {
    try {
      final file = await _file(storyId);
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return null;
      final progress = StoryPathProgress.fromJson(decoded);
      return progress.storyId == storyId ? progress : null;
    } catch (_) {
      return null;
    }
  }

  Future<StoryPathProgress> start(StoryDefinition story) async {
    final progress = StoryPathProgress(
      storyId: story.id,
      nodeId: story.startNodeId,
      updatedAt: DateTime.now(),
    );
    await _save(progress);
    return progress;
  }

  Future<StoryPathProgress> choose(
    StoryDefinition story,
    StoryPathProgress progress,
    StoryChoice choice,
  ) async {
    if (progress.completed || progress.storyId != story.id) return progress;
    final node = story.nodes[progress.nodeId];
    if (node == null || !node.choices.any((item) => item.id == choice.id)) return progress;
    final next = StoryPathProgress(
      storyId: story.id,
      nodeId: choice.nextNodeId,
      choiceIds: [...progress.choiceIds, choice.id],
      consequences: {...progress.consequences, ...choice.consequences},
      endingId: story.endings.containsKey(choice.nextNodeId) ? choice.nextNodeId : null,
      completed: story.endings.containsKey(choice.nextNodeId),
      updatedAt: DateTime.now(),
    );
    await _save(next);
    return next;
  }

  Future<void> clear(String storyId) async {
    final current = await load(storyId);
    if (current == null) return;
    try {
      final file = await _file(storyId);
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }

  Future<void> _save(StoryPathProgress progress) async {
    try {
      final file = await _file(progress.storyId);
      final temporary = File('${file.path}.tmp');
      await temporary.writeAsString(jsonEncode(progress.toJson()), flush: true);
      if (await file.exists()) await file.delete();
      await temporary.rename(file.path);
    } catch (_) {
      // The story remains playable in memory if local persistence is unavailable.
    }
  }
}
