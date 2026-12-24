import 'package:flutter/material.dart';

/// Content that scrolls, above an action bar that stays in reach of the thumb.
class PlayerFrame extends StatelessWidget {
  const PlayerFrame({
    super.key,
    required this.children,
    required this.actions,
    this.verdict,
  });

  static const _maxWidth = 640.0;

  final List<Widget> children;
  final Widget actions;

  /// Shown right above [actions], which then stand out from the content.
  final Widget? verdict;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = ((constraints.maxWidth - _maxWidth) / 2).clamp(
        16.0,
        double.infinity,
      );
      final scheme = Theme.of(context).colorScheme;
      return Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(side, 8, side, 24),
              children: children,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: verdict == null ? null : scheme.surfaceContainer,
              border: verdict == null
                  ? null
                  : Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(side, 12, side, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (verdict case final verdict?)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: constraints.maxHeight * 0.45,
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: verdict,
                      ),
                    ),
                  actions,
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// Two choices side by side, the main one last. Under each other when the text
/// is too large.
class TwoButtons extends StatelessWidget {
  const TwoButtons({super.key, required this.other, required this.main});

  final Widget other;
  final Widget main;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        constraints.maxWidth < MediaQuery.textScalerOf(context).scale(300)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [main, const SizedBox(height: 8), other],
          )
        : Row(
            children: [
              Expanded(child: other),
              const SizedBox(width: 12),
              Expanded(child: main),
            ],
          ),
  );
}
