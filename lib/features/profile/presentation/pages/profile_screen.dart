import 'package:flutter/material.dart';
import 'package:mindmatch/app/app_locale.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return Scaffold(
      body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(22, 24, 22, 110), children: [
        Text(s.t('profileEyebrow'), style: const TextStyle(color: mindLilac, fontSize: 9, letterSpacing: 2, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(s.t('profileTitle'), style: const TextStyle(fontSize: 31, fontWeight: FontWeight.w900, letterSpacing: -.8)),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF3A2A5B), Color(0xFF1A1628)]),
            border: Border.all(color: const Color(0xFF725A9B)),
          ),
          child: Column(children: [
            Container(width: 76, height: 76, decoration: BoxDecoration(shape: BoxShape.circle, color: mindPurple.withOpacity(.18), border: Border.all(color: mindLilac.withOpacity(.5))),
              child: const Icon(Icons.person_rounded, color: mindLilac, size: 39)),
            const SizedBox(height: 12),
            Text(s.t('guestMode'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            const SizedBox(height: 5),
            Text(s.t('guestModeBody'), textAlign: TextAlign.center, style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5)),
            const SizedBox(height: 14),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(20)),
              child: Text(s.t('localPrivate'), style: const TextStyle(color: mindLilac, fontSize: 9, fontWeight: FontWeight.w900))),
          ]),
        ),
        const SizedBox(height: 25),
        Text(s.t('settingsTitle'), style: const TextStyle(color: mindLilac, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFF352B4A))),
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.language_rounded, color: mindLilac),
              title: Text(s.t('languageSetting'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              subtitle: Text(s.t('languageSettingBody'), style: const TextStyle(color: mindMuted, fontSize: 10)),
              trailing: DropdownButtonHideUnderline(child: DropdownButton<String>(
                value: language, dropdownColor: mindSurfaceRaised,
                items: const [DropdownMenuItem(value: 'en', child: Text('EN')), DropdownMenuItem(value: 'ar', child: Text('عربي')), DropdownMenuItem(value: 'fr', child: Text('FR'))],
                onChanged: (value) { if (value != null) mindLocale.value = Locale(value); },
              )),
            ),
            const Divider(height: 1, color: Color(0xFF352B4A)),
            ListTile(
              leading: const Icon(Icons.shield_outlined, color: mindLilac),
              title: Text(s.t('privacySetting'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              subtitle: Text(s.t('privacySettingBody'), style: const TextStyle(color: mindMuted, fontSize: 10)),
              trailing: const Icon(Icons.lock_outline_rounded, color: mindMuted, size: 18),
            ),
            const Divider(height: 1, color: Color(0xFF352B4A)),
            ListTile(
              leading: const Icon(Icons.cloud_off_rounded, color: mindLilac),
              title: Text(s.t('accountComing'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              subtitle: Text(s.t('accountComingBody'), style: const TextStyle(color: mindMuted, fontSize: 10)),
              trailing: const Icon(Icons.info_outline_rounded, color: mindMuted, size: 18),
            ),
          ]),
        ),
        const SizedBox(height: 20),
        Center(child: Text('MINDMATCH  ·  2.0 FOUNDATION', style: const TextStyle(color: mindMuted, fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w800))),
      ])),
    );
  }
}
