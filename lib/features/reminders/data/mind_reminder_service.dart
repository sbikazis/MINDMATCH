import 'dart:convert';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class MindReminderSettings {
  const MindReminderSettings({this.enabled = false, this.hour = 18, this.minute = 0});
  final bool enabled;
  final int hour;
  final int minute;
}

class MindReminderService {
  MindReminderService._();
  static final instance = MindReminderService._();

  static const _notificationId = 301;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  MindReminderSettings settings = const MindReminderSettings();

  Future<File> _settingsFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/mindmatch-reminders.json');
  }

  Future<void> initialize() async {
    if (!_initialized) {
      tz_data.initializeTimeZones();
      final localTimezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTimezone.identifier));
      await _plugin.initialize(const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ));
      _initialized = true;
    }
    try {
      final file = await _settingsFile();
      if (await file.exists()) {
        final json = jsonDecode(await file.readAsString());
        if (json is Map<String, dynamic>) {
          settings = MindReminderSettings(
            enabled: json['enabled'] == true,
            hour: (json['hour'] is int ? json['hour'] as int : 18).clamp(0, 23).toInt(),
            minute: (json['minute'] is int ? json['minute'] as int : 0).clamp(0, 59).toInt(),
          );
        }
      }
    } catch (_) {
      settings = const MindReminderSettings();
    }
    if (settings.enabled) {
      await _schedule(settings.hour, settings.minute);
    }
  }

  Future<bool> enableAt({required int hour, required int minute}) async {
    await initialize();
    if (hour < 8 || hour >= 21 || minute < 0 || minute > 59) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final androidGranted = await android?.requestNotificationsPermission() ?? true;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    final iosGranted = await ios?.requestPermissions(alert: true, badge: true, sound: true) ?? true;
    if (!androidGranted || !iosGranted) return false;
    settings = MindReminderSettings(enabled: true, hour: hour, minute: minute);
    await _persist();
    await _schedule(hour, minute);
    return true;
  }

  Future<void> disable() async {
    await initialize();
    await _plugin.cancel(_notificationId);
    settings = MindReminderSettings(hour: settings.hour, minute: settings.minute);
    await _persist();
  }

  Future<void> _schedule(int hour, int minute) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'mindmatch_daily_reminder',
        'Daily discovery reminders',
        channelDescription: 'Optional reminders to explore a new MINDMATCH moment.',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.cancel(_notificationId);
    await _plugin.zonedSchedule(
      _notificationId,
      'A new moment is waiting',
      'Take a little time for a fresh MINDMATCH discovery.',
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _persist() async {
    try {
      final file = await _settingsFile();
      await file.writeAsString(jsonEncode({
        'version': 1,
        'enabled': settings.enabled,
        'hour': settings.hour,
        'minute': settings.minute,
      }), flush: true);
    } catch (_) {
      // Scheduling is still active for the current installation session.
    }
  }
}
