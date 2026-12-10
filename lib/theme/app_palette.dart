import 'package:material_ui/material_ui.dart';

/// Design tokens from `docs/design-spec.md`, as a theme extension.
///
/// Field names follow the spec's token names (green/900 → [green900]).
/// [light] is the spec verbatim; [dark] is derived from the same hues:
/// the dark-green "hero" surfaces stay, light surfaces become deep green-black,
/// and text/accents swap to their light counterparts for contrast.
///
/// Read it with `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.green900,
    required this.green800,
    required this.green700,
    required this.green600,
    required this.greenTrack,
    required this.gold500,
    required this.gold700,
    required this.goldLight,
    required this.gold100,
    required this.gold200,
    required this.goldText,
    required this.mint100,
    required this.onMint,
    required this.bg,
    required this.surface,
    required this.border,
    required this.borderStrong,
    required this.trackLight,
    required this.checkboxBorder,
    required this.textPrimary,
    required this.textMuted,
    required this.textNav,
    required this.textOnDarkMuted,
    required this.heading,
  });

  /// Primary dark green: hero cards, primary buttons, selected chips.
  final Color green900;

  /// Surfaces on dark green (counter circle, stat boxes).
  final Color green800;

  /// Progress fill, "done" states, checked boxes.
  final Color green700;

  /// Round buttons on dark green.
  final Color green600;

  /// Ring/bar track on dark green.
  final Color greenTrack;

  /// Accent: progress ring, CTA button, banner.
  final Color gold500;

  /// Arabic text on light surfaces, gold text, bell icon.
  final Color gold700;

  /// Arabic / highlight text on dark green.
  final Color goldLight;

  /// Light gold chip / Arabic box background.
  final Color gold100;

  /// "Partial" day.
  final Color gold200;

  /// Text on [gold200].
  final Color goldText;

  /// "Complete" chip, posture chip.
  final Color mint100;

  /// Text/icon on [mint100] (green/700 in light mode).
  final Color onMint;

  final Color bg;
  final Color surface;
  final Color border;
  final Color borderStrong;
  final Color trackLight;
  final Color checkboxBorder;
  final Color textPrimary;
  final Color textMuted;
  final Color textNav;
  final Color textOnDarkMuted;

  /// Headings and active nav (green/900 in light mode).
  final Color heading;

  static const AppPalette light = AppPalette(
    green900: Color(0xFF0F3D2E),
    green800: Color(0xFF164A39),
    green700: Color(0xFF1E7A55),
    green600: Color(0xFF1D5442),
    greenTrack: Color(0xFF2C5E4B),
    gold500: Color(0xFFD9B44A),
    gold700: Color(0xFF7A5C0E),
    goldLight: Color(0xFFE8D49A),
    gold100: Color(0xFFFBF5E4),
    gold200: Color(0xFFF6E7B8),
    goldText: Color(0xFF5C4508),
    mint100: Color(0xFFE3F2EA),
    onMint: Color(0xFF1E7A55),
    bg: Color(0xFFF3F5F1),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFE1E7E2),
    borderStrong: Color(0xFFC9D3CC),
    trackLight: Color(0xFFE6ECE7),
    checkboxBorder: Color(0xFF9FB0A7),
    textPrimary: Color(0xFF17261F),
    textMuted: Color(0xFF4E6158),
    textNav: Color(0xFF5D6F66),
    textOnDarkMuted: Color(0xFFCFE0D7),
    heading: Color(0xFF0F3D2E),
  );

  static const AppPalette dark = AppPalette(
    green900: Color(0xFF0F3D2E),
    green800: Color(0xFF164A39),
    green700: Color(0xFF1E7A55),
    green600: Color(0xFF1D5442),
    greenTrack: Color(0xFF2C5E4B),
    gold500: Color(0xFFD9B44A),
    gold700: Color(0xFFE8D49A), // gold/light: gold/700 is too dark on dark
    goldLight: Color(0xFFE8D49A),
    gold100: Color(0xFF2B2510), // gold/100 hue, dark tone
    gold200: Color(0xFF5C4508), // gold/text as the fill …
    goldText: Color(0xFFF6E7B8), // … and gold/200 as its text
    mint100: Color(0xFF164A39), // green/800
    onMint: Color(0xFF8FD3B0),
    bg: Color(0xFF0A1712),
    surface: Color(0xFF11241C),
    border: Color(0xFF1F3A2F),
    borderStrong: Color(0xFF2C5E4B), // green/track
    trackLight: Color(0xFF1F3A2F),
    checkboxBorder: Color(0xFF4E6158), // text/muted
    textPrimary: Color(0xFFE3F2EA), // mint/100
    textMuted: Color(0xFFA9C2B6),
    textNav: Color(0xFF8FA59A),
    textOnDarkMuted: Color(0xFFCFE0D7),
    heading: Color(0xFFE3F2EA),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      green900: l(green900, other.green900),
      green800: l(green800, other.green800),
      green700: l(green700, other.green700),
      green600: l(green600, other.green600),
      greenTrack: l(greenTrack, other.greenTrack),
      gold500: l(gold500, other.gold500),
      gold700: l(gold700, other.gold700),
      goldLight: l(goldLight, other.goldLight),
      gold100: l(gold100, other.gold100),
      gold200: l(gold200, other.gold200),
      goldText: l(goldText, other.goldText),
      mint100: l(mint100, other.mint100),
      onMint: l(onMint, other.onMint),
      bg: l(bg, other.bg),
      surface: l(surface, other.surface),
      border: l(border, other.border),
      borderStrong: l(borderStrong, other.borderStrong),
      trackLight: l(trackLight, other.trackLight),
      checkboxBorder: l(checkboxBorder, other.checkboxBorder),
      textPrimary: l(textPrimary, other.textPrimary),
      textMuted: l(textMuted, other.textMuted),
      textNav: l(textNav, other.textNav),
      textOnDarkMuted: l(textOnDarkMuted, other.textOnDarkMuted),
      heading: l(heading, other.heading),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
