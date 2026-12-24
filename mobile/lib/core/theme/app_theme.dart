import 'package:flutter/material.dart';

import '../constants/app_icons.dart';
import 'app_palette.dart';
import 'brand.dart';

/// Central Material 3 theme, built from the LangLoop design system tokens. Keep
/// all color/typography decisions here so the app stays visually consistent and
/// theming changes happen in one place.
class AppTheme {
  AppTheme._();

  static final Map<(Brand, Brightness), ThemeData> _cache = {};

  static ThemeData get lightTheme => of(Brand.common, Brightness.light);
  static ThemeData get darkTheme => of(Brand.common, Brightness.dark);

  static ThemeData of(Brand brand, Brightness brightness) =>
      _cache.putIfAbsent((brand, brightness), () => _build(brand, brightness));

  static ColorScheme _scheme(Brand brand, Brightness brightness) {
    final colors = brand.of(brightness);
    final light = brightness == Brightness.light;
    final surface = light ? const Color(0xFFFFFFFF) : const Color(0xFF1E2330);
    final background = light
        ? const Color(0xFFFAF8F5)
        : const Color(0xFF14171F);
    return ColorScheme.fromSeed(
      seedColor: colors.primary,
      brightness: brightness,
    ).copyWith(
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      primaryContainer: colors.soft,
      onPrimaryContainer: colors.text,
      secondary: colors.text,
      onSecondary: light ? Colors.white : colors.onPrimary,
      secondaryContainer: colors.soft,
      onSecondaryContainer: colors.text,
      surface: background,
      onSurface: light ? const Color(0xFF1F2430) : const Color(0xFFF2F4F8),
      onSurfaceVariant: light
          ? const Color(0xFF5B6272)
          : const Color(0xFFAEB5C4),
      surfaceContainerLowest: surface,
      surfaceContainerLow: surface,
      surfaceContainer: surface,
      surfaceContainerHigh: surface,
      surfaceContainerHighest: surface,
      outline: const Color(0xFF7E8595),
      outlineVariant: light ? const Color(0xFFE4E0DA) : const Color(0xFF333A4A),
      error: light ? const Color(0xFFA3170F) : const Color(0xFFFFB3AC),
      onError: light ? Colors.white : const Color(0xFF1F2430),
      errorContainer: light ? const Color(0xFFFDECEA) : const Color(0xFF3D1D1B),
      onErrorContainer: light
          ? const Color(0xFFA3170F)
          : const Color(0xFFFFB3AC),
      surfaceTint: Colors.transparent,
    );
  }

  static ThemeData _build(Brand brand, Brightness brightness) {
    final scheme = _scheme(brand, brightness);
    final light = brightness == Brightness.light;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const buttonSize = Size(64, 48);
    OutlineInputBorder fieldBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: color, width: width),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Be Vietnam Pro',
      textTheme: _textTheme,
      pageTransitionsTheme: _pageTransitionsTheme,
      // Dark mode separates cards with a border, light mode with a shadow.
      cardTheme: CardThemeData(
        elevation: light ? 1 : 0,
        shadowColor: const Color(0x401F2430),
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: light
              ? BorderSide.none
              : BorderSide(color: scheme.outlineVariant),
        ),
        color: scheme.surfaceContainer,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onPrimaryContainer,
          side: BorderSide(color: scheme.outline),
          minimumSize: buttonSize,
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.onPrimaryContainer,
          minimumSize: const Size(44, 44),
          shape: buttonShape,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        isDense: true,
        contentPadding: const EdgeInsets.all(12),
        filled: true,
        fillColor: scheme.surfaceContainer,
        border: fieldBorder(scheme.outline),
        enabledBorder: fieldBorder(scheme.outline),
        focusedBorder: fieldBorder(scheme.primary, 2),
        errorBorder: fieldBorder(scheme.error),
        focusedErrorBorder: fieldBorder(scheme.error, 2),
      ),
      chipTheme: ChipThemeData(
        shape: buttonShape,
        side: WidgetStateBorderSide.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BorderSide(color: scheme.onPrimaryContainer, width: 2)
              : BorderSide(color: scheme.outline),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(shape: buttonShape),
      appBarTheme: const AppBarTheme(scrolledUnderElevation: 0),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(AppIcons.arrowBack),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        linearTrackColor: scheme.outlineVariant,
      ),
      extensions: [light ? AppPalette.light : AppPalette.dark],
    );
  }

  // Material spaces small text out, which reads loose with Vietnamese accents.
  static const TextTheme _textTheme = TextTheme(
    headlineLarge: TextStyle(
      letterSpacing: 0,
      fontSize: 32,
      height: 40 / 32,
      fontWeight: FontWeight.w700,
    ),
    headlineSmall: TextStyle(
      letterSpacing: 0,
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w700,
    ),
    titleLarge: TextStyle(
      letterSpacing: 0,
      fontSize: 20,
      height: 28 / 20,
      fontWeight: FontWeight.w700,
    ),
    titleMedium: TextStyle(
      letterSpacing: 0,
      fontSize: 18,
      height: 26 / 18,
      fontWeight: FontWeight.w600,
    ),
    titleSmall: TextStyle(
      letterSpacing: 0,
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(letterSpacing: 0, fontSize: 16, height: 24 / 16),
    bodyMedium: TextStyle(letterSpacing: 0, fontSize: 14, height: 20 / 14),
    bodySmall: TextStyle(letterSpacing: 0, fontSize: 13, height: 18 / 13),
    labelLarge: TextStyle(
      letterSpacing: 0,
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: TextStyle(letterSpacing: 0, fontSize: 13, height: 18 / 13),
    labelSmall: TextStyle(letterSpacing: 0, fontSize: 13, height: 18 / 13),
  );

  // Smooth, modern page transitions across platforms.
  static const PageTransitionsTheme _pageTransitionsTheme =
      PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        },
      );

  /// For people who asked to reduce motion.
  static const PageTransitionsTheme noTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: _NoTransition(),
      TargetPlatform.iOS: _NoTransition(),
    },
  );
}

class _NoTransition extends PageTransitionsBuilder {
  const _NoTransition();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
