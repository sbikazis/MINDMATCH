import 'package:flutter/material.dart';
import 'package:mindmatch/core/assessment/assessment_record.dart';
import 'package:mindmatch/core/assessment/local_assessment_repository.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_80.dart';
import 'package:mindmatch/features/quiz/domain/models/personality_lab_80_localizations.dart';

class PersonalityLab80Screen extends StatefulWidget {
  const PersonalityLab80Screen({super.key});
  @override
  State<PersonalityLab80Screen> createState() => _PersonalityLab80ScreenState();
}

class _PersonalityLab80ScreenState extends State<PersonalityLab80Screen> {
  final List<int> _answers = [];
  int _index = 0;

  String _dimensionTitle(String id, String fallback) {
    final language = Localizations.localeOf(context).languageCode;
    if (language == 'ar') return personalityLabDimensionTranslations[id]?[0] ?? fallback;
    if (language == 'fr') return personalityLabDimensionTranslations[id]?[1] ?? fallback;
    return fallback;
  }

  String _questionPrompt(PersonalityLabQuestion question) {
    final language = Localizations.localeOf(context).languageCode;
    if (language == 'en') return question.prompt;
    final match = RegExp(r'_(\d+)
    final language = Localizations.localeOf(context).languageCode;
    return language == 'ar' ? ar : language == 'fr' ? fr : en;
  }

  Future<void> _next() async {
    if (_answers.length <= _index) return;
    if (_index < personalityLab80Questions.length - 1) {
      setState(() => _index++);
      return;
    }
    final result = assessPersonalityLab80(_answers);
    final completedAt = DateTime.now();
    await LocalAssessmentRepository.instance.save(AssessmentRecord(
      id: 'personality80:${completedAt.microsecondsSinceEpoch}',
      assessmentId: 'personality80',
      completedAt: completedAt,
      questionIds: personalityLab80Questions.map((q) => q.id).toList(growable: false),
      answers: List<int>.unmodifiable(_answers),
      reportData: {
        'archetype': result.archetype.id,
        'dimensions': result.dimensionPercentages,
      },
    ));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => PersonalityLab80ReportScreen(answers: List<int>.unmodifiable(_answers)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final q = personalityLab80Questions[_index];
    final selected = _answers.length > _index ? _answers[_index] : -1;
    final progress = (_index + 1) / personalityLab80Questions.length;
    final labels = [
      _t('Not like me', 'لا يشبهني', 'Pas comme moi'),
      _t('A little like me', 'يشبهني قليلاً', 'Un peu comme moi'),
      _t('Mostly like me', 'يشبهني غالباً', 'Plutôt comme moi'),
      _t('Very much like me', 'يشبهني كثيراً', 'Tout à fait moi'),
    ];
    final dimension = personalityLabDimensions.firstWhere((d) => d.id == q.dimension);
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('Personality Lab', 'مختبر الشخصية', 'Laboratoire de personnalité')),
        actions: [TextButton(onPressed: () => Navigator.of(context).maybePop(), child: Text(_t('Exit', 'خروج', 'Quitter')))],
      ),
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 8))),
            const SizedBox(width: 12),
            Text('${_index + 1}/80', style: const TextStyle(fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 28),
          Text(_dimensionTitle(dimension.id, dimension.title).toUpperCase(),
            style: const TextStyle(color: Color(0xFFB99AFF), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 18),
          Text(_questionPrompt(q), style: const TextStyle(fontSize: 24, height: 1.35, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text(_t('Choose what usually describes you. There are no right or wrong answers.',
            'اختر ما يصفك غالباً. لا توجد إجابات صحيحة أو خاطئة.',
            'Choisis ce qui te décrit le plus souvent. Il n’y a pas de bonne ou de mauvaise réponse.'),
            style: const TextStyle(color: Colors.white70, height: 1.5)),
          const SizedBox(height: 22),
          Expanded(child: ListView.separated(
            itemCount: labels.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final active = selected == index;
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() {
                  if (_answers.length > _index) {
                    _answers[_index] = index;
                  } else {
                    _answers.add(index);
                  }
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: active ? const Color(0xFF382A55) : const Color(0xFF211B2D),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: active ? const Color(0xFFB99AFF) : const Color(0xFF40364F)),
                  ),
                  child: Row(children: [
                    Icon(active ? Icons.radio_button_checked : Icons.radio_button_off, color: const Color(0xFFB99AFF)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(labels[index], style: const TextStyle(fontWeight: FontWeight.w700))),
                  ]),
                ),
              );
            },
          )),
          SizedBox(width: double.infinity, child: FilledButton(
            onPressed: selected < 0 ? null : _next,
            child: Text(_index == 79 ? _t('View my report', 'عرض تقريري', 'Voir mon rapport') : _t('Continue', 'متابعة', 'Continuer')),
          )),
        ]),
      )),
    );
  }


}

class PersonalityLab80ReportScreen extends StatelessWidget {
  const PersonalityLab80ReportScreen({super.key, required this.answers});
  final List<int> answers;

  String _t(BuildContext context, String en, String ar, String fr) {
    final language = Localizations.localeOf(context).languageCode;
    return language == 'ar' ? ar : language == 'fr' ? fr : en;
  }

  IconData _archetypeIcon(String key) {
    switch (key) {
      case 'groups': return Icons.groups_rounded;
      case 'auto_stories': return Icons.auto_stories_rounded;
      case 'explore': return Icons.explore_rounded;
      case 'search': return Icons.search_rounded;
      case 'strategy': return Icons.account_tree_rounded;
      case 'handshake': return Icons.handshake_rounded;
      case 'support': return Icons.support_agent_rounded;
      case 'lightbulb': return Icons.lightbulb_rounded;
      case 'palette': return Icons.palette_rounded;
      case 'build': return Icons.build_rounded;
      case 'checklist': return Icons.checklist_rounded;
      case 'calendar': return Icons.calendar_month_rounded;
      case 'puzzle': return Icons.extension_rounded;
      case 'visibility': return Icons.visibility_rounded;
      case 'landscape': return Icons.landscape_rounded;
      case 'rocket': return Icons.rocket_launch_rounded;
      case 'waves': return Icons.waves_rounded;
      case 'workspace_premium': return Icons.workspace_premium_rounded;
      case 'hub': return Icons.hub_rounded;
      case 'forum': return Icons.forum_rounded;
      default: return Icons.psychology_alt_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = assessPersonalityLab80(answers);
    final dimensions = personalityLabDimensions;
    final sorted = dimensions.toList()..sort((a,b) =>
      result.dimensionPercentages[b.id]!.compareTo(result.dimensionPercentages[a.id]!));
    final growth = sorted.reversed.take(2).toList();
    return Scaffold(
      appBar: AppBar(title: Text(_t(context, 'Your personality map', 'خريطة شخصيتك', 'Ta carte de personnalité'))),
      body: ListView(padding: const EdgeInsets.all(22), children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(colors: [result.archetype.color.withOpacity(.30), const Color(0xFF211B2D)]),
            border: Border.all(color: result.archetype.color.withOpacity(.7)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_t(context, 'YOUR CURRENT PATTERN', 'نمطك الحالي', 'TON PROFIL ACTUEL'),
              style: const TextStyle(fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w900, color: Colors.white70)),
            const SizedBox(height: 10),
            Row(children: [
              Container(
                width: 54, height: 54,
                decoration: BoxDecoration(color: result.archetype.color.withOpacity(.22), borderRadius: BorderRadius.circular(17)),
                child: Icon(_archetypeIcon(result.archetype.icon), color: result.archetype.color, size: 30),
              ),
              const SizedBox(width: 13),
              Expanded(child: Text(result.archetype.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
            ]),
            const SizedBox(height: 8),
            Text(result.archetype.tagline, style: const TextStyle(fontSize: 15, height: 1.5)),
            const SizedBox(height: 18),
            Text(_t(context, 'Also present', 'جانب آخر بارز', 'Autre facette'), style: const TextStyle(color: Colors.white70)),
            Text(result.secondaryArchetype.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ]),
        ),
        const SizedBox(height: 26),
        Text(_t(context, 'Your eight dimensions', 'أبعادك الثمانية', 'Tes huit dimensions'), style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(_t(context, 'These percentages show your answers within this reflection questionnaire, not a comparison with other people.',
          'تعكس هذه النسب إجاباتك داخل هذا الاستبيان التأملي، ولا تقارنك بالآخرين.',
          'Ces pourcentages reflètent tes réponses à ce questionnaire, pas une comparaison avec les autres.'),
          style: const TextStyle(color: Colors.white70, height: 1.5)),
        const SizedBox(height: 16),
        for (final dimension in sorted) ...[
          Row(children: [
            Expanded(child: Text(dimension.title, style: const TextStyle(fontWeight: FontWeight.w700))),
            Text('${result.dimensionPercentages[dimension.id]}%', style: const TextStyle(fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 7),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(
            value: result.dimensionPercentages[dimension.id]! / 100,
            minHeight: 9, color: result.archetype.color, backgroundColor: const Color(0xFF393142))),
          const SizedBox(height: 15),
        ],
        const SizedBox(height: 8),
        Text(_t(context, 'Strengths to build on', 'نقاط قوة يمكنك تطويرها', 'Forces à développer'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(result.archetype.strengths, style: const TextStyle(height: 1.6)),
        const SizedBox(height: 20),
        Text(_t(context, 'A useful growth edge', 'جانب مفيد للتطوير', 'Un axe de progression'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(result.archetype.growth, style: const TextStyle(height: 1.6)),
        const SizedBox(height: 20),
        Text(_t(context, 'Try this next', 'جرّب هذه الخطوات', 'À essayer ensuite'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        for (final dimension in growth)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: Text('• ${dimension.title}: ${dimension.description}', style: const TextStyle(height: 1.5))),
        const SizedBox(height: 18),
        Text(_t(context, 'This is a self-reflection tool, not a validated clinical assessment or a fixed label. Your answers can vary by context and change over time.',
          'هذه أداة للتأمل الذاتي وليست تقييماً سريرياً معتمداً أو تصنيفاً ثابتاً. قد تختلف إجاباتك حسب السياق وتتغير مع الوقت.',
          'Cet outil sert à la réflexion personnelle. Ce n’est ni un diagnostic clinique ni une étiquette fixe. Tes réponses peuvent varier selon le contexte et évoluer.'),
          style: const TextStyle(color: Colors.white60, fontSize: 12, height: 1.6)),
        const SizedBox(height: 24),
        FilledButton(onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
          child: Text(_t(context, 'Back to MINDMATCH', 'العودة إلى MINDMATCH', 'Retour à MINDMATCH'))),
      ]),
    );
  }
}
).firstMatch(question.id);
    final index = match == null ? -1 : int.parse(match.group(1)!) - 1;
    final translations = personalityLabPromptTranslations[question.dimension];
    if (index < 0 || translations == null || index >= translations.length) return question.prompt;
    return translations[index][language == 'ar' ? 0 : 1];
  }

  String _t(String en, String ar, String fr) {
    final language = Localizations.localeOf(context).languageCode;
    return language == 'ar' ? ar : language == 'fr' ? fr : en;
  }

  Future<void> _next() async {
    if (_answers.length <= _index) return;
    if (_index < personalityLab80Questions.length - 1) {
      setState(() => _index++);
      return;
    }
    final result = assessPersonalityLab80(_answers);
    final completedAt = DateTime.now();
    await LocalAssessmentRepository.instance.save(AssessmentRecord(
      id: 'personality80:${completedAt.microsecondsSinceEpoch}',
      assessmentId: 'personality80',
      completedAt: completedAt,
      questionIds: personalityLab80Questions.map((q) => q.id).toList(growable: false),
      answers: List<int>.unmodifiable(_answers),
      reportData: {
        'archetype': result.archetype.id,
        'dimensions': result.dimensionPercentages,
      },
    ));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => PersonalityLab80ReportScreen(answers: List<int>.unmodifiable(_answers)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final q = personalityLab80Questions[_index];
    final selected = _answers.length > _index ? _answers[_index] : -1;
    final progress = (_index + 1) / personalityLab80Questions.length;
    final labels = [
      _t('Not like me', 'لا يشبهني', 'Pas comme moi'),
      _t('A little like me', 'يشبهني قليلاً', 'Un peu comme moi'),
      _t('Mostly like me', 'يشبهني غالباً', 'Plutôt comme moi'),
      _t('Very much like me', 'يشبهني كثيراً', 'Tout à fait moi'),
    ];
    final dimension = personalityLabDimensions.firstWhere((d) => d.id == q.dimension);
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('Personality Lab', 'مختبر الشخصية', 'Laboratoire de personnalité')),
        actions: [TextButton(onPressed: () => Navigator.of(context).maybePop(), child: Text(_t('Exit', 'خروج', 'Quitter')))],
      ),
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 8))),
            const SizedBox(width: 12),
            Text('${_index + 1}/80', style: const TextStyle(fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 28),
          Text(_t(dimension.title, _arabicDimension(dimension.id), _frenchDimension(dimension.id)).toUpperCase(),
            style: const TextStyle(color: Color(0xFFB99AFF), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 18),
          Text(q.prompt, style: const TextStyle(fontSize: 24, height: 1.35, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text(_t('Choose what usually describes you. There are no right or wrong answers.',
            'اختر ما يصفك غالباً. لا توجد إجابات صحيحة أو خاطئة.',
            'Choisis ce qui te décrit le plus souvent. Il n’y a pas de bonne ou de mauvaise réponse.'),
            style: const TextStyle(color: Colors.white70, height: 1.5)),
          const SizedBox(height: 22),
          Expanded(child: ListView.separated(
            itemCount: labels.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final active = selected == index;
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() {
                  if (_answers.length > _index) {
                    _answers[_index] = index;
                  } else {
                    _answers.add(index);
                  }
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: active ? const Color(0xFF382A55) : const Color(0xFF211B2D),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: active ? const Color(0xFFB99AFF) : const Color(0xFF40364F)),
                  ),
                  child: Row(children: [
                    Icon(active ? Icons.radio_button_checked : Icons.radio_button_off, color: const Color(0xFFB99AFF)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(labels[index], style: const TextStyle(fontWeight: FontWeight.w700))),
                  ]),
                ),
              );
            },
          )),
          SizedBox(width: double.infinity, child: FilledButton(
            onPressed: selected < 0 ? null : _next,
            child: Text(_index == 79 ? _t('View my report', 'عرض تقريري', 'Voir mon rapport') : _t('Continue', 'متابعة', 'Continuer')),
          )),
        ]),
      )),
    );
  }

  String _arabicDimension(String id) => const {
    'connection':'التواصل الاجتماعي','curiosity':'الفضول والاستكشاف','analysis':'التفكير التحليلي','empathy':'التعاطف وفهم الآخرين',
    'adaptability':'المرونة والتكيف','structure':'التنظيم والتخطيط','creativity':'التفكير الإبداعي','resilience':'الثبات والتعامل مع التحديات',
  }[id]!;
  String _frenchDimension(String id) => const {
    'connection':'Connexion sociale','curiosity':'Curiosité','analysis':'Pensée analytique','empathy':'Empathie',
    'adaptability':'Adaptabilité','structure':'Organisation','creativity':'Créativité','resilience':'Résilience',
  }[id]!;
}

class PersonalityLab80ReportScreen extends StatelessWidget {
  const PersonalityLab80ReportScreen({super.key, required this.answers});
  final List<int> answers;

  String _t(BuildContext context, String en, String ar, String fr) {
    final language = Localizations.localeOf(context).languageCode;
    return language == 'ar' ? ar : language == 'fr' ? fr : en;
  }

  IconData _archetypeIcon(String key) {
    switch (key) {
      case 'groups': return Icons.groups_rounded;
      case 'auto_stories': return Icons.auto_stories_rounded;
      case 'explore': return Icons.explore_rounded;
      case 'search': return Icons.search_rounded;
      case 'strategy': return Icons.account_tree_rounded;
      case 'handshake': return Icons.handshake_rounded;
      case 'support': return Icons.support_agent_rounded;
      case 'lightbulb': return Icons.lightbulb_rounded;
      case 'palette': return Icons.palette_rounded;
      case 'build': return Icons.build_rounded;
      case 'checklist': return Icons.checklist_rounded;
      case 'calendar': return Icons.calendar_month_rounded;
      case 'puzzle': return Icons.extension_rounded;
      case 'visibility': return Icons.visibility_rounded;
      case 'landscape': return Icons.landscape_rounded;
      case 'rocket': return Icons.rocket_launch_rounded;
      case 'waves': return Icons.waves_rounded;
      case 'workspace_premium': return Icons.workspace_premium_rounded;
      case 'hub': return Icons.hub_rounded;
      case 'forum': return Icons.forum_rounded;
      default: return Icons.psychology_alt_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = assessPersonalityLab80(answers);
    final dimensions = personalityLabDimensions;
    final sorted = dimensions.toList()..sort((a,b) =>
      result.dimensionPercentages[b.id]!.compareTo(result.dimensionPercentages[a.id]!));
    final growth = sorted.reversed.take(2).toList();
    return Scaffold(
      appBar: AppBar(title: Text(_t(context, 'Your personality map', 'خريطة شخصيتك', 'Ta carte de personnalité'))),
      body: ListView(padding: const EdgeInsets.all(22), children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(colors: [result.archetype.color.withOpacity(.30), const Color(0xFF211B2D)]),
            border: Border.all(color: result.archetype.color.withOpacity(.7)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_t(context, 'YOUR CURRENT PATTERN', 'نمطك الحالي', 'TON PROFIL ACTUEL'),
              style: const TextStyle(fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w900, color: Colors.white70)),
            const SizedBox(height: 10),
            Row(children: [
              Container(
                width: 54, height: 54,
                decoration: BoxDecoration(color: result.archetype.color.withOpacity(.22), borderRadius: BorderRadius.circular(17)),
                child: Icon(_archetypeIcon(result.archetype.icon), color: result.archetype.color, size: 30),
              ),
              const SizedBox(width: 13),
              Expanded(child: Text(result.archetype.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
            ]),
            const SizedBox(height: 8),
            Text(result.archetype.tagline, style: const TextStyle(fontSize: 15, height: 1.5)),
            const SizedBox(height: 18),
            Text(_t(context, 'Also present', 'جانب آخر بارز', 'Autre facette'), style: const TextStyle(color: Colors.white70)),
            Text(result.secondaryArchetype.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ]),
        ),
        const SizedBox(height: 26),
        Text(_t(context, 'Your eight dimensions', 'أبعادك الثمانية', 'Tes huit dimensions'), style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(_t(context, 'These percentages show your answers within this reflection questionnaire, not a comparison with other people.',
          'تعكس هذه النسب إجاباتك داخل هذا الاستبيان التأملي، ولا تقارنك بالآخرين.',
          'Ces pourcentages reflètent tes réponses à ce questionnaire, pas une comparaison avec les autres.'),
          style: const TextStyle(color: Colors.white70, height: 1.5)),
        const SizedBox(height: 16),
        for (final dimension in sorted) ...[
          Row(children: [
            Expanded(child: Text(dimension.title, style: const TextStyle(fontWeight: FontWeight.w700))),
            Text('${result.dimensionPercentages[dimension.id]}%', style: const TextStyle(fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 7),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(
            value: result.dimensionPercentages[dimension.id]! / 100,
            minHeight: 9, color: result.archetype.color, backgroundColor: const Color(0xFF393142))),
          const SizedBox(height: 15),
        ],
        const SizedBox(height: 8),
        Text(_t(context, 'Strengths to build on', 'نقاط قوة يمكنك تطويرها', 'Forces à développer'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(result.archetype.strengths, style: const TextStyle(height: 1.6)),
        const SizedBox(height: 20),
        Text(_t(context, 'A useful growth edge', 'جانب مفيد للتطوير', 'Un axe de progression'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(result.archetype.growth, style: const TextStyle(height: 1.6)),
        const SizedBox(height: 20),
        Text(_t(context, 'Try this next', 'جرّب هذه الخطوات', 'À essayer ensuite'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        for (final dimension in growth)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: Text('• ${dimension.title}: ${dimension.description}', style: const TextStyle(height: 1.5))),
        const SizedBox(height: 18),
        Text(_t(context, 'This is a self-reflection tool, not a validated clinical assessment or a fixed label. Your answers can vary by context and change over time.',
          'هذه أداة للتأمل الذاتي وليست تقييماً سريرياً معتمداً أو تصنيفاً ثابتاً. قد تختلف إجاباتك حسب السياق وتتغير مع الوقت.',
          'Cet outil sert à la réflexion personnelle. Ce n’est ni un diagnostic clinique ni une étiquette fixe. Tes réponses peuvent varier selon le contexte et évoluer.'),
          style: const TextStyle(color: Colors.white60, fontSize: 12, height: 1.6)),
        const SizedBox(height: 24),
        FilledButton(onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
          child: Text(_t(context, 'Back to MINDMATCH', 'العودة إلى MINDMATCH', 'Retour à MINDMATCH'))),
      ]),
    );
  }
}
