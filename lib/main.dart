import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mindmatch/app/mindmatch_app.dart';
import 'package:mindmatch/features/ads/data/mindmatch_ads.dart';
import 'package:mindmatch/features/daily/data/mindmatch_retention.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/profile/data/mindmatch_profile.dart';
import 'package:mindmatch/app/app_locale.dart';
import 'package:mindmatch/features/reminders/data/mind_reminder_service.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';

Future<void> _runStartupTask(
  String name,
  Future<void> Function() task,
) async {
  try {
    await task();
  } catch (error, stackTrace) {
    // Startup conveniences must never prevent the core quiz from opening.
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'MINDMATCH startup',
        context: ErrorDescription('while initializing $name'),
      ),
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The entry gate needs the saved profile state before choosing onboarding or Home.
  await _runStartupTask('private profile and preferences', () async {
    await MindMatchProfile.instance.load();
    mindLocale.value = Locale(MindMatchProfile.instance.snapshot.value.localeCode);
  });

  runApp(const MindMatchApp());

  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(_runStartupTask(
      'localized daily reminder',
      () async {
        await MindReminderService.instance.initialize(
          languageCode: MindMatchProfile.instance.snapshot.value.localeCode,
        );
        mindLocale.addListener(() {
          unawaited(_runStartupTask(
            'localized daily reminder',
            () => MindReminderService.instance.initialize(
              languageCode: mindLocale.value.languageCode,
            ),
          ));
        });
      },
    ));
    unawaited(_runStartupTask(
      'local Mind Journey progress',
      MindMatchJourney.instance.load,
    ));
    unawaited(_runStartupTask(
      'daily challenge history',
      MindMatchRetention.instance.load,
    ));
    unawaited(_runStartupTask(
      'private quiz history',
      MindMatchHistory.instance.load,
    ));
    unawaited(_runStartupTask(
      'ad consent and SDK',
      MindMatchAds.instance.initialize,
    ));
  });
}
