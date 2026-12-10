import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

/// Material 3 theme built from the design tokens in [AppPalette].
class AppTheme {
  AppTheme._();

  static const String banglaFont = 'HindSiliguri';
  static const String arabicFont = 'Amiri';

  /// Layout constants from the design spec.
  static const double screenPadH = 18;
  static const double screenPadTop = 28;
  static const double sectionGap = 14;
  static const double cardRadius = 18;
  static const double touchTarget = 44;

  /// Style for Arabic text. Combine with `copyWith` for size/colour.
  static const TextStyle arabic = TextStyle(
    fontFamily: arabicFont,
    fontSize: 24,
    height: 1.7,
  );

  static ThemeData light() => _build(Brightness.light, AppPalette.light);

  static ThemeData dark() => _build(Brightness.dark, AppPalette.dark);

  static ThemeData _build(Brightness brightness, AppPalette p) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: p.green900,
          brightness: brightness,
        ).copyWith(
          primary: isDark ? p.onMint : p.green900,
          onPrimary: isDark ? p.green900 : Colors.white,
          secondary: p.gold500,
          onSecondary: p.green900,
          tertiary: p.gold500,
          onTertiary: p.green900,
          surface: p.surface,
          onSurface: p.textPrimary,
          onSurfaceVariant: p.textMuted,
          outline: p.borderStrong,
          outlineVariant: p.border,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: banglaFont,
      scaffoldBackgroundColor: p.bg,
      extensions: [p],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: p.bg,
        foregroundColor: p.heading,
        titleTextStyle: TextStyle(
          fontFamily: banglaFont,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: p.heading,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: p.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.green900,
          foregroundColor: Colors.white,
          minimumSize: const Size(touchTarget, touchTarget),
          textStyle: const TextStyle(
            fontFamily: banglaFont,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.heading,
          side: BorderSide(color: p.borderStrong),
          minimumSize: const Size(touchTarget, touchTarget),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.borderStrong),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.border, space: 1),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.green700 : null,
        ),
      ),
    );
  }
}
