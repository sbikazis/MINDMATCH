import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindmatch/features/discover/presentation/pages/mind_mystery_screen.dart';

void main() {
  testWidgets('Mind Mystery presents localized Arabic puzzles and a final result', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(
      locale: Locale('ar'),
      supportedLocales: [Locale('en'), Locale('ar'), Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: MindMysteryScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('لغز العقل'), findsOneWidget);
    expect(find.textContaining('غرفة لها أربعة أركان'), findsOneWidget);

    for (var i = 0; i < 10; i++) {
      expect(find.text('اللغز ${i + 1} / 10'), findsOneWidget);
      final option = find.text(_arabicCorrectOptions[i]);
      await tester.tap(option);
      await tester.pumpAndSettle();
      await tester.tap(find.text('اكشف الإجابة'));
      await tester.pumpAndSettle();
      expect(find.text(_arabicExplanations[i]), findsOneWidget);
      await tester.tap(find.text(i == 9 ? 'عرض النتيجة' : 'اللغز التالي'));
      await tester.pumpAndSettle();
    }

    expect(find.text('اكتمل تحدي الألغاز'), findsOneWidget);
    expect(find.text('نتيجة ترفيهية للألغاز، وليست مقياساً للذكاء أو القدرات.'), findsOneWidget);
  });
}

const _arabicCorrectOptions = [
  '4', '32', 'الثاني', '12', 'بيانو',
  'الخميس', 'مكعب', '9', '13', 'عود الثقاب',
];

const _arabicExplanations = [
  'توجد قطة واحدة في كل ركن من الأركان الأربعة، وترى كل واحدة القطط الثلاث الأخرى.',
  'كل عدد يساوي ضعف العدد السابق: 16 × 2 = 32.',
  'أنت تأخذ مركز الشخص الذي تجاوزته، أي المركز الثاني.',
  'يظهر مرة في 1، وعشر مرات في الأعداد من 10 إلى 19، مع ظهور إضافي في 11: المجموع 12.',
  'البيانو يحتوي على مفاتيح موسيقية، لا مفاتيح للأقفال.',
  'إذا كان أمس الاثنين، فاليوم الثلاثاء، وبعد غد الخميس.',
  'المكعب مجسم ثلاثي الأبعاد، أما الأشكال الأخرى فمسطحة وثنائية الأبعاد.',
  'عبارة «كلها ما عدا 9» تعني أن تسعة خراف بقيت.',
  'كل حد يساوي مجموع الحدين السابقين: 5 + 8 = 13.',
  'يجب أن تشعل عود الثقاب أولاً.',
];
