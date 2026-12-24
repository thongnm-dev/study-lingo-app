import 'package:flutter/material.dart';

/// The four color sets of the design system. [common] is for account-level
/// screens; each language center has its own so none looks like the main one.
enum Brand {
  common(
    light: BrandColors(
      primary: Color(0xFF5B45C9),
      onPrimary: Color(0xFFFFFFFF),
      soft: Color(0xFFEFECFB),
      text: Color(0xFF43319E),
    ),
    dark: BrandColors(
      primary: Color(0xFFB7A8FF),
      onPrimary: Color(0xFF1F2430),
      soft: Color(0xFF2A2650),
      text: Color(0xFFB7A8FF),
    ),
  ),
  english(
    light: BrandColors(
      primary: Color(0xFF1D5FD1),
      onPrimary: Color(0xFFFFFFFF),
      soft: Color(0xFFE8F0FE),
      text: Color(0xFF174CA8),
    ),
    dark: BrandColors(
      primary: Color(0xFF8AB4FF),
      onPrimary: Color(0xFF1F2430),
      soft: Color(0xFF1A2B4D),
      text: Color(0xFF8AB4FF),
    ),
  ),
  japanese(
    light: BrandColors(
      primary: Color(0xFFC2315F),
      onPrimary: Color(0xFFFFFFFF),
      soft: Color(0xFFFDEBF1),
      text: Color(0xFF9C2149),
    ),
    dark: BrandColors(
      primary: Color(0xFFFF9DBB),
      onPrimary: Color(0xFF1F2430),
      soft: Color(0xFF421F30),
      text: Color(0xFFFF9DBB),
    ),
  ),
  chinese(
    light: BrandColors(
      primary: Color(0xFFF5A524),
      onPrimary: Color(0xFF1F2430),
      soft: Color(0xFFFFF3DC),
      text: Color(0xFF8A4B00),
    ),
    dark: BrandColors(
      primary: Color(0xFFFFC666),
      onPrimary: Color(0xFF1F2430),
      soft: Color(0xFF3D2F16),
      text: Color(0xFFFFC666),
    ),
  );

  const Brand({required this.light, required this.dark});

  final BrandColors light;
  final BrandColors dark;

  BrandColors of(Brightness brightness) =>
      brightness == Brightness.light ? light : dark;

  /// The brand of a learning language code; [common] when there is none.
  static Brand forLanguage(String? code) => switch (code) {
    'en' => english,
    'ja' => japanese,
    'zh' => chinese,
    _ => common,
  };
}

class BrandColors {
  const BrandColors({
    required this.primary,
    required this.onPrimary,
    required this.soft,
    required this.text,
  });

  /// Button and progress fill. Too light for text in the Chinese set: use
  /// [text] for anything that must be read on a neutral background.
  final Color primary;
  final Color onPrimary;
  final Color soft;

  /// Text and icons, on neutral surfaces and on [soft].
  final Color text;
}

/// The large brand-colored areas behind a mascot. Dark mode uses the soft
/// color, as in the approved mockups: the primary one is too bright there.
extension BrandHero on ThemeData {
  Color get heroColor => brightness == Brightness.light
      ? colorScheme.primary
      : colorScheme.primaryContainer;

  Color get onHeroColor => brightness == Brightness.light
      ? colorScheme.onPrimary
      : colorScheme.onSurface;
}
