import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/brand.dart';

/// Applies a language center's colors to [child], keeping light or dark mode.
class BrandTheme extends StatelessWidget {
  const BrandTheme({
    super.key,
    required this.languageCode,
    required this.child,
  });

  /// Learning language code; null keeps the account-level colors.
  final String? languageCode;
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: AppTheme.of(
      Brand.forLanguage(languageCode),
      Theme.of(context).brightness,
    ),
    child: child,
  );
}
