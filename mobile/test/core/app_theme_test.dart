import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/core/theme/app_palette.dart';
import 'package:study_lingo/core/theme/app_theme.dart';
import 'package:study_lingo/core/theme/brand.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}'
        .toUpperCase();

void main() {
  for (final brand in Brand.values) {
    for (final brightness in Brightness.values) {
      test('${brand.name} ${brightness.name} text meets WCAG AA', () {
        final theme = AppTheme.of(brand, brightness);
        final s = theme.colorScheme;
        final palette = theme.extension<AppPalette>()!;
        final pairs = {
          'button': (s.onPrimary, s.primary),
          'text on page': (s.onSurface, s.surface),
          'muted on page': (s.onSurfaceVariant, s.surface),
          'muted on card': (s.onSurfaceVariant, s.surfaceContainer),
          'brand on page': (s.onPrimaryContainer, s.surface),
          'brand on card': (s.onPrimaryContainer, s.surfaceContainer),
          'brand on soft': (s.onPrimaryContainer, s.primaryContainer),
          'error on card': (s.error, s.surfaceContainer),
          'error on soft': (s.onErrorContainer, s.errorContainer),
          'success on card': (palette.success, s.surfaceContainer),
          'success on soft': (palette.success, palette.successSoft),
          'warning on card': (palette.warning, s.surfaceContainer),
        };
        for (final MapEntry(key: name, value: (fg, bg)) in pairs.entries) {
          expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: name);
        }
        expect(_contrast(s.outline, s.surfaceContainer), greaterThan(3));
      });
    }
  }

  test('brand colors match the web design tokens', () {
    final tokens = File(
      '../langloop/src/packages/design-tokens/src/index.ts',
    ).readAsStringSync();
    for (final (brand, key) in [
      (Brand.common, 'common'),
      (Brand.english, 'en'),
      (Brand.japanese, 'ja'),
      (Brand.chinese, 'zh'),
    ]) {
      for (final c in [brand.light, brand.dark]) {
        expect(
          tokens,
          contains(
            '$key: { primary: "${_hex(c.primary)}", '
            'onPrimary: "${_hex(c.onPrimary)}", '
            'soft: "${_hex(c.soft)}", text: "${_hex(c.text)}" }',
          ),
        );
      }
    }
  });
}
