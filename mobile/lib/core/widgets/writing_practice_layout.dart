import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../constants/app_icons.dart';
import 'skeleton.dart';

/// Frame of a handwriting page: what to write, the canvas, the check and the
/// buttons. On a wide window the canvas moves to the left of the rest, so it
/// stays large enough to write on.
class WritingPracticeLayout extends StatelessWidget {
  const WritingPracticeLayout({
    super.key,
    required this.progress,
    required this.header,
    required this.canvas,
    required this.check,
    required this.isLast,
    required this.nextIsMain,
    required this.onClear,
    required this.onNext,
  });

  static const _maxCanvas = 560.0;

  final double progress;
  final Widget header;
  final Widget canvas;
  final Widget check;
  final bool isLast;

  /// Whether going on is the suggested step. False while there is something to
  /// check first.
  final bool nextIsMain;
  final VoidCallback onClear;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final board = Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: _maxCanvas,
              maxHeight: _maxCanvas,
            ),
            child: canvas,
          ),
        ),
      ),
    );
    final top = Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: header,
    );
    final bottom = Padding(
      padding: const EdgeInsets.all(16),
      child: _buttons(context),
    );
    return Column(
      children: [
        LinearProgressIndicator(value: progress),
        Expanded(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  constraints.maxWidth > constraints.maxHeight
                  ? Row(
                      children: [
                        board,
                        SizedBox(
                          width: 320,
                          child: Center(
                            child: SingleChildScrollView(
                              child: Column(children: [top, check, bottom]),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(children: [top, board, check, bottom]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buttons(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const size = Size.fromHeight(52);
    final icon = Icon(isLast ? AppIcons.check : AppIcons.arrowForward);
    final label = Text(isLast ? l10n.writingFinish : l10n.writingNext);
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onClear,
            icon: const Icon(AppIcons.refresh),
            label: Text(l10n.writingClear),
            style: OutlinedButton.styleFrom(minimumSize: size),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: nextIsMain
              ? FilledButton.icon(
                  onPressed: onNext,
                  icon: icon,
                  label: label,
                  style: FilledButton.styleFrom(minimumSize: size),
                )
              : OutlinedButton.icon(
                  onPressed: onNext,
                  icon: icon,
                  label: label,
                  style: OutlinedButton.styleFrom(minimumSize: size),
                ),
        ),
      ],
    );
  }
}

/// Stands in for the canvas while the characters load.
class WritingPracticeLoading extends StatelessWidget {
  const WritingPracticeLoading({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(24),
    child: Center(
      child: Loading(child: AspectRatio(aspectRatio: 1, child: SkeletonBox())),
    ),
  );
}
