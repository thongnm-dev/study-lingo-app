import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_palette.dart';

/// Central Material 3 theme. Keep all color/typography decisions here so the
/// app stays visually consistent and theming changes happen in one place.
class AppTheme {
  AppTheme._();

  static final ColorScheme _lightColorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.brandSeed,
    brightness: Brightness.light,
  );

  // Navy-blue dark scheme. The seed-derived scheme is used as a base, then the
  // surface family + text + outlines are overridden so dark mode reads as a deep
  // navy (not Material's default neutral gray). Values are hand-tuned to the
  // Settings design: near-black navy scaffold, slightly lighter navy cards.
  static final ColorScheme _darkColorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.brandSeed,
    brightness: Brightness.dark,
  ).copyWith(
    primary: AppColors.primaryLight,
    onPrimary: Colors.white,
    secondaryContainer: const Color(0xFF312E81),
    onSecondaryContainer: const Color(0xFFC7D2FE),
    surface: const Color(0xFF0B1322),
    onSurface: const Color(0xFFEDF1F7),
    onSurfaceVariant: const Color(0xFF93A0B4),
    surfaceContainerLowest: const Color(0xFF070D18),
    surfaceContainerLow: const Color(0xFF111A28),
    surfaceContainer: const Color(0xFF141D2C),
    surfaceContainerHigh: const Color(0xFF182334),
    surfaceContainerHighest: const Color(0xFF1C2838),
    outline: const Color(0xFF2E3C50),
    outlineVariant: const Color(0xFF243141),
  );

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: _lightColorScheme,
    pageTransitionsTheme: _pageTransitionsTheme,
    cardTheme: CardThemeData(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: _lightColorScheme.surfaceContainerHighest,
    ),
    extensions: const [AppPalette.light],
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: _darkColorScheme,
    pageTransitionsTheme: _pageTransitionsTheme,
    cardTheme: CardThemeData(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: _darkColorScheme.surfaceContainerHighest,
    ),
    extensions: const [AppPalette.dark],
  );

  // Smooth, modern page transitions across platforms.
  static const PageTransitionsTheme _pageTransitionsTheme =
      PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        },
      );
}
