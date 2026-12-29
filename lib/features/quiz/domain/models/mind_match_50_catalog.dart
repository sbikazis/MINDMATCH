enum MindMatchDimension {
  connection,
  curiosity,
  communication,
  decisionMaking,
  adventure,
  structure,
  empathy,
  ambition,
  imagination,
  lifestyle,
}

class MindMatchOption {
  const MindMatchOption(this.label, this.profile);
  final String label;
  final Map<MindMatchDimension, int> profile;
}

class MindMatchQuestion {
  const MindMatchQuestion({
    required this.id,
    required this.category,
    required this.prompt,
    required this.options,
  });

  final String id;
  final String category;
  final String prompt;
  final List<MindMatchOption> options;
}

/// A deliberately balanced 50-question set. Each answer contributes evidence
/// to one or more dimensions; no answer is treated as universally better.
const mindMatch50Questions = <MindMatchQuestion>[
  MindMatchQuestion(id:'mm01',category:'Connection',prompt:'A friend has had a difficult week. What feels most natural?',options:[
    MindMatchOption('Listen and let them lead',{MindMatchDimension.empathy:3,MindMatchDimension.connection:2}),
    MindMatchOption('Help them make a practical plan',{MindMatchDimension.decisionMaking:2,MindMatchDimension.empathy:1}),
    MindMatchOption('Invite them out for a change of scene',{MindMatchDimension.adventure:2,MindMatchDimension.connection:2}),
    MindMatchOption('Give them space and check in later',{MindMatchDimension.connection:2,MindMatchDimension.structure:1}),
  ]),
  MindMatchQuestion(id:'mm02',category:'Connection',prompt:'How do you most enjoy spending time with someone close?',options:[
    MindMatchOption('A long conversation', {MindMatchDimension.communication: 3}),
    MindMatchOption('Doing an activity together', {MindMatchDimension.connection: 3}),
    MindMatchOption('A quiet comfortable silence', {MindMatchDimension.connection: 2}),
    MindMatchOption('Trying something neither of us has done', {MindMatchDimension.adventure: 3}),
  ]),
  MindMatchQuestion(id:'mm03',category:'Connection',prompt:'When someone disagrees with you, what matters most?',options:[
    MindMatchOption('Understanding their reasoning', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('Keeping the conversation respectful', {MindMatchDimension.communication: 3}),
    MindMatchOption('Finding a solution we can both accept', {MindMatchDimension.decisionMaking: 3}),
    MindMatchOption('Being honest even if we stay different', {MindMatchDimension.communication: 2}),
  ]),
  MindMatchQuestion(id:'mm04',category:'Connection',prompt:'What makes you feel appreciated?',options:[
    MindMatchOption('Someone remembers small details', {MindMatchDimension.empathy: 3}),
    MindMatchOption('Someone makes time for me', {MindMatchDimension.connection: 3}),
    MindMatchOption('Someone says clearly what I mean to them', {MindMatchDimension.communication: 3}),
    MindMatchOption('Someone supports a goal I care about', {MindMatchDimension.ambition: 2}),
  ]),
  MindMatchQuestion(id:'mm05',category:'Connection',prompt:'A friend cancels plans at the last minute. Your first reaction?',options:[
    MindMatchOption('Ask if everything is okay', {MindMatchDimension.empathy: 3}),
    MindMatchOption('Suggest another time', {MindMatchDimension.structure: 2}),
    MindMatchOption('Use the free time spontaneously', {MindMatchDimension.adventure: 2}),
    MindMatchOption('Feel disappointed but explain calmly', {MindMatchDimension.communication: 3}),
  ]),
  MindMatchQuestion(id:'mm06',category:'Communication',prompt:'When sharing an important idea, you prefer to…',options:[
    MindMatchOption('Talk it through immediately', {MindMatchDimension.communication: 3}),
    MindMatchOption('Think first, then explain clearly', {MindMatchDimension.structure: 2}),
    MindMatchOption('Write it down so nothing is missed', {MindMatchDimension.structure: 3}),
    MindMatchOption('Show an example or demonstration', {MindMatchDimension.decisionMaking: 2}),
  ]),
  MindMatchQuestion(id:'mm07',category:'Communication',prompt:'What kind of conversation do you enjoy most?',options:[
    MindMatchOption('Personal stories and experiences', {MindMatchDimension.connection: 3}),
    MindMatchOption('Ideas, theories and possibilities', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('Plans and things we can build', {MindMatchDimension.ambition: 2}),
    MindMatchOption('Playful jokes and unexpected topics', {MindMatchDimension.imagination: 3}),
  ]),
  MindMatchQuestion(id:'mm08',category:'Communication',prompt:'If a message sounds colder than expected, you usually…',options:[
    MindMatchOption('Ask what they meant', {MindMatchDimension.communication: 3}),
    MindMatchOption('Wait before drawing conclusions', {MindMatchDimension.decisionMaking: 2}),
    MindMatchOption('Assume there may be context I do not know', {MindMatchDimension.empathy: 3}),
    MindMatchOption('Move to a voice or face-to-face conversation', {MindMatchDimension.connection: 3}),
  ]),
  MindMatchQuestion(id:'mm09',category:'Communication',prompt:'How do you prefer to receive feedback?',options:[
    MindMatchOption('Direct and specific', {MindMatchDimension.communication: 3}),
    MindMatchOption('Gentle, with context', {MindMatchDimension.empathy: 3}),
    MindMatchOption('With examples and next steps', {MindMatchDimension.decisionMaking: 3}),
    MindMatchOption('After I have had time to reflect', {MindMatchDimension.structure: 2}),
  ]),
  MindMatchQuestion(id:'mm10',category:'Communication',prompt:'In a group conversation, you tend to…',options:[
    MindMatchOption('Bring people into the discussion', {MindMatchDimension.connection: 3}),
    MindMatchOption('Listen and speak when I have something to add', {MindMatchDimension.communication: 2}),
    MindMatchOption('Ask questions that open new directions', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('Keep the mood light and playful', {MindMatchDimension.imagination: 2}),
  ]),
  MindMatchQuestion(id:'mm11',category:'Curiosity',prompt:'You discover a topic you know nothing about. First move?',options:[
    MindMatchOption('Read a reliable introduction', {MindMatchDimension.structure: 2}),
    MindMatchOption('Explore several different viewpoints', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('Try it hands-on', {MindMatchDimension.adventure: 3}),
    MindMatchOption('Ask someone who knows it well', {MindMatchDimension.connection: 2}),
  ]),
  MindMatchQuestion(id:'mm12',category:'Curiosity',prompt:'Which question would you most like to explore?',options:[
    MindMatchOption('Why do people behave as they do?', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('How could we make daily life better?', {MindMatchDimension.imagination: 2}),
    MindMatchOption('What might the future look like?', {MindMatchDimension.imagination: 3}),
    MindMatchOption('How do things work beneath the surface?', {MindMatchDimension.curiosity: 3}),
  ]),
  MindMatchQuestion(id:'mm13',category:'Curiosity',prompt:'When visiting a new place, what attracts you first?',options:[
    MindMatchOption('Its history and stories', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('Its everyday local life', {MindMatchDimension.connection: 2}),
    MindMatchOption('Its landscapes and hidden corners', {MindMatchDimension.adventure: 3}),
    MindMatchOption('Its design, art and atmosphere', {MindMatchDimension.imagination: 3}),
  ]),
  MindMatchQuestion(id:'mm14',category:'Curiosity',prompt:'A claim sounds convincing. What do you do?',options:[
    MindMatchOption('Look for evidence and sources', {MindMatchDimension.decisionMaking: 3}),
    MindMatchOption('Compare it with other explanations', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('Discuss it with someone I trust', {MindMatchDimension.communication: 2}),
    MindMatchOption('Keep an open mind until more is known', {MindMatchDimension.curiosity: 2}),
  ]),
  MindMatchQuestion(id:'mm15',category:'Curiosity',prompt:'Which learning experience suits you best?',options:[
    MindMatchOption('A clear step-by-step course', {MindMatchDimension.structure: 3}),
    MindMatchOption('An open-ended project', {MindMatchDimension.imagination: 3}),
    MindMatchOption('A group discussion', {MindMatchDimension.communication: 3}),
    MindMatchOption('Exploration at my own pace', {MindMatchDimension.lifestyle: 3}),
  ]),
  MindMatchQuestion(id:'mm16',category:'Decisions',prompt:'You have two good options and limited time. You…',options:[
    MindMatchOption('Compare them against the goal', {MindMatchDimension.decisionMaking: 3}),
    MindMatchOption('Trust my first considered instinct', {MindMatchDimension.decisionMaking: 2}),
    MindMatchOption('Ask for another perspective', {MindMatchDimension.connection: 2}),
    MindMatchOption('Choose one and adapt as I go', {MindMatchDimension.adventure: 3}),
  ]),
  MindMatchQuestion(id:'mm17',category:'Decisions',prompt:'When a plan stops working, you tend to…',options:[
    MindMatchOption('Find the exact point of failure', {MindMatchDimension.decisionMaking: 3}),
    MindMatchOption('Create a new plan quickly', {MindMatchDimension.structure: 3}),
    MindMatchOption('Try an unexpected alternative', {MindMatchDimension.imagination: 3}),
    MindMatchOption('Pause and understand what changed', {MindMatchDimension.curiosity: 2}),
  ]),
  MindMatchQuestion(id:'mm18',category:'Decisions',prompt:'What is your usual approach to risk?',options:[
    MindMatchOption('Avoid it unless the benefit is clear', {MindMatchDimension.structure: 3}),
    MindMatchOption('Take calculated risks', {MindMatchDimension.decisionMaking: 3}),
    MindMatchOption('Embrace it when the experience matters', {MindMatchDimension.adventure: 3}),
    MindMatchOption('Decide based on who else is affected', {MindMatchDimension.empathy: 3}),
  ]),
  MindMatchQuestion(id:'mm19',category:'Decisions',prompt:'A rule seems unfair in a particular situation. You…',options:[
    MindMatchOption('Follow it while raising the issue', {MindMatchDimension.structure: 2}),
    MindMatchOption('Consider the reason behind the rule', {MindMatchDimension.curiosity: 2}),
    MindMatchOption('Focus on the fairest outcome', {MindMatchDimension.empathy: 3}),
    MindMatchOption('Look for a responsible exception', {MindMatchDimension.decisionMaking: 3}),
  ]),
  MindMatchQuestion(id:'mm20',category:'Decisions',prompt:'What helps you make a difficult choice?',options:[
    MindMatchOption('Facts and likely consequences', {MindMatchDimension.decisionMaking: 3}),
    MindMatchOption('My values and principles', {MindMatchDimension.decisionMaking: 2}),
    MindMatchOption('The effect on people I care about', {MindMatchDimension.empathy: 3}),
    MindMatchOption('A little time away from the decision', {MindMatchDimension.lifestyle: 2}),
  ]),
  MindMatchQuestion(id:'mm21',category:'Adventure',prompt:'An unexpected free day appears. What sounds best?',options:[
    MindMatchOption('Explore somewhere unfamiliar', {MindMatchDimension.adventure: 3}),
    MindMatchOption('Spend it with people I like', {MindMatchDimension.connection: 3}),
    MindMatchOption('Work on a personal project', {MindMatchDimension.ambition: 3}),
    MindMatchOption('Rest and enjoy an unhurried day', {MindMatchDimension.lifestyle: 3}),
  ]),
  MindMatchQuestion(id:'mm22',category:'Adventure',prompt:'Which travel plan appeals most?',options:[
    MindMatchOption('A detailed itinerary', {MindMatchDimension.structure: 3}),
    MindMatchOption('A flexible route with a few anchors', {MindMatchDimension.adventure: 3}),
    MindMatchOption('A spontaneous trip with no fixed plan', {MindMatchDimension.adventure: 3}),
    MindMatchOption('A familiar place with people I love', {MindMatchDimension.connection: 3}),
  ]),
  MindMatchQuestion(id:'mm23',category:'Adventure',prompt:'You are offered a chance to try something unfamiliar. You…',options:[
    MindMatchOption('Say yes if it feels reasonably safe', {MindMatchDimension.adventure: 3}),
    MindMatchOption('Research it before deciding', {MindMatchDimension.curiosity: 2}),
    MindMatchOption('Invite someone to try it with me', {MindMatchDimension.connection: 2}),
    MindMatchOption('Prefer to watch before joining', {MindMatchDimension.decisionMaking: 2}),
  ]),
  MindMatchQuestion(id:'mm24',category:'Adventure',prompt:'Which setting would you choose for a weekend?',options:[
    MindMatchOption('A lively city full of things to discover', {MindMatchDimension.adventure: 3}),
    MindMatchOption('A quiet place surrounded by nature', {MindMatchDimension.lifestyle: 3}),
    MindMatchOption('A creative retreat or workshop', {MindMatchDimension.imagination: 3}),
    MindMatchOption('A gathering with friends and family', {MindMatchDimension.connection: 3}),
  ]),
  MindMatchQuestion(id:'mm25',category:'Adventure',prompt:'When something goes wrong during a trip, you…',options:[
    MindMatchOption('Find the most practical fix', {MindMatchDimension.decisionMaking: 3}),
    MindMatchOption('Treat it as part of the story', {MindMatchDimension.imagination: 2}),
    MindMatchOption('Check that everyone is okay first', {MindMatchDimension.empathy: 3}),
    MindMatchOption('Look for a new route or opportunity', {MindMatchDimension.adventure: 3}),
  ]),
  MindMatchQuestion(id:'mm26',category:'Structure',prompt:'How do you like to start a busy week?',options:[
    MindMatchOption('A clear list and priorities', {MindMatchDimension.structure: 3}),
    MindMatchOption('One important goal and flexibility', {MindMatchDimension.ambition: 3}),
    MindMatchOption('See what needs attention each day', {MindMatchDimension.lifestyle: 2}),
    MindMatchOption('A shared plan with others', {MindMatchDimension.communication: 2}),
  ]),
  MindMatchQuestion(id:'mm27',category:'Structure',prompt:'Your workspace is most comfortable when it is…',options:[
    MindMatchOption('Organized and predictable', {MindMatchDimension.structure: 3}),
    MindMatchOption('Flexible, with room to move things', {MindMatchDimension.imagination: 2}),
    MindMatchOption('Lively and collaborative', {MindMatchDimension.connection: 3}),
    MindMatchOption('Quiet and free of interruptions', {MindMatchDimension.lifestyle: 3}),
  ]),
  MindMatchQuestion(id:'mm28',category:'Structure',prompt:'A deadline is approaching. Your approach?',options:[
    MindMatchOption('Finish early to leave room for review', {MindMatchDimension.structure: 3}),
    MindMatchOption('Work steadily according to a plan', {MindMatchDimension.structure: 2}),
    MindMatchOption('Focus intensely near the deadline', {MindMatchDimension.adventure: 2}),
    MindMatchOption('Ask for help or coordinate the team', {MindMatchDimension.communication: 3}),
  ]),
  MindMatchQuestion(id:'mm29',category:'Structure',prompt:'How do you feel about routines?',options:[
    MindMatchOption('They help me feel grounded', {MindMatchDimension.structure: 3}),
    MindMatchOption('Useful when they leave room for change', {MindMatchDimension.lifestyle: 3}),
    MindMatchOption('I prefer variety and spontaneity', {MindMatchDimension.adventure: 3}),
    MindMatchOption('I build routines around meaningful goals', {MindMatchDimension.ambition: 3}),
  ]),
  MindMatchQuestion(id:'mm30',category:'Structure',prompt:'When several tasks compete for attention, you…',options:[
    MindMatchOption('Rank them by importance', {MindMatchDimension.decisionMaking: 3}),
    MindMatchOption('Handle the quickest ones first', {MindMatchDimension.structure: 2}),
    MindMatchOption('Choose the one with the biggest impact', {MindMatchDimension.ambition: 3}),
    MindMatchOption('Check if someone is depending on me', {MindMatchDimension.empathy: 3}),
  ]),
  MindMatchQuestion(id:'mm31',category:'Empathy',prompt:'Someone tells you a problem. What do you do first?',options:[
    MindMatchOption('Listen without interrupting', {MindMatchDimension.empathy: 3}),
    MindMatchOption('Ask what kind of help they want', {MindMatchDimension.communication: 3}),
    MindMatchOption('Offer a practical next step', {MindMatchDimension.decisionMaking: 2}),
    MindMatchOption('Share a similar experience if useful', {MindMatchDimension.connection: 2}),
  ]),
  MindMatchQuestion(id:'mm32',category:'Empathy',prompt:'You notice someone being left out. You…',options:[
    MindMatchOption('Invite them into the conversation', {MindMatchDimension.connection: 3}),
    MindMatchOption('Check privately how they feel', {MindMatchDimension.empathy: 3}),
    MindMatchOption('Make space for them to contribute', {MindMatchDimension.communication: 3}),
    MindMatchOption('Observe first to understand the situation', {MindMatchDimension.curiosity: 2}),
  ]),
  MindMatchQuestion(id:'mm33',category:'Empathy',prompt:'When you have hurt someone unintentionally, you…',options:[
    MindMatchOption('Apologize directly', {MindMatchDimension.communication: 3}),
    MindMatchOption('Ask what impact it had', {MindMatchDimension.empathy: 3}),
    MindMatchOption('Try to repair it through action', {MindMatchDimension.decisionMaking: 2}),
    MindMatchOption('Reflect before responding so I do not make it worse', {MindMatchDimension.curiosity: 2}),
  ]),
  MindMatchQuestion(id:'mm34',category:'Empathy',prompt:'A friend is excited about a goal you do not understand. You…',options:[
    MindMatchOption('Ask them to tell me what excites them', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('Encourage them and celebrate their progress', {MindMatchDimension.empathy: 3}),
    MindMatchOption('Help them think through the practical steps', {MindMatchDimension.ambition: 2}),
    MindMatchOption('Join them for part of the journey', {MindMatchDimension.connection: 3}),
  ]),
  MindMatchQuestion(id:'mm35',category:'Empathy',prompt:'What matters most when resolving a disagreement?',options:[
    MindMatchOption('Both people feel heard', {MindMatchDimension.empathy: 3}),
    MindMatchOption('The facts are understood', {MindMatchDimension.decisionMaking: 3}),
    MindMatchOption('The relationship remains respectful', {MindMatchDimension.connection: 3}),
    MindMatchOption('A clear next step is agreed', {MindMatchDimension.communication: 2}),
  ]),
  MindMatchQuestion(id:'mm36',category:'Ambition',prompt:'What motivates you to keep working toward a goal?',options:[
    MindMatchOption('Seeing measurable progress', {MindMatchDimension.ambition: 3}),
    MindMatchOption('Knowing why the goal matters', {MindMatchDimension.ambition: 2}),
    MindMatchOption('Learning along the way', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('Sharing the journey with others', {MindMatchDimension.connection: 2}),
  ]),
  MindMatchQuestion(id:'mm37',category:'Ambition',prompt:'You finish an important project. What next?',options:[
    MindMatchOption('Set a more challenging goal', {MindMatchDimension.ambition: 3}),
    MindMatchOption('Take time to enjoy the result', {MindMatchDimension.lifestyle: 3}),
    MindMatchOption('Review what I learned', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('Celebrate with the people involved', {MindMatchDimension.connection: 3}),
  ]),
  MindMatchQuestion(id:'mm38',category:'Ambition',prompt:'Which kind of achievement feels most meaningful?',options:[
    MindMatchOption('Mastering a difficult skill', {MindMatchDimension.ambition: 3}),
    MindMatchOption('Making something useful for others', {MindMatchDimension.empathy: 3}),
    MindMatchOption('Creating something original', {MindMatchDimension.imagination: 3}),
    MindMatchOption('Building a life with room to choose', {MindMatchDimension.lifestyle: 3}),
  ]),
  MindMatchQuestion(id:'mm39',category:'Ambition',prompt:'When progress is slower than expected, you…',options:[
    MindMatchOption('Adjust the plan and keep going', {MindMatchDimension.structure: 3}),
    MindMatchOption('Reconsider whether the goal still matters', {MindMatchDimension.decisionMaking: 3}),
    MindMatchOption('Find a new way to stay motivated', {MindMatchDimension.imagination: 2}),
    MindMatchOption('Ask for support or perspective', {MindMatchDimension.connection: 2}),
  ]),
  MindMatchQuestion(id:'mm40',category:'Ambition',prompt:'Which statement is closest to your view of success?',options:[
    MindMatchOption('Doing meaningful work well', {MindMatchDimension.ambition: 3}),
    MindMatchOption('Having time for the people I love', {MindMatchDimension.connection: 3}),
    MindMatchOption('Being free to shape my days', {MindMatchDimension.lifestyle: 3}),
    MindMatchOption('Continuing to learn and grow', {MindMatchDimension.curiosity: 3}),
  ]),
  MindMatchQuestion(id:'mm41',category:'Imagination',prompt:'If you could create a new place, what would it offer?',options:[
    MindMatchOption('A peaceful retreat', {MindMatchDimension.lifestyle: 3}),
    MindMatchOption('A space where people meet and share ideas', {MindMatchDimension.connection: 3}),
    MindMatchOption('A world of unusual discoveries', {MindMatchDimension.imagination: 3}),
    MindMatchOption('A workshop where anything can be built', {MindMatchDimension.ambition: 2}),
  ]),
  MindMatchQuestion(id:'mm42',category:'Imagination',prompt:'When you face a blank page, you…',options:[
    MindMatchOption('Start with a clear outline', {MindMatchDimension.structure: 3}),
    MindMatchOption('Collect inspiration first', {MindMatchDimension.curiosity: 2}),
    MindMatchOption('Write or sketch the first idea that appears', {MindMatchDimension.imagination: 3}),
    MindMatchOption('Talk it through with someone', {MindMatchDimension.communication: 2}),
  ]),
  MindMatchQuestion(id:'mm43',category:'Imagination',prompt:'Which creative challenge sounds most enjoyable?',options:[
    MindMatchOption('Improve an existing design', {MindMatchDimension.decisionMaking: 2}),
    MindMatchOption('Invent a story with a twist', {MindMatchDimension.imagination: 3}),
    MindMatchOption('Combine two unrelated ideas', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('Make something with a group', {MindMatchDimension.connection: 3}),
  ]),
  MindMatchQuestion(id:'mm44',category:'Imagination',prompt:'A familiar object has one surprising new ability. You would choose…',options:[
    MindMatchOption('It can translate any language', {MindMatchDimension.communication: 3}),
    MindMatchOption('It can show memories as pictures', {MindMatchDimension.imagination: 3}),
    MindMatchOption('It can repair broken things', {MindMatchDimension.decisionMaking: 3}),
    MindMatchOption('It can take you somewhere new', {MindMatchDimension.adventure: 3}),
  ]),
  MindMatchQuestion(id:'mm45',category:'Imagination',prompt:'Which story ending do you usually enjoy?',options:[
    MindMatchOption('A clever reveal that changes everything', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('A hopeful reunion', {MindMatchDimension.connection: 3}),
    MindMatchOption('An open ending that invites thought', {MindMatchDimension.imagination: 3}),
    MindMatchOption('A hard-won achievement', {MindMatchDimension.ambition: 3}),
  ]),
  MindMatchQuestion(id:'mm46',category:'Lifestyle',prompt:'What would make an ordinary day feel especially good?',options:[
    MindMatchOption('A calm start and enough time', {MindMatchDimension.lifestyle: 3}),
    MindMatchOption('A meaningful conversation', {MindMatchDimension.connection: 3}),
    MindMatchOption('A small adventure or discovery', {MindMatchDimension.adventure: 3}),
    MindMatchOption('Making progress on something important', {MindMatchDimension.ambition: 3}),
  ]),
  MindMatchQuestion(id:'mm47',category:'Lifestyle',prompt:'How do you prefer to recharge?',options:[
    MindMatchOption('Quiet time on my own', {MindMatchDimension.lifestyle: 3}),
    MindMatchOption('Time with a few close people', {MindMatchDimension.connection: 3}),
    MindMatchOption('Movement or time outdoors', {MindMatchDimension.adventure: 3}),
    MindMatchOption('A creative or absorbing activity', {MindMatchDimension.imagination: 3}),
  ]),
  MindMatchQuestion(id:'mm48',category:'Lifestyle',prompt:'Which home atmosphere feels most comfortable?',options:[
    MindMatchOption('Calm, simple and uncluttered', {MindMatchDimension.lifestyle: 3}),
    MindMatchOption('Warm and welcoming to visitors', {MindMatchDimension.connection: 3}),
    MindMatchOption('Full of books, projects and ideas', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('Flexible and always changing', {MindMatchDimension.imagination: 3}),
  ]),
  MindMatchQuestion(id:'mm49',category:'Lifestyle',prompt:'What would you most like to protect in a busy life?',options:[
    MindMatchOption('Time for rest and health', {MindMatchDimension.lifestyle: 3}),
    MindMatchOption('Time for close relationships', {MindMatchDimension.connection: 3}),
    MindMatchOption('Time to learn and explore', {MindMatchDimension.curiosity: 3}),
    MindMatchOption('Time to pursue meaningful goals', {MindMatchDimension.ambition: 3}),
  ]),
  MindMatchQuestion(id:'mm50',category:'Lifestyle',prompt:'At the end of a memorable year, what would make you proud?',options:[
    MindMatchOption('The relationships I cared for', {MindMatchDimension.connection: 3}),
    MindMatchOption('The things I dared to try', {MindMatchDimension.adventure: 3}),
    MindMatchOption('The progress I made', {MindMatchDimension.ambition: 3}),
    MindMatchOption('The person I became through learning', {MindMatchDimension.curiosity: 3}),
  ]),
];

class MindMatchAnswer {
  const MindMatchAnswer({required this.questionId, required this.optionIndex});
  final String questionId;
  final int optionIndex;

  Map<String, Object> toJson() => {'questionId': questionId, 'optionIndex': optionIndex};
  factory MindMatchAnswer.fromJson(Map<String, dynamic> json) => MindMatchAnswer(
    questionId: json['questionId'] as String,
    optionIndex: (json['optionIndex'] as num).toInt(),
  );
}

class MindMatchDimensionScore {
  const MindMatchDimensionScore(this.dimension, this.percent, this.shared, this.total);
  final MindMatchDimension dimension;
  final int percent;
  final int shared;
  final int total;
}

class MindMatchComparisonReport {
  const MindMatchComparisonReport({
    required this.matchPercent,
    required this.comparedAnswers,
    required this.sameChoiceCount,
    required this.differentChoiceCount,
    required this.dimensions,
    required this.sharedMoments,
    required this.differentMoments,
  });
  final int matchPercent;
  final int comparedAnswers;
  final int sameChoiceCount;
  final int differentChoiceCount;
  final List<MindMatchDimensionScore> dimensions;
  final List<String> sharedMoments;
  final List<String> differentMoments;
}

/// Calculates similarity from answer profiles, not from answer labels alone.
/// It describes overlap in this quiz, not a scientific or psychological score.
MindMatchComparisonReport compareMindMatchAnswers(
  List<MindMatchAnswer> first,
  List<MindMatchAnswer> second, {
  List<MindMatchQuestion> questions = mindMatch50Questions,
}) {
  final questionById = {for (final question in questions) question.id: question};
  final firstById = {for (final answer in first) answer.questionId: answer};
  final secondById = {for (final answer in second) answer.questionId: answer};
  final commonIds = questionById.keys.where((id) => firstById.containsKey(id) && secondById.containsKey(id)).toList();
  if (commonIds.isEmpty) {
    return const MindMatchComparisonReport(matchPercent: 0, comparedAnswers: 0, sameChoiceCount: 0, differentChoiceCount: 0, dimensions: [], sharedMoments: [], differentMoments: []);
  }
  var same = 0;
  final shared = <String>[];
  final different = <String>[];
  final dimensionShared = <MindMatchDimension, int>{};
  final dimensionTotal = <MindMatchDimension, int>{};
  for (final id in commonIds) {
    final question = questionById[id]!;
    final a = firstById[id]!.optionIndex;
    final b = secondById[id]!.optionIndex;
    if (a < 0 || a >= question.options.length || b < 0 || b >= question.options.length) continue;
    final left = question.options[a].profile;
    final right = question.options[b].profile;
    if (a == b) {
      same++;
      shared.add(question.prompt);
    } else {
      different.add(question.prompt);
    }
    for (final dimension in MindMatchDimension.values) {
      final x = left[dimension] ?? 0;
      final y = right[dimension] ?? 0;
      final total = x > y ? x : y;
      if (total == 0) continue;
      dimensionTotal[dimension] = (dimensionTotal[dimension] ?? 0) + total;
      dimensionShared[dimension] = (dimensionShared[dimension] ?? 0) + (x < y ? x : y);
    }
  }
  final denominator = commonIds.length;
  final dimensions = MindMatchDimension.values.map((dimension) {
    final total = dimensionTotal[dimension] ?? 0;
    final sharedScore = dimensionShared[dimension] ?? 0;
    return MindMatchDimensionScore(dimension, total == 0 ? 0 : (sharedScore * 100 / total).round(), sharedScore, total);
  }).toList();
  final totalScore = dimensions.fold<int>(0, (sum, item) => sum + item.percent);
  final activeDimensions = dimensions.where((item) => item.total > 0).length;
  return MindMatchComparisonReport(
    matchPercent: activeDimensions == 0 ? 0 : (totalScore / activeDimensions).round(),
    comparedAnswers: denominator,
    sameChoiceCount: same,
    differentChoiceCount: denominator - same,
    dimensions: dimensions,
    sharedMoments: shared.take(5).toList(),
    differentMoments: different.take(5).toList(),
  );
}
