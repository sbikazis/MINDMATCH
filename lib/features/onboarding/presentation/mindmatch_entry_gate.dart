import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mindmatch/app/app_locale.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/profile/data/mindmatch_profile.dart';
import 'package:mindmatch/features/shell/presentation/pages/mindmatch_shell.dart';

class MindMatchEntryGate extends StatelessWidget {
  const MindMatchEntryGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<MindMatchProfileSnapshot>(
      valueListenable: MindMatchProfile.instance.snapshot,
      builder: (context, profile, _) => profile.hasCompletedOnboarding
          ? const MindMatchShell()
          : const _WelcomeSetupScreen(),
    );
  }
}

class _WelcomeSetupScreen extends StatefulWidget {
  const _WelcomeSetupScreen();

  @override
  State<_WelcomeSetupScreen> createState() => _WelcomeSetupScreenState();
}

class _WelcomeSetupScreenState extends State<_WelcomeSetupScreen> {
  final _nameController = TextEditingController();
  bool _saving = false;
  bool _photoBusy = false;
  String _avatarPath = '';

  String _copy(String en, String ar, String fr) {
    final code = Localizations.localeOf(context).languageCode;
    return code == 'ar' ? ar : code == 'fr' ? fr : en;
  }

  @override
  void initState() {
    super.initState();
    final profile = MindMatchProfile.instance.snapshot.value;
    _nameController.text = profile.displayName;
    _avatarPath = profile.avatarPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    if (_photoBusy) return;
    setState(() => _photoBusy = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 84,
        maxWidth: 1000,
      );
      if (picked == null || !mounted) return;
      final directory = await getApplicationDocumentsDirectory();
      final extension = picked.path.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
      final destination = File('${directory.path}/mindmatch-avatar.$extension');
      await File(picked.path).copy(destination.path);
      await MindMatchProfile.instance.updateAvatar(destination.path);
      if (mounted) setState(() => _avatarPath = destination.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_copy(
          'Could not save that image. Try another one.',
          'تعذر حفظ الصورة. جرّب صورة أخرى.',
          'Impossible d’enregistrer cette image. Essaie-en une autre.',
        ))),
      );
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  Future<void> _enter({required bool skip}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await MindMatchProfile.instance.update(
        displayName: skip ? '' : _nameController.text,
        bio: '',
        region: '',
      );
      await MindMatchProfile.instance.markOnboardingComplete();
      if (!mounted) return;
      setState(() => _saving = false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_copy(
          'Could not save your profile. Please try again.',
          'تعذر حفظ ملفك الشخصي. يرجى المحاولة مرة أخرى.',
          'Impossible d’enregistrer ton profil. Réessaie.',
        ))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final isArabic = language == 'ar';
    final hasAvatar = _avatarPath.isNotEmpty && File(_avatarPath).existsSync();
    return Scaffold(
      backgroundColor: mindBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: isArabic ? Alignment.centerLeft : Alignment.centerRight,
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: language,
                        dropdownColor: mindSurfaceRaised,
                        icon: const Icon(Icons.language_rounded, color: mindLilac),
                        items: const [
                          DropdownMenuItem(value: 'ar', child: Text('العربية')),
                          DropdownMenuItem(value: 'en', child: Text('English')),
                          DropdownMenuItem(value: 'fr', child: Text('Français')),
                        ],
                        onChanged: (value) async {
                          if (value == null) return;
                          setMindLocale(Locale(value));
                          await MindMatchProfile.instance.updateLocale(value);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    height: 190,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF3D2A65), Color(0xFF19152D), Color(0xFF102B3B)],
                      ),
                      border: Border.all(color: mindLilac.withOpacity(.35)),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(top: 20, left: 34, child: Icon(Icons.auto_awesome, color: mindGold.withOpacity(.7), size: 24)),
                        Positioned(bottom: 24, right: 38, child: Icon(Icons.bubble_chart_rounded, color: mindCyan.withOpacity(.7), size: 34)),
                        Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: mindPurple.withOpacity(.20),
                            border: Border.all(color: mindLilac.withOpacity(.65), width: 1.5),
                            boxShadow: [BoxShadow(color: mindPurple.withOpacity(.25), blurRadius: 34, spreadRadius: 4)],
                          ),
                          child: const Icon(Icons.psychology_alt_rounded, color: mindLilac, size: 56),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    _copy('A world of minds awaits.', 'عالم من العقول ينتظرك.', 'Un monde d’esprits t’attend.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 27, height: 1.25, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _copy(
                      'Set up your local profile before exploring stories, challenges and personal reports.',
                      'جهّز ملفك الشخصي على هذا الجهاز قبل اكتشاف القصص والتحديات والتقارير.',
                      'Prépare ton profil local avant de découvrir les histoires, défis et rapports.',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: mindMuted, fontSize: 13, height: 1.6),
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: Stack(
                      children: [
                        Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: mindSurfaceRaised,
                            border: Border.all(color: mindLilac.withOpacity(.65), width: 2),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: hasAvatar
                              ? Image.file(File(_avatarPath), fit: BoxFit.cover)
                              : const Icon(Icons.person_rounded, size: 58, color: mindLilac),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Material(
                            color: mindPurple,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: _photoBusy ? null : _pickAvatar,
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: _photoBusy
                                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                    : const Icon(Icons.camera_alt_rounded, size: 18, color: Color(0xFF160F25)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 9),
                  TextButton(
                    onPressed: _photoBusy ? null : _pickAvatar,
                    child: Text(_copy('Add a profile photo (optional)', 'أضف صورة شخصية (اختياري)', 'Ajouter une photo (facultatif)')),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _copy('What should we call you?', 'بماذا نناديك؟', 'Comment souhaites-tu être appelé ?'),
                    style: const TextStyle(color: mindLilac, fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    maxLength: 28,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText: _copy('Your name or nickname', 'اسمك أو لقبك', 'Ton nom ou pseudo'),
                      counterStyle: const TextStyle(color: mindMuted, fontSize: 10),
                      prefixIcon: const Icon(Icons.person_outline_rounded, color: mindLilac),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.lock_outline_rounded, size: 16, color: mindCyan),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _copy(
                            'Your profile stays on this device. No account is required.',
                            'ملفك محفوظ على هذا الجهاز فقط. لا تحتاج إلى إنشاء حساب.',
                            'Ton profil reste sur cet appareil. Aucun compte requis.',
                          ),
                          style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.45),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 54,
                    child: FilledButton(
                      onPressed: _saving ? null : () => _enter(skip: false),
                      child: _saving
                          ? const CircularProgressIndicator(strokeWidth: 2)
                          : Text(_copy('Enter MINDMATCH', 'ادخل إلى MINDMATCH', 'Entrer dans MINDMATCH')),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: _saving ? null : () => _enter(skip: true),
                    child: Text(_copy('Skip for now', 'تخطي الآن', 'Passer pour le moment')),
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
