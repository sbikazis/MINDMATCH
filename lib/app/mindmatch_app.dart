import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mindmatch/app/app_locale.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/shell/presentation/pages/mindmatch_shell.dart';

class MindMatchApp extends StatelessWidget {
  const MindMatchApp({super.key});
  @override
  Widget build(BuildContext context) {
    const outline = Color(0xFF352B4A);
    return ValueListenableBuilder<Locale>(
      valueListenable: mindLocale,
      builder: (context, locale, _) => MaterialApp(
        title: 'MINDMATCH',
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: mindBackground,
          colorScheme: ColorScheme.fromSeed(seedColor: mindPurple, brightness: Brightness.dark, surface: mindSurface),
          appBarTheme: const AppBarTheme(backgroundColor: mindBackground, foregroundColor: Colors.white, centerTitle: false, elevation: 0, surfaceTintColor: Colors.transparent),
          snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: mindSurfaceRaised, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        ),
        home: const MindMatchShell(),
      ),
    );
  }
}
