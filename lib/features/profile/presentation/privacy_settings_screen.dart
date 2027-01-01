import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/ads/data/mindmatch_ads.dart';
import 'package:mindmatch/features/history/data/mindmatch_history.dart';
import 'package:mindmatch/features/journey/data/mindmatch_journey.dart';
import 'package:mindmatch/features/profile/data/mindmatch_profile.dart';

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});
  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool _adsLoading = true;
  bool _busy = false;
  String _copy(String en, String ar, String fr) {
    final lang = Localizations.localeOf(context).languageCode;
    return lang == 'ar' ? ar : lang == 'fr' ? fr : en;
  }

  @override
  void initState() { super.initState(); _loadAdsPrivacy(); }

  Future<void> _loadAdsPrivacy() async {
    await MindMatchAds.instance.initialize();
    if (mounted) setState(() => _adsLoading = false);
  }

  Future<bool> _confirm(String title, String body) async =>
      await showDialog<bool>(context: context, builder: (context) => AlertDialog(
        title: Text(title), content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(_copy('Cancel','إلغاء','Annuler'))),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(_copy('Continue','متابعة','Continuer'))),
        ],
      )) ?? false;

  void _message(String value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));

  Future<void> _clearHistory() async {
    if (!await _confirm(_copy('Clear report library?','مسح مكتبة التقارير؟','Effacer les rapports ?'),
      _copy('Saved quiz reports on this device will be deleted. Mind Passport stays unchanged.',
      'ستُحذف تقارير الاختبارات المحفوظة على هذا الجهاز. سيبقى جواز العقل دون تغيير.',
      'Les rapports enregistrés sur cet appareil seront supprimés. Le passeport restera inchangé.'))) return;
    setState(() => _busy = true);
    await MindMatchHistory.instance.clear();
    if (!mounted) return; setState(() => _busy = false);
    _message(_copy('Saved reports cleared.','تم مسح التقارير.','Rapports supprimés.'));
  }

  Future<void> _resetJourney() async {
    if (!await _confirm(_copy('Reset Mind Passport?','إعادة ضبط جواز العقل؟','Réinitialiser le passeport ?'),
      _copy('XP, discovered themes and journey achievements will reset. Reports and profile details remain.',
      'ستُعاد نقاط الخبرة والموضوعات المكتشفة وإنجازات الرحلة إلى الصفر. ستبقى التقارير وبيانات الملف الشخصي.',
      'Les XP, thèmes et réussites seront réinitialisés. Les rapports et le profil resteront.'))) return;
    setState(() => _busy = true);
    await MindMatchJourney.instance.reset();
    if (!mounted) return; setState(() => _busy = false);
    _message(_copy('Mind Passport reset.','تمت إعادة ضبط جواز العقل.','Passeport réinitialisé.'));
  }

  Future<void> _clearProfile() async {
    if (!await _confirm(_copy('Delete profile details?','حذف بيانات الملف؟','Supprimer le profil ?'),
      _copy('Name, bio, region and saved avatar will be removed. Reports and Mind Passport remain.',
      'سيتم حذف الاسم والنبذة والمنطقة والصورة المحفوظة. ستبقى التقارير وجواز العقل.',
      'Le nom, la bio, la région et l’avatar seront supprimés. Les rapports et le passeport resteront.'))) return;
    setState(() => _busy = true);
    try {
      await MindMatchProfile.instance.clearPersonalDetails();
      if (!mounted) return;
      setState(() => _busy = false);
      _message(_copy('Profile details deleted.','تم حذف بيانات الملف.','Données du profil supprimées.'));
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      _message(_copy('Could not delete profile details. Please try again.',
        'تعذر حذف بيانات الملف. يرجى المحاولة مرة أخرى.',
        'Impossible de supprimer les données du profil. Réessaie.'));
    }
  }

  Future<void> _manageAdConsent() async {
    if (_adsLoading) return;
    if (!MindMatchAds.instance.privacyOptionsRequired) {
      _message(_copy('No additional ad privacy choices are currently required.',
        'لا توجد حالياً خيارات إضافية مطلوبة لخصوصية الإعلانات.',
        'Aucune option supplémentaire de confidentialité publicitaire n’est actuellement requise.'));
      return;
    }
    await MindMatchAds.instance.showPrivacyOptions();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: mindBackground,
    appBar: AppBar(backgroundColor: mindBackground, title: Text(_copy('PRIVACY & DATA','الخصوصية والبيانات','CONFIDENTIALITÉ ET DONNÉES'),
      style: const TextStyle(fontSize: 12,fontWeight: FontWeight.w900))),
    body: ListView(padding: const EdgeInsets.fromLTRB(20,18,20,36), children: [
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: mindSurface,borderRadius: BorderRadius.circular(20),border: Border.all(color: mindBorder)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
          const Icon(Icons.phonelink_lock_rounded,color: mindLilac,size:30), const SizedBox(height:12),
          Text(_copy('Your space, your control.','بياناتك، وتحكمك.','Tes données, ton contrôle.'),style: const TextStyle(fontSize:19,fontWeight:FontWeight.w900)),
          const SizedBox(height:7),
          Text(_copy('Profile details, quiz reports and Mind Passport progress are stored locally on this device. Clearing one category does not clear the others.',
            'تُحفظ بيانات الملف الشخصي وتقارير الاختبارات وتقدم جواز العقل محلياً على هذا الجهاز. مسح فئة واحدة لا يمسح الفئات الأخرى.',
            'Le profil, les rapports et le passeport mental sont enregistrés localement sur cet appareil. Effacer une catégorie ne supprime pas les autres.'),
            style: const TextStyle(color:mindMuted,fontSize:11,height:1.55)),
        ])),
      const SizedBox(height:20),
      Text(_copy('YOUR DATA','بياناتك','TES DONNÉES'),style: const TextStyle(color:mindLilac,fontSize:11,fontWeight:FontWeight.w900)),
      const SizedBox(height:9),
      _action(Icons.library_books_outlined,_copy('Report library','مكتبة التقارير','Rapports'),
        _copy('Delete saved quiz reports only.','حذف تقارير الاختبارات المحفوظة فقط.','Supprimer uniquement les rapports enregistrés.'),
        _copy('Clear reports','مسح التقارير','Effacer'),_clearHistory),
      _action(Icons.auto_awesome_outlined,_copy('Mind Passport','جواز العقل','Passeport mental'),
        _copy('Reset XP, discovered themes and journey achievements.','إعادة ضبط نقاط الخبرة والموضوعات والإنجازات.','Réinitialiser XP, thèmes et réussites.'),
        _copy('Reset passport','إعادة ضبط الجواز','Réinitialiser'),_resetJourney),
      _action(Icons.person_remove_alt_1_outlined,_copy('Profile details','بيانات الملف','Profil'),
        _copy('Delete name, bio, region and saved avatar.','حذف الاسم والنبذة والمنطقة والصورة المحفوظة.','Supprimer nom, bio, région et avatar.'),
        _copy('Delete details','حذف البيانات','Supprimer'),_clearProfile),
      const SizedBox(height:20),
      Text(_copy('AD PRIVACY','خصوصية الإعلانات','CONFIDENTIALITÉ DES PUBLICITÉS'),style: const TextStyle(color:mindLilac,fontSize:11,fontWeight:FontWeight.w900)),
      const SizedBox(height:9),
      _action(Icons.tune_rounded,_copy('Ad consent choices','خيارات موافقة الإعلانات','Consentement publicitaire'),
        _copy('Open the consent provider privacy options when required for your region.','افتح خيارات الخصوصية لدى مزود الموافقة عندما تكون مطلوبة في منطقتك.','Ouvre les options du fournisseur lorsqu’elles sont requises dans ta région.'),
        _adsLoading ? _copy('Loading…','جارٍ التحميل…','Chargement…') : _copy('Manage choices','إدارة الخيارات','Gérer'),
        _manageAdConsent,enabled: !_adsLoading),
      const SizedBox(height:12),
      Text(_copy('Deleting local app data does not revoke advertising consent held by the consent provider.',
        'حذف بيانات التطبيق المحلية لا يلغي موافقة الإعلانات المسجلة لدى مزود الموافقة.',
        'La suppression des données locales ne révoque pas le consentement publicitaire détenu par le fournisseur.'),
        style: const TextStyle(color:mindMuted,fontSize:10,height:1.5)),
      if (_busy) const Padding(padding:EdgeInsets.only(top:16),child:LinearProgressIndicator()),
    ]),
  );

  Widget _action(IconData icon,String title,String description,String action,VoidCallback onTap,{bool enabled=true}) => Container(
    margin: const EdgeInsets.only(bottom:9),
    decoration: BoxDecoration(color:mindSurface,borderRadius:BorderRadius.circular(16),border:Border.all(color:mindBorder)),
    child: ListTile(enabled:enabled && !_busy,contentPadding:const EdgeInsets.symmetric(horizontal:14,vertical:5),
      leading:Icon(icon,color:mindLilac),title:Text(title,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w900)),
      subtitle:Text(description,style:const TextStyle(color:mindMuted,fontSize:10,height:1.4)),
      trailing:Text(action,style:const TextStyle(color:mindGold,fontSize:9,fontWeight:FontWeight.w900)),onTap:onTap),
  );
}
