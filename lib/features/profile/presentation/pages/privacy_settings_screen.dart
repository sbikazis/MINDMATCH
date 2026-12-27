import 'package:flutter/material.dart';
import 'package:mindmatch/app/app_locale.dart';
import 'package:mindmatch/core/assessment/local_assessment_repository.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/daily/data/mindmatch_retention.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/profile/data/mindmatch_profile.dart';
import 'package:mindmatch/features/quiz/data/mind_match_50_progress.dart';

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});
  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool _clearing = false;
  String _text(String en, String ar, String fr) => switch (mindLocale.value.languageCode) {
    'ar' => ar, 'fr' => fr, _ => en,
  };

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: mindSurfaceRaised,
        title: Text(_text('Delete local data?', 'حذف البيانات المحلية؟', 'Supprimer les données locales ?')),
        content: Text(_text(
          'This permanently removes your profile, selected photo, quiz history, saved assessment reports and Mind Journey progress from this device. This cannot be undone.',
          'سيؤدي هذا إلى حذف ملفك الشخصي وصورتك وسجل الاختبارات والتقارير المحفوظة وتقدم رحلة العقل من هذا الجهاز نهائياً. لا يمكن التراجع عن ذلك.',
          'Cela supprimera définitivement de cet appareil ton profil, ta photo, ton historique, tes rapports et ta progression. Cette action est irréversible.',
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(_text('Cancel', 'إلغاء', 'Annuler'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: mindDanger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(_text('Delete everything', 'احذف الكل', 'Tout supprimer')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _clearing = true);
    await Future.wait([
      MindMatchProfile.instance.reset(),
      MindMatchHistory.instance.clear(),
      LocalAssessmentRepository.instance.clear(),
      MindMatchJourney.instance.reset(),
      MindMatchRetention.instance.clear(),
      MindMatch50ProgressStore.instance.clear(),
    ]);
    if (!mounted) return;
    setState(() => _clearing = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_text(
        'Local profile and progress data have been cleared. Restart the app to see first-time setup again.',
        'تم حذف الملف الشخصي والتقدم والبيانات المحلية. أعد تشغيل التطبيق لعرض إعداد البداية من جديد.',
        'Les données locales ont été supprimées. Redémarre l’application pour revoir la configuration initiale.',
      )),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final rtl = mindLocale.value.languageCode == 'ar';
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(_text('Privacy & data', 'الخصوصية والبيانات', 'Confidentialité et données'))),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(18), border: Border.all(color: mindBorder)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.phonelink_lock_rounded, color: mindLilac, size: 28),
                const SizedBox(height: 12),
                Text(_text('Your profile stays on this device', 'ملفك الشخصي يبقى على هذا الجهاز', 'Ton profil reste sur cet appareil'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                const SizedBox(height: 8),
                Text(_text(
                  'No MINDMATCH account is required. Your profile, selected photo, solo answers, results and progress are stored locally in the app.',
                  'لا تحتاج إلى حساب MINDMATCH. تُحفظ بيانات ملفك وصورتك وإجاباتك الفردية ونتائجك وتقدمك محلياً داخل التطبيق.',
                  'Aucun compte MINDMATCH n’est nécessaire. Ton profil, ta photo, tes réponses individuelles, tes résultats et ta progression sont enregistrés localement.',
                ), style: const TextStyle(color: mindMuted, fontSize: 12, height: 1.6)),
              ]),
            ),
            const SizedBox(height: 12),
            _infoRow(Icons.share_outlined,
              _text('When you share a challenge', 'عند مشاركة تحدٍ', 'Lorsque tu partages un défi'),
              _text(
                'The challenge code includes the answers you chose. Anyone who receives the code may be able to read them. Share it only with someone you trust.',
                'يحتوي رمز التحدي على الإجابات التي اخترتها. قد يتمكن كل من يحصل على الرمز من قراءتها؛ شاركه فقط مع من تثق به.',
                'Le code du défi contient tes réponses. Toute personne qui le reçoit peut potentiellement les lire. Partage-le uniquement avec une personne de confiance.',
              )),
            const SizedBox(height: 10),
            _infoRow(Icons.groups_rounded,
              _text('Live rooms', 'الغرف المباشرة', 'Salons en direct'),
              _text(
                'If you choose to join a live room, the round data is sent to the room service to synchronize the session. Live-room data is temporary and follows the retention described in the privacy policy.',
                'إذا اخترت الانضمام إلى غرفة مباشرة، تُرسل بيانات الجولة إلى خدمة الغرف لمزامنة الجلسة. بيانات الغرف مؤقتة وتخضع لمدة الاحتفاظ الموضحة في سياسة الخصوصية.',
                'Si tu rejoins un salon en direct, les données de la manche sont envoyées au service pour synchroniser la session. Elles sont temporaires et suivent la durée indiquée dans la politique de confidentialité.',
              )),
            const SizedBox(height: 10),
            _infoRow(Icons.ads_click_rounded,
              _text('Advertising', 'الإعلانات', 'Publicité'),
              _text(
                'The app may request ads. Advertising providers may process device and ad-interaction data under their own policies and your available consent choices.',
                'قد يعرض التطبيق إعلانات. يمكن لمزودي الإعلانات معالجة بيانات الجهاز والتفاعل مع الإعلانات وفق سياساتهم وخيارات الموافقة المتاحة.',
                'L’application peut afficher des publicités. Les fournisseurs peuvent traiter des données sur l’appareil et les interactions selon leurs propres politiques et tes choix de consentement.',
              )),
            const SizedBox(height: 24),
            Text(_text('Manage your data', 'إدارة بياناتك', 'Gérer tes données'), style: const TextStyle(color: mindLilac, fontSize: 12, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(_text(
              'You can clear your locally stored profile and progress at any time. This does not delete challenge codes already shared with other people or data handled by third-party services.',
              'يمكنك حذف ملفك الشخصي وتقدمك المخزن محلياً في أي وقت. لا يؤدي ذلك إلى حذف رموز التحديات التي شاركتها سابقاً أو البيانات التي تعالجها خدمات خارجية.',
              'Tu peux supprimer à tout moment ton profil et ta progression locale. Cela ne supprime pas les codes déjà partagés ni les données traitées par des services tiers.',
            ), style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.55)),
            const SizedBox(height: 14),
            SizedBox(height: 50, child: OutlinedButton.icon(
              onPressed: _clearing ? null : _clearAllData,
              icon: _clearing ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.delete_forever_outlined),
              label: Text(_text('Delete all local data', 'حذف جميع البيانات المحلية', 'Supprimer toutes les données locales')),
              style: OutlinedButton.styleFrom(foregroundColor: mindDanger, side: const BorderSide(color: mindDanger)),
            )),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String body) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(16), border: Border.all(color: mindBorder)),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: mindLilac, size: 20),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
        const SizedBox(height: 5),
        Text(body, style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5)),
      ])),
    ]),
  );
}
