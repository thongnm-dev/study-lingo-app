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

  static final ColorScheme _darkColorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.brandSeed,
    brightness: Brightness.dark,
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
