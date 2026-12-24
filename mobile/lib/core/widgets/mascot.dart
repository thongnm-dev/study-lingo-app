import 'package:flutter/material.dart';

/// The mascot of a learning language: owl for English, cat for Japanese, panda
/// for Chinese. Decorative, so screen readers skip it.
class Mascot extends StatelessWidget {
  const Mascot({super.key, required this.languageCode, required this.size});

  final String languageCode;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = switch (languageCode) {
      'en' => 'owl',
      'ja' => 'cat',
      'zh' => 'panda',
      _ => null,
    };
    if (name == null) return SizedBox.square(dimension: size);
    return Image.asset(
      'assets/mascots/$name.png',
      width: size,
      height: size,
      excludeFromSemantics: true,
    );
  }
}

/// The three mascots side by side, smaller when the space is narrow.
class MascotTrio extends StatelessWidget {
  const MascotTrio({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (final code in const ['en', 'ja', 'zh'])
        Flexible(
          child: Mascot(languageCode: code, size: size),
        ),
    ],
  );
}

/// A mascot standing in front of a circle, on a brand-colored background.
class MascotHalo extends StatelessWidget {
  const MascotHalo({super.key, required this.languageCode, required this.size});

  final String languageCode;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.bottomCenter,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(
        alpha: Theme.of(context).brightness == Brightness.light ? 0.45 : 0.12,
      ),
    ),
    child: Mascot(languageCode: languageCode, size: size * 0.94),
  );
}
