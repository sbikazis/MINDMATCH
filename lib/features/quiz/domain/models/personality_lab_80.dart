import 'package:flutter/material.dart';

/// An educational self-reflection inventory. It is not a clinical or diagnostic test.
class PersonalityLabQuestion {
  const PersonalityLabQuestion({
    required this.id,
    required this.dimension,
    required this.prompt,
    this.reverseScored = false,
  });

  final String id;
  final String dimension;
  final String prompt;
  final bool reverseScored;
}

class PersonalityLabDimension {
  const PersonalityLabDimension(this.id, this.title, this.description);
  final String id;
  final String title;
  final String description;
}

class PersonalityArchetype {
  const PersonalityArchetype({
    required this.id,
    required this.name,
    required this.tagline,
    required this.strengths,
    required this.growth,
    required this.color,
    required this.icon,
    required this.firstDimension,
    required this.secondDimension,
  });

  final String id, name, tagline, strengths, growth, icon;
  final Color color;
  final String firstDimension, secondDimension;
}

const personalityLabDimensions = <PersonalityLabDimension>[
  PersonalityLabDimension('connection', 'Social connection', 'How you engage, communicate and collaborate.'),
  PersonalityLabDimension('curiosity', 'Curiosity', 'How you explore unfamiliar ideas and experiences.'),
  PersonalityLabDimension('analysis', 'Analytical thinking', 'How you examine evidence, patterns and complex questions.'),
  PersonalityLabDimension('empathy', 'Empathy', 'How you notice perspectives, feelings and interpersonal needs.'),
  PersonalityLabDimension('adaptability', 'Adaptability', 'How you respond when plans or circumstances change.'),
  PersonalityLabDimension('structure', 'Organization', 'How you plan, prioritize and follow through.'),
  PersonalityLabDimension('creativity', 'Creative thinking', 'How you generate, combine and develop original ideas.'),
  PersonalityLabDimension('resilience', 'Steadiness', 'How you recover, learn and keep perspective through setbacks.'),
];

const _prompts = <String, List<String>>{
  'connection': [
    'I enjoy exchanging ideas with people who see things differently.',
    'I feel comfortable starting a conversation in a new group.',
    'I make an effort to include quieter people in group discussions.',
    'I prefer solving a shared challenge with other people.',
    'I can explain my thoughts clearly when working with a team.',
    'I usually ask questions to understand another person’s point of view.',
    'I enjoy building connections with people beyond my usual circle.',
    'I contribute actively when a group is deciding what to do.',
    'When working alone, I sometimes lose touch with what my team is doing.',
    'I make time to maintain relationships that matter to me.',
  ],
  'curiosity': [
    'I look for opportunities to learn about subjects I know little about.',
    'A surprising fact often leads me to ask several more questions.',
    'I enjoy exploring places or activities that are unfamiliar to me.',
    'I like understanding how everyday things work.',
    'I compare different sources before forming a view about a new topic.',
    'I am willing to revise an opinion when I discover new information.',
    'I enjoy asking questions that do not have an immediate answer.',
    'I connect ideas from subjects that seem unrelated.',
    'I rarely explore a topic unless it has an immediate practical use.',
    'I notice details that make me want to investigate further.',
  ],
  'analysis': [
    'I break a complicated problem into smaller questions.',
    'I look for evidence before accepting a confident claim.',
    'I compare possible explanations before choosing one.',
    'I notice when an argument relies on an unsupported assumption.',
    'I enjoy finding patterns in information.',
    'I test whether a solution works instead of relying only on intuition.',
    'I distinguish what I know from what I am guessing.',
    'I consider the long-term consequences of a decision.',
    'I tend to stick with my first conclusion even when new evidence appears.',
    'I try to define a problem precisely before solving it.',
  ],
  'empathy': [
    'I try to understand what someone might be feeling before responding.',
    'I notice when the mood in a group changes.',
    'I can listen without immediately trying to fix another person’s problem.',
    'I consider how my words may affect different people.',
    'I can disagree while still showing respect for another perspective.',
    'I ask what kind of support someone wants rather than assuming.',
    'I recognize that people may react differently to the same situation.',
    'I can acknowledge another person’s feelings without agreeing with every conclusion.',
    'I rarely make space for people who are being overlooked.',
    'I reflect on how my actions affect the people around me.',
  ],
  'adaptability': [
    'I can adjust when an unexpected change disrupts my plans.',
    'I am willing to try a different method when the first one fails.',
    'I can make progress even when every detail is not decided.',
    'I stay open to alternatives when new information appears.',
    'I can move between tasks when priorities change.',
    'I treat unfamiliar situations as opportunities to learn.',
    'I can revise a plan without feeling that the original effort was wasted.',
    'I find more than one possible route toward an important goal.',
    'I find it difficult to work with people whose working styles differ from mine.',
    'I remain flexible while keeping sight of what matters most.',
  ],
  'structure': [
    'I turn large goals into smaller steps.',
    'I keep track of commitments and important deadlines.',
    'I decide which task matters most before starting a busy day.',
    'I prepare what I need before beginning a project.',
    'I usually finish a task before moving to an unrelated one.',
    'I create routines that make important habits easier to maintain.',
    'I review my progress and adjust my next steps.',
    'I keep useful notes so I can return to an idea later.',
    'I often underestimate the time and effort a project will require.',
    'I make plans that are realistic rather than overly ambitious.',
  ],
  'creativity': [
    'I can imagine several different uses for an ordinary object.',
    'I enjoy combining familiar ideas in a new way.',
    'I often think of alternative approaches to a common problem.',
    'I like making rough prototypes to explore an idea.',
    'I use stories, images or examples to explain abstract concepts.',
    'I can continue generating ideas when my first idea is not useful.',
    'I enjoy experimenting with different styles or approaches.',
    'I notice inspiration in unexpected places.',
    'I hesitate to share an idea until it feels fully developed.',
    'I look for original solutions that remain useful and realistic.',
  ],
  'resilience': [
    'After a disappointment, I can identify one useful next step.',
    'I can ask for help when a challenge is larger than I can manage alone.',
    'I treat mistakes as information I can learn from.',
    'I can pause and regain perspective when a task feels difficult.',
    'I keep working toward a goal when progress is slower than expected.',
    'I can separate a temporary setback from my overall sense of ability.',
    'I reflect on what I would change after a difficult experience.',
    'I can take a reasonable break and return to a demanding task.',
    'I tend to focus on circumstances I cannot influence.',
    'I recognize progress even when the final result is not yet achieved.',
  ],
};

final personalityLab80Questions = <PersonalityLabQuestion>[
  for (final dimension in personalityLabDimensions)
    for (var index = 0; index < _prompts[dimension.id]!.length; index++)
      PersonalityLabQuestion(
        id: 'pl80_${dimension.id}_${index + 1}',
        dimension: dimension.id,
        prompt: _prompts[dimension.id]![index],
        reverseScored: index == 8,
      ),
];

const personalityArchetypes = <PersonalityArchetype>[
  PersonalityArchetype(id:'connector',name:'The Connector',tagline:'Builds momentum through meaningful exchange.',strengths:'Communication, collaboration and bringing perspectives together.',growth:'Protect focused time and avoid taking responsibility for every group dynamic.',color:Color(0xFF65C9C0),icon:'groups',firstDimension:'connection',secondDimension:'empathy'),
  PersonalityArchetype(id:'storyteller',name:'The Storyteller',tagline:'Makes ideas memorable through people and meaning.',strengths:'Expressive communication, empathy and creative framing.',growth:'Pair inspiration with clear evidence and practical next steps.',color:Color(0xFFE59AB8),icon:'auto_stories',firstDimension:'connection',secondDimension:'creativity'),
  PersonalityArchetype(id:'explorer',name:'The Explorer',tagline:'Finds energy in discovery and new perspectives.',strengths:'Open-minded learning, experimentation and curiosity.',growth:'Choose a few discoveries to develop instead of chasing every possibility.',color:Color(0xFF79B8E8),icon:'explore',firstDimension:'curiosity',secondDimension:'adaptability'),
  PersonalityArchetype(id:'researcher',name:'The Researcher',tagline:'Follows questions until the picture becomes clearer.',strengths:'Investigation, evidence-seeking and thoughtful learning.',growth:'Share findings early and remember that not every decision needs perfect certainty.',color:Color(0xFF9D9AE8),icon:'search',firstDimension:'curiosity',secondDimension:'analysis'),
  PersonalityArchetype(id:'strategist',name:'The Strategist',tagline:'Connects evidence to a deliberate direction.',strengths:'Planning, systems thinking and long-range reasoning.',growth:'Leave room for human context and new information to reshape the plan.',color:Color(0xFF8CA8D9),icon:'strategy',firstDimension:'analysis',secondDimension:'structure'),
  PersonalityArchetype(id:'mediator',name:'The Mediator',tagline:'Looks for understanding across different viewpoints.',strengths:'Perspective-taking, listening and constructive dialogue.',growth:'State your own needs clearly instead of always smoothing disagreement.',color:Color(0xFFE2AD78),icon:'handshake',firstDimension:'empathy',secondDimension:'connection'),
  PersonalityArchetype(id:'guide',name:'The Guide',tagline:'Helps people move forward with care and clarity.',strengths:'Supportive communication, patience and practical encouragement.',growth:'Offer support without assuming you must solve everything for others.',color:Color(0xFF82C7A2),icon:'support',firstDimension:'empathy',secondDimension:'structure'),
  PersonalityArchetype(id:'inventor',name:'The Inventor',tagline:'Turns unusual connections into fresh possibilities.',strengths:'Idea generation, experimentation and flexible thinking.',growth:'Test promising ideas in small, measurable steps.',color:Color(0xFFD59AE8),icon:'lightbulb',firstDimension:'creativity',secondDimension:'curiosity'),
  PersonalityArchetype(id:'designer',name:'The Designer',tagline:'Shapes ideas into experiences that make sense.',strengths:'Creative synthesis, attention to experience and iteration.',growth:'Define the problem before polishing the solution.',color:Color(0xFFE5A1C2),icon:'palette',firstDimension:'creativity',secondDimension:'analysis'),
  PersonalityArchetype(id:'maker',name:'The Maker',tagline:'Learns by building, testing and improving.',strengths:'Practical creativity, persistence and hands-on problem solving.',growth:'Pause occasionally to consider wider options before committing.',color:Color(0xFFE3B36E),icon:'build',firstDimension:'creativity',secondDimension:'resilience'),
  PersonalityArchetype(id:'organizer',name:'The Organizer',tagline:'Creates clarity from many moving parts.',strengths:'Prioritization, reliability and structured execution.',growth:'Treat plans as helpful guides, not rules that can never change.',color:Color(0xFF79C4D8),icon:'checklist',firstDimension:'structure',secondDimension:'resilience'),
  PersonalityArchetype(id:'planner',name:'The Planner',tagline:'Turns intentions into achievable milestones.',strengths:'Preparation, consistency and realistic goal-setting.',growth:'Make space for exploration and spontaneous opportunities.',color:Color(0xFF91A7E8),icon:'calendar',firstDimension:'structure',secondDimension:'curiosity'),
  PersonalityArchetype(id:'problem_solver',name:'The Problem Solver',tagline:'Approaches obstacles as questions to untangle.',strengths:'Logical analysis, testing and learning from feedback.',growth:'Include emotional and social context alongside technical correctness.',color:Color(0xFF8BC6B4),icon:'puzzle',firstDimension:'analysis',secondDimension:'adaptability'),
  PersonalityArchetype(id:'observer',name:'The Observer',tagline:'Notices patterns others may pass by.',strengths:'Careful attention, reflection and nuanced understanding.',growth:'Turn observations into conversations or experiments.',color:Color(0xFFA7A0D8),icon:'visibility',firstDimension:'analysis',secondDimension:'curiosity'),
  PersonalityArchetype(id:'steady_builder',name:'The Steady Builder',tagline:'Makes progress through patient, repeatable effort.',strengths:'Follow-through, learning from setbacks and dependable routines.',growth:'Review whether the goal still deserves the same effort.',color:Color(0xFF83BDA0),icon:'landscape',firstDimension:'resilience',secondDimension:'structure'),
  PersonalityArchetype(id:'adaptable_pioneer',name:'The Adaptable Pioneer',tagline:'Moves into uncertainty with an open mind.',strengths:'Flexibility, exploration and constructive experimentation.',growth:'Set a simple direction so flexibility does not become drift.',color:Color(0xFF75B9D2),icon:'rocket',firstDimension:'adaptability',secondDimension:'curiosity'),
  PersonalityArchetype(id:'calm_catalyst',name:'The Calm Catalyst',tagline:'Brings steady energy to changing situations.',strengths:'Composure, collaboration and practical adjustment.',growth:'Make your own priorities visible while supporting others.',color:Color(0xFF8DC9BD),icon:'waves',firstDimension:'resilience',secondDimension:'connection'),
  PersonalityArchetype(id:'visionary',name:'The Visionary',tagline:'Imagines what could be and why it matters.',strengths:'Possibility thinking, creative direction and curiosity.',growth:'Translate a broad vision into one concrete experiment.',color:Color(0xFFB49BE8),icon:'visibility',firstDimension:'creativity',secondDimension:'adaptability'),
  PersonalityArchetype(id:'thoughtful_leader',name:'The Thoughtful Leader',tagline:'Balances direction with the people doing the work.',strengths:'Planning, perspective-taking and shared decision-making.',growth:'Delegate clearly and invite disagreement before decisions are final.',color:Color(0xFFE0A77E),icon:'workspace_premium',firstDimension:'structure',secondDimension:'empathy'),
  PersonalityArchetype(id:'systems_thinker',name:'The Systems Thinker',tagline:'Sees how details connect to a larger whole.',strengths:'Pattern recognition, organization and long-term thinking.',growth:'Stay curious about exceptions that do not fit the current model.',color:Color(0xFF8FADD8),icon:'hub',firstDimension:'analysis',secondDimension:'structure'),
  PersonalityArchetype(id:'curious_communicator',name:'The Curious Communicator',tagline:'Learns through dialogue and shared discovery.',strengths:'Questioning, communication and openness to other views.',growth:'Protect time to reflect before accepting the loudest perspective.',color:Color(0xFFDE9FB7),icon:'forum',firstDimension:'connection',secondDimension:'curiosity'),
];

class PersonalityLab80Outcome {
  const PersonalityLab80Outcome({
    required this.dimensionPercentages,
    required this.archetype,
    required this.secondaryArchetype,
  });
  final Map<String, int> dimensionPercentages;
  final PersonalityArchetype archetype;
  final PersonalityArchetype secondaryArchetype;
}

PersonalityLab80Outcome assessPersonalityLab80(List<int> answers) {
  if (answers.length != 80 || answers.any((value) => value < 0 || value > 3)) {
    throw ArgumentError('Personality Lab requires exactly 80 answers from 0 to 3.');
  }
  final scores = <String, int>{};
  for (final dimension in personalityLabDimensions) {
    final questions = personalityLab80Questions.where((q) => q.dimension == dimension.id).toList();
    var total = 0;
    for (var i = 0; i < questions.length; i++) {
      final answer = answers[personalityLab80Questions.indexOf(questions[i])];
      total += questions[i].reverseScored ? 3 - answer : answer;
    }
    scores[dimension.id] = ((total / (questions.length * 3)) * 100).round();
  }
  final ranked = scores.keys.toList()
    ..sort((a, b) => scores[b]!.compareTo(scores[a]!));
  final first = ranked[0], second = ranked[1];
  final candidates = personalityArchetypes.where((p) =>
    (p.firstDimension == first && p.secondDimension == second) ||
    (p.firstDimension == second && p.secondDimension == first)).toList();
  final primary = candidates.isNotEmpty ? candidates.first : personalityArchetypes.firstWhere((p) => p.firstDimension == first);
  final secondary = personalityArchetypes.firstWhere((p) => p.id != primary.id && p.firstDimension == second, orElse: () => personalityArchetypes[1]);
  return PersonalityLab80Outcome(
    dimensionPercentages: Map.unmodifiable(scores),
    archetype: primary,
    secondaryArchetype: secondary,
  );
}
