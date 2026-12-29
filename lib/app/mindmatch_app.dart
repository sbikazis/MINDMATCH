import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mindmatch/app/app_locale.dart';
import 'package:mindmatch/app/mindmatch_navigation.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/app/mindmatch_entry_gate.dart';

class MindMatchApp extends StatelessWidget {
  const MindMatchApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: mindLocale,
      builder: (context, locale, _) => MaterialApp(
        title: 'MINDMATCH',
        navigatorKey: mindmatchNavigatorKey,
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          fontFamily: 'Roboto',
          visualDensity: VisualDensity.standard,
          textTheme: ThemeData.dark().textTheme.apply(
            fontFamily: 'Roboto',
            bodyColor: Colors.white,
            displayColor: Colors.white,
          ),
          scaffoldBackgroundColor: mindBackground,
          colorScheme: ColorScheme.fromSeed(
            seedColor: mindPurple,
            brightness: Brightness.dark,
            surface: mindSurface,
          ).copyWith(
            primary: mindPurple,
            onPrimary: const Color(0xFF130D22),
            secondary: mindGold,
            onSecondary: const Color(0xFF211832),
            surface: mindSurface,
            onSurface: Colors.white,
            outline: mindBorder,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: mindBackground,
            foregroundColor: Colors.white,
            centerTitle: false,
            elevation: 0,
            scrolledUnderElevation: 0,
            surfaceTintColor: Colors.transparent,
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: .5,
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: mindSurfaceRaised.withOpacity(.72),
            hintStyle: const TextStyle(color: mindMuted, fontSize: 12),
            labelStyle: const TextStyle(color: mindLilac, fontSize: 12),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(mindControlRadius),
              borderSide: const BorderSide(color: mindBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(mindControlRadius),
              borderSide: const BorderSide(color: mindBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(mindControlRadius),
              borderSide: const BorderSide(color: mindLilac, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(mindControlRadius),
              borderSide: const BorderSide(color: mindDanger),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(mindControlRadius),
              borderSide: const BorderSide(color: mindDanger, width: 1.5),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              backgroundColor: mindPurple,
              foregroundColor: const Color(0xFF130D22),
              textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: .35),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(mindControlRadius)),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              foregroundColor: mindLilac,
              side: const BorderSide(color: Color(0xFF66518D)),
              textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .25),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(mindControlRadius)),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 44),
              foregroundColor: mindLilac,
              textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
            ),
          ),
          dividerTheme: const DividerThemeData(color: mindBorder, thickness: 1, space: 1),
          progressIndicatorTheme: const ProgressIndicatorThemeData(
            color: mindLilac,
            linearTrackColor: mindBorder,
            circularTrackColor: mindBorder,
          ),
          snackBarTheme: SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
            backgroundColor: mindSurfaceRaised,
            contentTextStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          textSelectionTheme: const TextSelectionThemeData(
            cursorColor: mindLilac,
            selectionColor: Color(0x665B4788),
            selectionHandleColor: mindLilac,
          ),
        ),
        home: const MindMatchEntryGate(),
      ),
    );
  }
}
