import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/app/app_locale.dart';
import 'package:mindmatch/features/profile/data/mindmatch_profile.dart';

class MindMatchOnboardingScreen extends StatefulWidget {
  const MindMatchOnboardingScreen({super.key, required this.onComplete});
  final VoidCallback onComplete;

  @override
  State<MindMatchOnboardingScreen> createState() => _MindMatchOnboardingScreenState();
}

class _MindMatchOnboardingScreenState extends State<MindMatchOnboardingScreen> {
  final _nameController = TextEditingController();
  String _avatarPath = '';
  bool _saving = false;
  bool _photoBusy = false;

  String get _language => Localizations.localeOf(context).languageCode;
  String _copy(String en, String ar, String fr) =>
      _language == 'ar' ? ar : _language == 'fr' ? fr : en;

  Future<void> _pickAvatar() async {
    if (_photoBusy) return;
    setState(() => _photoBusy = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 82,
        maxWidth: 900,
      );
      if (picked == null || !mounted) return;
      final directory = await getApplicationDocumentsDirectory();
      final extension = picked.path.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
      final destination = File('${directory.path}/mindmatch-avatar.$extension');
      await File(picked.path).copy(destination.path);
      if (mounted) setState(() => _avatarPath = destination.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_copy(
          'Could not save this photo. Please try another image.',
          'تعذر حفظ الصورة. جرّب صورة أخرى.',
          'Impossible d’enregistrer cette photo. Essaie une autre image.',
        )),
      ));
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  Future<void> _continue() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _saving) return;
    setState(() => _saving = true);
    await MindMatchProfile.instance.update(displayName: name, bio: '', region: '');
    if (_avatarPath.isNotEmpty) {
      await MindMatchProfile.instance.updateAvatar(_avatarPath);
    }
    if (!mounted) return;
    widget.onComplete();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = _language;
    final rtl = language == 'ar';
    final name = _nameController.text.trim();
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: mindBackground,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
                children: [
                  Center(
                    child: Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(21),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B65FF), Color(0xFFEC68CE)],
                        ),
                        boxShadow: [BoxShadow(color: mindPurple.withOpacity(.3), blurRadius: 28)],
                      ),
                      child: const Icon(Icons.all_inclusive_rounded, size: 34, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    _copy('YOUR MINDVERSE STARTS HERE', 'تبدأ رحلتك هنا', 'TON UNIVERS COMMENCE ICI'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.4),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _copy('Make MINDMATCH yours.', 'اجعل MINDMATCH مساحتك الخاصة.', 'Fais de MINDMATCH ton espace.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 27, height: 1.2, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _copy(
                      'Choose a name and a photo so your stories, discoveries and friend challenges feel like yours.',
                      'اختر اسماً وصورة لتصبح قصصك واكتشافاتك وتحدياتك مع الأصدقاء جزءاً من تجربتك.',
                      'Choisis un nom et une photo pour personnaliser tes histoires, découvertes et défis entre amis.',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: mindMuted, fontSize: 13, height: 1.6),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    _copy('APP LANGUAGE', 'لغة التطبيق', 'LANGUE DE L’APPLICATION'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: mindLilac, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.1),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: 'ar', label: Text('العربية')),
                        ButtonSegment(value: 'en', label: Text('English')),
                        ButtonSegment(value: 'fr', label: Text('Français')),
                      ],
                      selected: { _language },
                      onSelectionChanged: (values) {
                        if (values.isNotEmpty) setMindLocale(Locale(values.first));
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 112,
                          height: 112,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: mindSurfaceRaised,
                            border: Border.all(color: mindLilac, width: 2),
                          ),
                          child: _avatarPath.isNotEmpty
                              ? Image.file(File(_avatarPath), fit: BoxFit.cover)
                              : Center(
                                  child: Text(
                                    name.isEmpty ? '✦' : String.fromCharCode(name.runes.first).toUpperCase(),
                                    style: const TextStyle(color: mindLilac, fontSize: 42, fontWeight: FontWeight.w900),
                                  ),
                                ),
                        ),
                        Material(
                          color: mindPurple,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: _photoBusy ? null : _pickAvatar,
                            customBorder: const CircleBorder(),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: _photoBusy
                                  ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2))
                                  : const Icon(Icons.camera_alt_rounded, size: 18, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: TextButton(
                      onPressed: _photoBusy ? null : _pickAvatar,
                      child: Text(_copy('ADD A PROFILE PHOTO', 'أضف صورة شخصية', 'AJOUTER UNE PHOTO')),
                    ),
                  ),
                  const SizedBox(height: 22),
                  TextField(
                    controller: _nameController,
                    maxLength: 28,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _continue(),
                    decoration: InputDecoration(
                      labelText: _copy('Your display name', 'الاسم الذي سيظهر', 'Ton nom affiché'),
                      hintText: _copy('What should friends call you?', 'بأي اسم يناديك أصدقاؤك؟', 'Comment tes amis doivent-ils t’appeler ?'),
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                      counterStyle: const TextStyle(color: mindMuted),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: mindSurface,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: mindBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_outline_rounded, color: mindLilac, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _copy(
                              'Your profile stays on this device. No account is required.',
                              'ملفك الشخصي محفوظ على جهازك. لا تحتاج إلى إنشاء حساب.',
                              'Ton profil reste sur cet appareil. Aucun compte n’est nécessaire.',
                            ),
                            style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: name.isEmpty || _saving ? null : _continue,
                      icon: _saving
                          ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.arrow_forward_rounded),
                      label: Text(_copy('ENTER MINDMATCH', 'ابدأ رحلتك', 'ENTRER DANS MINDMATCH')),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      _copy('You can change your photo and name later in Profile.', 'يمكنك تغيير الاسم والصورة لاحقاً من الملف الشخصي.', 'Tu pourras modifier ton nom et ta photo dans ton profil.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: mindMuted, fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
