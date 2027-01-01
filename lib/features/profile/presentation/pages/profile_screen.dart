import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mindmatch/app/app_locale.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/core/widgets/mindmatch_asset_image.dart';
import 'package:mindmatch/features/profile/data/mindmatch_profile.dart';
import 'package:mindmatch/features/profile/presentation/pages/privacy_settings_screen.dart';
import 'package:mindmatch/core/assessment/assessment_record.dart';
import 'package:mindmatch/core/assessment/local_assessment_repository.dart';
import 'package:mindmatch/features/history/presentation/pages/history_screen.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/journey/presentation/mind_journey_screen.dart';
import 'package:mindmatch/features/reminders/presentation/reminder_settings_screen.dart';
import 'package:mindmatch/features/history/presentation/pages/weekly_wrapped_screen.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _regionController = TextEditingController();
  bool _saving = false;
  bool _photoBusy = false;

  Future<void> _pickAvatar() async {
    if (_photoBusy) return;
    setState(() => _photoBusy = true);
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 82, maxWidth: 900);
      if (picked == null || !mounted) return;
      final directory = await getApplicationDocumentsDirectory();
      final extension = picked.path.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
      final destination = File('${directory.path}/mindmatch-avatar.$extension');
      await File(picked.path).copy(destination.path);
      await MindMatchProfile.instance.updateAvatar(destination.path);
    } catch (_) {
      if (mounted) {
        final language = AppStrings.of(context).languageCode;
        final message = language == 'ar'
            ? 'تعذر حفظ الصورة. جرّب اختيار صورة أخرى.'
            : language == 'fr'
                ? 'Impossible d’enregistrer cette photo. Essaie une autre image.'
                : 'Could not save this photo. Please choose another image.';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    await Future.wait([MindMatchProfile.instance.load(), MindMatchJourney.instance.load()]);
    if (!mounted) return;
    final profile = MindMatchProfile.instance.snapshot.value;
    _nameController.text = profile.displayName;
    _bioController.text = profile.bio;
    _regionController.text = profile.region;
    setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _regionController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    setState(() => _saving = true);
    try {
      await MindMatchProfile.instance.update(
        displayName: _nameController.text,
        bio: _bioController.text,
        region: _regionController.text,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.of(context).t('profileSaved'))),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      final language = AppStrings.of(context).languageCode;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(language == 'ar'
            ? 'تعذر حفظ الملف الشخصي. يرجى المحاولة مرة أخرى.'
            : language == 'fr'
                ? 'Impossible d’enregistrer le profil. Réessaie.'
                : 'Could not save the profile. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 116),
          children: [
            Text(s.t('profileEyebrow'), style: TextStyle(color: mindLilac, fontSize: 10, letterSpacing: language == 'ar' ? 0 : 1.5, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(s.t('profileTitle'), style: TextStyle(fontSize: 29, height: 1.15, fontWeight: FontWeight.w900, letterSpacing: language == 'ar' ? 0 : -.6)),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: MindMatchAssetImage(
                assetPath: 'assets/images/home/mind_passport_constellation.webp',
                height: 154,
                width: double.infinity,
                fallbackIcon: Icons.account_circle_outlined,
              ),
            ),
            const SizedBox(height: 18),
            ValueListenableBuilder<MindMatchProfileSnapshot>(
              valueListenable: MindMatchProfile.instance.snapshot,
              builder: (context, profile, _) => ValueListenableBuilder<MindJourneySnapshot>(
                valueListenable: MindMatchJourney.instance.snapshot,
                builder: (context, journey, _) => Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: journey.level >= 4
                      ? const [Color(0xFF493B70), Color(0xFF1A1628)]
                      : const [Color(0xFF3A2A5B), Color(0xFF1A1628)]),
                  border: Border.all(color: journey.level >= 2 ? mindGold.withOpacity(.7) : const Color(0xFF725A9B)),
                ),
                child: Column(children: [
                  Stack(alignment: Alignment.bottomRight, children: [
                    Container(
                      width: 84, height: 84, alignment: Alignment.center,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: mindPurple.withOpacity(.18),
                        border: Border.all(color: journey.level >= 2 ? mindGold : mindLilac.withOpacity(.65), width: journey.level >= 2 ? 3 : 2)),
                      clipBehavior: Clip.antiAlias,
                      child: profile.avatarPath.isNotEmpty && File(profile.avatarPath).existsSync()
                          ? Image.file(File(profile.avatarPath), width: 84, height: 84, fit: BoxFit.cover)
                          : Text(profile.displayName.isEmpty ? '✦' : String.fromCharCode(profile.displayName.runes.first).toUpperCase(), style: const TextStyle(color: mindLilac, fontSize: 30, fontWeight: FontWeight.w900)),
                    ),
                    Material(color: mindPurple, shape: const CircleBorder(),
                      child: InkWell(onTap: _photoBusy ? null : _pickAvatar, customBorder: const CircleBorder(),
                        child: Padding(padding: const EdgeInsets.all(7), child: _photoBusy ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.camera_alt_rounded, size: 15, color: Color(0xFF160F25)))),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Text(profile.displayName.isEmpty ? s.t('guestMode') : profile.displayName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(language == 'ar' ? 'المستوى ${journey.level} · ${journey.totalXp} XP' : language == 'fr' ? 'Niveau ${journey.level} · ${journey.totalXp} XP' : 'Level ${journey.level} · ${journey.totalXp} XP',
                    style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900)),
                  if (journey.level >= 3) ...[
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: mindGold.withOpacity(.12), borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: mindGold.withOpacity(.45))),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.military_tech_rounded, color: mindGold, size: 13),
                        const SizedBox(width: 5),
                        Text(language == 'ar' ? 'شارة باحث المنظورات' : language == 'fr' ? 'Badge chercheur de perspectives' : 'Perspective Seeker badge',
                          style: const TextStyle(color: mindGold, fontSize: 9, fontWeight: FontWeight.w900)),
                      ]),
                    ),
                  ],
                  if (profile.region.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(profile.region, style: const TextStyle(color: mindMuted, fontSize: 12)),
                  ],
                  if (profile.bio.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(profile.bio, textAlign: TextAlign.center, style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.55)),
                  ],
                  const SizedBox(height: 8),
                  Text(s.t('guestModeBody'), textAlign: TextAlign.center, style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5)),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(20)),
                    child: Text(s.t('localPrivate'), style: const TextStyle(color: mindLilac, fontSize: 9, fontWeight: FontWeight.w900)),
                  ),
                ]),
              ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: mindSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: mindPurple.withOpacity(.55)),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                leading: Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: mindPurple.withOpacity(.16),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(Icons.auto_awesome_rounded, color: mindLilac),
                ),
                title: Text(
                  language == 'ar' ? 'رحلة العقل وجواز العقل' : language == 'fr' ? 'Parcours et passeport mental' : 'Mind Journey & Passport',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                ),
                subtitle: Text(
                  language == 'ar' ? 'اكتشف تقدمك والموضوعات التي فتحتها' : language == 'fr' ? 'Suis ta progression et tes découvertes' : 'Track your progress and discoveries',
                  style: const TextStyle(color: mindMuted, fontSize: 10),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: mindLilac),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MindJourneyScreen()),
                ),
              ),
            ),
            const SizedBox(height: 14),
            FutureBuilder<List<AssessmentRecord>>(
              future: LocalAssessmentRepository.instance.load(),
              builder: (context, snapshot) {
                final records = snapshot.data ?? const <AssessmentRecord>[];
                final latest = records.isEmpty ? null : records.first;
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: mindSurface,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: const Color(0xFF493B60)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Icon(Icons.insights_rounded, color: mindLilac, size: 19),
                        const SizedBox(width: 9),
                        Expanded(child: Text(
                          language == 'ar' ? 'نتائجك وتقدمك' : language == 'fr' ? 'Résultats et progression' : 'Your results & progress',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
                        )),
                        Text(
                          '${records.length}',
                          style: const TextStyle(color: mindGold, fontSize: 15, fontWeight: FontWeight.w900),
                        ),
                      ]),
                      const SizedBox(height: 8),
                      Text(
                        latest == null
                            ? (language == 'ar' ? 'ستظهر نتائج اختباراتك هنا بعد إكمالها.' : language == 'fr' ? 'Tes résultats apparaîtront ici après tes tests.' : 'Your assessment results will appear here as you complete them.')
                            : (language == 'ar' ? 'آخر تقييم: ${latest.assessmentId}' : language == 'fr' ? 'Dernière évaluation : ${latest.assessmentId}' : 'Latest assessment: ${latest.assessmentId}'),
                        style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45),
                      ),
                      const SizedBox(height: 10),
                      ValueListenableBuilder<MindJourneySnapshot>(
                        valueListenable: MindMatchJourney.instance.snapshot,
                        builder: (context, journey, _) => Row(children: [
                          const Icon(Icons.auto_awesome_rounded, color: mindGold, size: 15),
                          const SizedBox(width: 6),
                          Text(
                            '${journey.totalXp} XP',
                            style: const TextStyle(color: mindGold, fontSize: 10, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            language == 'ar' ? 'المستوى ${journey.level}' : language == 'fr' ? 'Niveau ${journey.level}' : 'Level ${journey.level}',
                            style: const TextStyle(color: mindMuted, fontSize: 10, fontWeight: FontWeight.w700),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                            builder: (_) => const HistoryScreen(),
                          )),
                          icon: const Icon(Icons.history_rounded, size: 16),
                          label: Text(language == 'ar' ? 'عرض سجل النتائج' : language == 'fr' ? 'Voir l’historique' : 'View results history'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(s.t('profileEditTitle'), style: TextStyle(color: mindLilac, fontSize: 12, letterSpacing: language == 'ar' ? 0 : 1.1, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            _ProfileField(controller: _nameController, label: s.t('profileName'), hint: s.t('profileNameHint'), maxLength: 28),
            const SizedBox(height: 10),
            _ProfileField(controller: _bioController, label: s.t('profileBio'), hint: s.t('profileBioHint'), maxLength: 120, maxLines: 3),
            const SizedBox(height: 10),
            _ProfileField(controller: _regionController, label: s.t('profileRegion'), hint: s.t('profileRegionHint'), maxLength: 48),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: _saving ? null : _saveProfile,
                icon: _saving
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.save_rounded, size: 17),
                label: Text(s.t('profileSave'), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: language == 'ar' ? 0 : .4)),
                style: FilledButton.styleFrom(backgroundColor: mindPurple, foregroundColor: const Color(0xFF160F25), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              ),
            ),
            const SizedBox(height: 22),
            Text(language == 'ar' ? 'تقاريرك وإنجازاتك' : language == 'fr' ? 'Rapports et progression' : 'REPORTS & PROGRESS',
              style: const TextStyle(color: mindLilac, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
            const SizedBox(height: 9),
            Container(
              decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(18), border: Border.all(color: mindBorder)),
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.library_books_outlined, color: mindLilac),
                  title: Text(language == 'ar' ? 'مكتبة التقارير' : language == 'fr' ? 'Bibliothèque de rapports' : 'Report library',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                  subtitle: Text(language == 'ar' ? 'راجع نتائجك وتقارير الاختبارات السابقة' : language == 'fr' ? 'Consulte tes résultats précédents' : 'Review saved assessment results',
                    style: const TextStyle(color: mindMuted, fontSize: 10)),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, color: mindMuted, size: 15),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HistoryScreen())),
                ),
                const Divider(height: 1, color: Color(0xFF352B4A)),
                ListTile(
                  leading: const Icon(Icons.auto_awesome_rounded, color: mindGold),
                  title: Text('Weekly Wrapped', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                  subtitle: Text(language == 'ar' ? 'ملخص نشاطك خلال آخر سبعة أيام' : language == 'fr' ? 'Ton récap des sept derniers jours' : 'Your last seven days at a glance',
                    style: const TextStyle(color: mindMuted, fontSize: 10)),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, color: mindMuted, size: 15),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WeeklyWrappedScreen())),
                ),
              ]),
            ),
            const SizedBox(height: 25),
            Text(s.t('settingsTitle'), style: TextStyle(color: mindLilac, fontSize: 12, letterSpacing: language == 'ar' ? 0 : 1.1, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFF352B4A))),
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.language_rounded, color: mindLilac),
                  title: Text(s.t('languageSetting'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  subtitle: Text(s.t('languageSettingBody'), style: const TextStyle(color: mindMuted, fontSize: 11)),
                  trailing: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: language,
                      dropdownColor: mindSurfaceRaised,
                      items: const [
                        DropdownMenuItem(value: 'en', child: Text('EN')),
                        DropdownMenuItem(value: 'ar', child: Text('عربي')),
                        DropdownMenuItem(value: 'fr', child: Text('FR')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setMindLocale(Locale(value));
                        }
                      },
                    ),
                  ),
                ),
                const Divider(height: 1, color: Color(0xFF352B4A)),
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined, color: mindLilac),
                  title: Text(language == 'ar' ? 'التذكيرات الاختيارية' : language == 'fr' ? 'Rappels facultatifs' : 'Optional reminders',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                  subtitle: Text(language == 'ar' ? 'اختر وقتاً مناسباً أو أوقفها تماماً' : language == 'fr' ? 'Choisis une heure ou désactive-les' : 'Choose a time or keep them turned off',
                    style: const TextStyle(color: mindMuted, fontSize: 10)),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, color: mindMuted, size: 16),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const ReminderSettingsScreen(),
                  )),
                ),
                const Divider(height: 1, color: Color(0xFF352B4A)),
                ListTile(
                  leading: const Icon(Icons.shield_outlined, color: mindLilac),
                  title: Text(s.t('privacySetting'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                  subtitle: Text(s.t('privacySettingBody'), style: const TextStyle(color: mindMuted, fontSize: 10)),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, color: mindMuted, size: 15),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const PrivacySettingsScreen(),
                  )),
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
            Center(child: Text('MINDMATCH  ·  3.0', style: const TextStyle(color: mindMuted, fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w800))),
          ],
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.maxLength,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLength;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLength: maxLength,
      maxLines: maxLines,
      textCapitalization: TextCapitalization.sentences,
      style: const TextStyle(fontSize: 14, height: 1.4, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterStyle: const TextStyle(color: mindMuted, fontSize: 9),
        filled: true,
        fillColor: mindSurface,
        labelStyle: const TextStyle(color: mindLilac, fontSize: 11),
        hintStyle: const TextStyle(color: mindMuted, fontSize: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF352B4A))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF352B4A))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: mindPurple, width: 1.5)),
      ),
    );
  }
}
