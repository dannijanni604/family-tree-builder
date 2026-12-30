import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_state.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Localize the seeded demo family in the saved/device language.
  final prefs = await SharedPreferences.getInstance();
  final code =
      prefs.getString('ftb.locale') ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final seedLocale =
      AppState.supportedLocales.any((l) => l.languageCode == code)
      ? Locale(code)
      : const Locale('en');
  final state = await AppState.load(
    demoName: lookupAppLocalizations(seedLocale).demoFamily,
  );
  runApp(FamilyTreeApp(state: state));
}

class FamilyTreeApp extends StatelessWidget {
  const FamilyTreeApp({super.key, required this.state});

  final AppState state;

  ThemeData _theme(Brightness brightness, Locale locale) {
    final dark = brightness == Brightness.dark;
    // Warm heritage palette: deep emerald (family tree) + soft gold accent.
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF147A5C),
          secondary: const Color(0xFFC98A2D),
          brightness: brightness,
        ).copyWith(
          surface: dark ? const Color(0xFF0E1512) : const Color(0xFFF7F5EF),
          surfaceContainerLow: dark
              ? const Color(0xFF16201B)
              : const Color(0xFFFFFFFF),
          surfaceContainerHighest: dark
              ? const Color(0xFF223028)
              : const Color(0xFFEAF1EC),
        );
    // Attractive bundled fonts, chosen per language script.
    final fontFamily = switch (locale.languageCode) {
      'ur' => 'NotoNastaliqUrdu',
      'ar' => 'NotoSansArabic',
      'hi' => 'NotoSansDevanagari',
      _ => 'Poppins',
    };
    const fallback = [
      'Poppins',
      'NotoNastaliqUrdu',
      'NotoSansArabic',
      'NotoSansDevanagari',
    ];
    final base = ThemeData(
      colorScheme: scheme,
      brightness: brightness,
      useMaterial3: true,
      fontFamily: fontFamily,
      fontFamilyFallback: fallback,
    );
    final text = base.textTheme.apply(
      fontFamily: fontFamily,
      fontFamilyFallback: fallback,
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(
          text.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: AnimatedBuilder(
        animation: state,
        builder: (context, _) => MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: _theme(Brightness.light, state.locale),
          darkTheme: _theme(Brightness.dark, state.locale),
          themeMode: state.themeMode,
          locale: state.locale,
          supportedLocales: AppState.supportedLocales,
          // GlobalMaterialLocalizations.delegates (from material_ui) wraps
          // the flutter_localizations Material/Widgets/Cupertino delegates.
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
