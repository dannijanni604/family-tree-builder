import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_state.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'screens/notifications_screen.dart';
import 'services/local_notifications.dart';
import 'widgets/design.dart';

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
  // Schedule on-device birthday/anniversary/remembrance reminders.
  final l10n = lookupAppLocalizations(state.locale);
  LocalReminderService.instance.scheduleReminders(
    state.notifications.where((n) => n.daysAway != null).toList(),
    titleFor: (n) => notificationText(l10n, n).title,
    bodyFor: (n) => notificationText(l10n, n).body,
    leadDays: state.notificationPrefs.remindDaysBefore,
  );
}

class FamilyTreeApp extends StatelessWidget {
  const FamilyTreeApp({super.key, required this.state});

  final AppState state;

  ThemeData _theme(Brightness brightness, Locale locale) {
    final dark = brightness == Brightness.dark;
    // Warm heritage palette: deep emerald (family tree) + soft gold accent.
    final scheme =
        ColorScheme.fromSeed(
          seedColor: Heritage.emerald,
          secondary: Heritage.gold,
          tertiary: Heritage.rose,
          brightness: brightness,
        ).copyWith(
          surface: dark ? Heritage.emeraldNight : Heritage.cream,
          surfaceContainerLow: dark
              ? const Color(0xFF10241B)
              : const Color(0xFFFFFDF6),
          surfaceContainerHighest: dark
              ? const Color(0xFF1D3A2C)
              : const Color(0xFFE9EFE2),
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
        displaySmall: text.displaySmall?.copyWith(
          fontWeight: FontWeight.w700, letterSpacing: -0.6, height: 1.08),
        headlineMedium: text.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700, letterSpacing: -0.5, height: 1.12),
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700, letterSpacing: -0.3, height: 1.15),
        titleLarge: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w700, letterSpacing: -0.2),
        titleMedium: text.titleMedium?.copyWith(
          fontWeight: FontWeight.w600, fontSize: 16.5),
        titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        bodyLarge: text.bodyLarge?.copyWith(height: 1.45),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.45),
        labelLarge: text.labelLarge?.copyWith(
          fontWeight: FontWeight.w600, letterSpacing: .2),
        labelSmall: text.labelSmall?.copyWith(
          fontWeight: FontWeight.w600, letterSpacing: .6),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow.withValues(alpha: dark ? .72 : .78),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Heritage.gold.withValues(alpha: dark ? .22 : .30)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow.withValues(alpha: dark ? .65 : .75),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Heritage.gold.withValues(alpha: .30)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Heritage.gold.withValues(alpha: .30)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Heritage.emerald,
          foregroundColor: Colors.white,
          elevation: 3,
          shadowColor: Heritage.emerald.withValues(alpha: .4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Heritage.gold,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Heritage.goldLight, width: 1.2)),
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
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Heritage.gold.withValues(alpha: dark ? .30 : .28),
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? (dark ? Heritage.goldLight : Heritage.emeraldDeep)
              : scheme.onSurfaceVariant)),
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
      dividerTheme: DividerThemeData(
          color: Heritage.gold.withValues(alpha: .25), thickness: 1),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: Heritage.gold,
        linearTrackColor: Color(0x33C9973F),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? Heritage.emerald
                : scheme.surfaceContainerHighest),
      ),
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
