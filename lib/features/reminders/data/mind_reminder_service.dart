import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:mindmatch/app/mindmatch_navigation.dart';
import 'package:mindmatch/features/daily/presentation/daily_mind_moment_screen.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class MindReminderSettings {
  const MindReminderSettings({
    this.enabled = false,
    this.hour = 18,
    this.minute = 0,
    this.languageCode = 'ar',
  });
  final bool enabled;
  final int hour;
  final int minute;
  final String languageCode;
}

class MindReminderService {
  MindReminderService._();
  static final instance = MindReminderService._();

  static const _notificationId = 301;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _launchHandled = false;
  MindReminderSettings settings = const MindReminderSettings();

  Future<File> _settingsFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/mindmatch-reminders.json');
  }

  Future<void> initialize({String? languageCode}) async {
    if (!_initialized) {
      tz_data.initializeTimeZones();
      final localTimezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTimezone));
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: _onNotificationResponse,
      );
      _initialized = true;

      // A notification tap can launch a terminated app. Handle it only after
      // the first frame so the root navigator is mounted.
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (!_launchHandled &&
          launch?.didNotificationLaunchApp == true &&
          launch?.notificationResponse?.payload == 'daily_moment') {
        _launchHandled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => _openDailyMoment());
      }
    }

    try {
      final file = await _settingsFile();
      if (await file.exists()) {
        final json = jsonDecode(await file.readAsString());
        if (json is Map<String, dynamic>) {
          final storedLanguage = json['languageCode'];
          settings = MindReminderSettings(
            enabled: json['enabled'] == true,
            hour: (json['hour'] is int ? json['hour'] as int : 18).clamp(0, 23).toInt(),
            minute: (json['minute'] is int ? json['minute'] as int : 0).clamp(0, 59).toInt(),
            languageCode: storedLanguage is String && const ['ar', 'en', 'fr'].contains(storedLanguage)
                ? storedLanguage
                : 'ar',
          );
        }
      }
    } catch (_) {
      settings = const MindReminderSettings();
    }

    if (languageCode != null && const ['ar', 'en', 'fr'].contains(languageCode)) {
      settings = MindReminderSettings(
        enabled: settings.enabled,
        hour: settings.hour,
        minute: settings.minute,
        languageCode: languageCode,
      );
      if (settings.enabled) await _persist();
    }
    if (settings.enabled) {
      await _schedule(settings.hour, settings.minute, settings.languageCode);
    }
  }

  void _onNotificationResponse(NotificationResponse response) {
    if (response.payload == 'daily_moment') _openDailyMoment();
  }

  void _openDailyMoment() {
    final navigator = mindmatchNavigatorKey.currentState;
    if (navigator != null) {
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => const DailyMindMomentScreen(),
      ));
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mindmatchNavigatorKey.currentState?.push(MaterialPageRoute<void>(
        builder: (_) => const DailyMindMomentScreen(),
      ));
    });
  }

  Future<bool> enableAt({
    required int hour,
    required int minute,
    required String languageCode,
  }) async {
    await initialize(languageCode: languageCode);
    if (hour < 8 || hour >= 21 || minute < 0 || minute > 59) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final androidGranted = await android?.requestNotificationsPermission() ?? true;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    final iosGranted = await ios?.requestPermissions(alert: true, badge: true, sound: true) ?? true;
    if (!androidGranted || !iosGranted) return false;
    settings = MindReminderSettings(
      enabled: true,
      hour: hour,
      minute: minute,
      languageCode: const ['ar', 'en', 'fr'].contains(languageCode) ? languageCode : 'ar',
    );
    await _persist();
    await _schedule(hour, minute, settings.languageCode);
    return true;
  }

  Future<void> disable() async {
    await initialize();
    await _plugin.cancel(_notificationId);
    settings = MindReminderSettings(
      hour: settings.hour,
      minute: settings.minute,
      languageCode: settings.languageCode,
    );
    await _persist();
  }

  ({String title, String body, String channel, String description}) _copy(String languageCode) {
    switch (languageCode) {
      case 'en':
        return (
          title: 'A new moment is waiting',
          body: 'Take a little time for a fresh MINDMATCH discovery.',
          channel: 'Daily discovery reminders',
          description: 'Optional reminders to explore a new MINDMATCH moment.',
        );
      case 'fr':
        return (
          title: 'Un nouveau moment vous attend',
          body: 'Accordez-vous un instant pour une nouvelle découverte MINDMATCH.',
          channel: 'Rappels de découverte quotidienne',
          description: 'Rappels facultatifs pour découvrir un nouveau moment MINDMATCH.',
        );
      default:
        return (
          title: 'لحظة جديدة بانتظارك',
          body: 'خصص وقتاً قصيراً لاكتشاف جديد في MINDMATCH.',
          channel: 'تذكيرات الاكتشاف اليومي',
          description: 'تذكيرات اختيارية لاكتشاف لحظة جديدة في MINDMATCH.',
        );
    }
  }

  Future<void> _schedule(int hour, int minute, String languageCode) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    final copy = _copy(languageCode);
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'mindmatch_daily_reminder',
        copy.channel,
        channelDescription: copy.description,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    await _plugin.cancel(_notificationId);
    await _plugin.zonedSchedule(
      _notificationId,
      copy.title,
      copy.body,
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'daily_moment',
    );
  }

  Future<void> _persist() async {
    try {
      final file = await _settingsFile();
      final temporary = File('${file.path}.tmp');
      await temporary.writeAsString(jsonEncode({
        'version': 2,
        'enabled': settings.enabled,
        'hour': settings.hour,
        'minute': settings.minute,
        'languageCode': settings.languageCode,
      }), flush: true);
      // Avoid leaving a truncated settings file if the app closes mid-write.
      await temporary.rename(file.path);
    } catch (_) {
      // Scheduling remains available for the current installation session.
    }
  }
}
