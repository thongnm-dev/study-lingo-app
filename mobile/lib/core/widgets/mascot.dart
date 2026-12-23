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
