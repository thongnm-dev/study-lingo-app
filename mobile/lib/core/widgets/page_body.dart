import 'package:flutter/material.dart';

/// Scrolling page content, kept at a readable width on tablets.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.maxWidth = 720});

  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = ((constraints.maxWidth - maxWidth) / 2).clamp(
        constraints.maxWidth >= 600 ? 24.0 : 16.0,
        1000.0,
      );
      return ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 32),
        children: children,
      );
    },
  );
}
