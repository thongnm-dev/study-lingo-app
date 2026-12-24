import 'package:flutter/material.dart';

/// Status colors that Material's [ColorScheme] has no slot for. Read them via
/// `context.palette.<name>` so they follow the active light/dark theme. Always
/// pair them with an icon and text: the Japanese and Chinese brand colors are
/// close to the error and warning colors.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color success;
  final Color successSoft;
  final Color warning;

  const AppPalette({
    required this.success,
    required this.successSoft,
    required this.warning,
  });

  static const AppPalette light = AppPalette(
    success: Color(0xFF14683D),
    successSoft: Color(0xFFE6F6EC),
    warning: Color(0xFF6B4E00),
  );

  static const AppPalette dark = AppPalette(
    success: Color(0xFF7FE0A7),
    successSoft: Color(0xFF173324),
    warning: Color(0xFFFFE08A),
  );

  @override
  AppPalette copyWith({Color? success, Color? successSoft, Color? warning}) {
    return AppPalette(
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

/// Convenience accessor: `context.palette.success`.
extension AppPaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
