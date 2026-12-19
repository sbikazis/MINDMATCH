import 'package:flutter/material.dart';
import 'package:mindmatch/app/app_locale.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/reminders/data/mind_reminder_service.dart';

class ReminderSettingsScreen extends StatefulWidget {
  const ReminderSettingsScreen({super.key});

  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  TimeOfDay _time = const TimeOfDay(hour: 18, minute: 0);
  bool _enabled = false;
  bool _loading = true;

  String _copy(String en, String ar, String fr) {
    final lang = Localizations.localeOf(context).languageCode;
    return lang == 'ar' ? ar : lang == 'fr' ? fr : en;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await MindReminderService.instance.initialize();
    if (!mounted) return;
    final settings = MindReminderService.instance.settings;
    setState(() {
      _enabled = settings.enabled;
      _time = TimeOfDay(hour: settings.hour, minute: settings.minute);
      _loading = false;
    });
  }

  Future<void> _chooseTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      helpText: _copy('Choose your daily reminder', 'اختر وقت التذكير اليومي', 'Choisir le rappel quotidien'),
    );
    if (picked == null || !mounted) return;
    if (picked.hour < 8 || picked.hour >= 21) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
        _copy('Choose a time between 8:00 AM and 9:00 PM to respect quiet hours.',
          'اختر وقتاً بين الثامنة صباحاً والتاسعة مساءً احتراماً لساعات الهدوء.',
          'Choisis une heure entre 8 h et 21 h pour respecter les heures calmes.'),
      )));
      return;
    }
    setState(() => _time = picked);
    if (_enabled) await _save(true);
  }

  Future<void> _save(bool enabled) async {
    if (enabled) {
      final allowed = await MindReminderService.instance.enableAt(
        hour: _time.hour,
        minute: _time.minute,
        languageCode: mindLocale.value.languageCode,
      );
      if (!mounted) return;
      if (!allowed) {
        setState(() => _enabled = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
          _copy('Notifications were not enabled. You can still use every app feature.',
            'لم يتم تفعيل الإشعارات. يمكنك الاستمرار في استخدام جميع ميزات التطبيق.',
            'Les notifications ne sont pas activées. Toutes les fonctions restent disponibles.'),
        )));
        return;
      }
    } else {
      await MindReminderService.instance.disable();
    }
    if (mounted) setState(() => _enabled = enabled);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mindBackground,
      appBar: AppBar(
        backgroundColor: mindBackground,
        title: Text(_copy('REMINDERS', 'التذكيرات', 'RAPPELS'),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1)),
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(padding: const EdgeInsets.all(22), children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Color(0xFF49316F), Color(0xFF211832), Color(0xFF15121F)]),
                border: Border.all(color: const Color(0xFF8065B4)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.notifications_active_outlined, color: mindGold, size: 32),
                const SizedBox(height: 14),
                Text(_copy('A gentle nudge, on your terms.', 'تذكير لطيف، في الوقت الذي تختاره.', 'Un rappel discret, à ton rythme.'),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, height: 1.3)),
                const SizedBox(height: 8),
                Text(_copy('Choose one optional local reminder each day. Nothing is sent to a server, and the app works normally if you keep reminders off.',
                  'اختر تذكيراً محلياً اختيارياً واحداً يومياً. لا تُرسل بيانات التذكير إلى خادم، ويظل التطبيق يعمل بشكل طبيعي إذا أبقيت التذكيرات متوقفة.',
                  'Choisis un rappel local facultatif par jour. Rien n’est envoyé à un serveur et l’application fonctionne normalement si tu les désactives.'),
                  style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.55)),
              ]),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(18), border: Border.all(color: mindBorder)),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _enabled,
                activeColor: mindPurple,
                title: Text(_copy('Daily discovery reminder', 'تذكير الاكتشاف اليومي', 'Rappel de découverte quotidien'),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                subtitle: Text(_copy('One reminder per day. You can turn it off anytime.', 'تذكير واحد يومياً. يمكنك إيقافه في أي وقت.', 'Un rappel par jour. Tu peux le désactiver à tout moment.'),
                  style: const TextStyle(color: mindMuted, fontSize: 10)),
                onChanged: (value) => _save(value),
              ),
            ),
            const SizedBox(height: 12),
            Material(
              color: mindSurface,
              borderRadius: BorderRadius.circular(18),
              child: ListTile(
                enabled: true,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: mindBorder)),
                leading: const Icon(Icons.schedule_rounded, color: mindLilac),
                title: Text(_copy('Reminder time', 'وقت التذكير', 'Heure du rappel'),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                subtitle: Text(_copy('Quiet hours: 9:00 PM – 8:00 AM', 'ساعات الهدوء: 9 مساءً – 8 صباحاً', 'Heures calmes : 21 h – 8 h'),
                  style: const TextStyle(color: mindMuted, fontSize: 10)),
                trailing: Text(_time.format(context), style: const TextStyle(color: mindLilac, fontWeight: FontWeight.w900, fontSize: 16)),
                onTap: _chooseTime,
              ),
            ),
            const SizedBox(height: 16),
            Text(_copy('Notifications are local and optional. If permission is denied, no reminder is scheduled and no feature is locked.',
              'الإشعارات محلية واختيارية. إذا رُفض الإذن فلن يُجدول أي تذكير ولن تُحجب أي ميزة.',
              'Les notifications sont locales et facultatives. Si l’autorisation est refusée, aucun rappel n’est programmé et aucune fonction n’est bloquée.'),
              style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.55)),
          ]),
    );
  }
}
