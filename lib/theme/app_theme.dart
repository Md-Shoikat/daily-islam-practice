import 'package:material_ui/material_ui.dart';

/// Islamic-feeling Material 3 theme: deep green with a gold accent.
class AppTheme {
  AppTheme._();

  static const Color deepGreen = Color(0xFF0B5D3B);
  static const Color gold = Color(0xFFC9A227);

  static const String banglaFont = 'HindSiliguri';
  static const String arabicFont = 'Amiri';

  /// Style for Arabic text. Combine with `copyWith` for size/colour.
  static const TextStyle arabic = TextStyle(
    fontFamily: arabicFont,
    fontSize: 24,
    height: 1.8,
  );

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    var scheme = ColorScheme.fromSeed(
      seedColor: deepGreen,
      brightness: brightness,
    );
    scheme = scheme.copyWith(
      primary: isDark ? scheme.primary : deepGreen,
      onPrimary: isDark ? scheme.onPrimary : Colors.white,
      secondary: gold,
      onSecondary: Colors.black,
      tertiary: gold,
      onTertiary: Colors.black,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: banglaFont,
      scaffoldBackgroundColor:
          isDark ? scheme.surface : const Color(0xFFF7F5EE),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: isDark ? scheme.surfaceContainer : deepGreen,
        foregroundColor: isDark ? scheme.onSurface : Colors.white,
        titleTextStyle: TextStyle(
          fontFamily: banglaFont,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: isDark ? scheme.onSurface : Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: gold.withValues(alpha: 0.35)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: gold,
        foregroundColor: Colors.black,
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: gold.withValues(alpha: isDark ? 0.35 : 0.45),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}
