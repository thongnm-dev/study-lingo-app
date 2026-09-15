import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Brightness-dependent soft tint colors.
///
/// Brand colors ([AppColors.primary], [AppColors.secondary],
/// [AppColors.accent], skill/progress/settings accents, social brand marks)
/// are brightness-independent and stay in [AppColors]. Read these via
/// `context.palette.<name>` so they follow the active light/dark theme.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color primarySoft;
  final Color secondarySoft;
  final Color accentSoft;

  const AppPalette({
    required this.primarySoft,
    required this.secondarySoft,
    required this.accentSoft,
  });

  /// Light palette — mirrors the original [AppColors] values.
  static const AppPalette light = AppPalette(
    primarySoft: AppColors.primarySoft,
    secondarySoft: AppColors.secondarySoft,
    accentSoft: AppColors.accentSoft,
  );

  /// Dark palette — muted tints appropriate for dark surfaces.
  static const AppPalette dark = AppPalette(
    primarySoft: Color(0xFF312E81),
    secondarySoft: Color(0xFF064E3B),
    accentSoft: Color(0xFF78350F),
  );

  @override
  AppPalette copyWith({
    Color? primarySoft,
    Color? secondarySoft,
    Color? accentSoft,
  }) {
    return AppPalette(
      primarySoft: primarySoft ?? this.primarySoft,
      secondarySoft: secondarySoft ?? this.secondarySoft,
      accentSoft: accentSoft ?? this.accentSoft,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      secondarySoft: Color.lerp(secondarySoft, other.secondarySoft, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
    );
  }
}

/// Convenience accessor: `context.palette.primarySoft`.
extension AppPaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
