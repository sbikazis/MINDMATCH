import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mindmatch/features/profile/data/mindmatch_profile.dart';

final ValueNotifier<Locale> mindLocale = ValueNotifier(const Locale('en'));

void setMindLocale(Locale locale) {
  if (!const {'en', 'ar', 'fr'}.contains(locale.languageCode)) return;
  mindLocale.value = locale;
  unawaited(MindMatchProfile.instance.updateLocale(locale.languageCode));
}
