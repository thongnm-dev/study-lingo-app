import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import 'study_text.dart';

enum Mark { right, wrong }

/// An option, word or half of a pair to tap. Its verdict shows as color and
/// icon.
class AnswerTile extends StatelessWidget {
  const AnswerTile(
    this.text, {
    super.key,
    required this.onTap,
    this.selected = false,
    this.mark,
    this.number,
    this.fill = true,
    this.inGroup = false,
  });

  final String text;
  final VoidCallback? onTap;
  final bool selected;
  final Mark? mark;

  /// Shows which pair it belongs to.
  final int? number;

  /// Whether to take the whole width.
  final bool fill;

  /// Whether only one of the tiles around it can be selected.
  final bool inGroup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (border, background, foreground) = switch (mark) {
      Mark.right => (
        context.palette.success,
        context.palette.successSoft,
        context.palette.success,
      ),
      Mark.wrong => (
        scheme.error,
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      null when selected => (
        scheme.onPrimaryContainer,
        scheme.primaryContainer,
        scheme.onSurface,
      ),
      null => (scheme.outline, scheme.surfaceContainer, scheme.onSurface),
    };
    final label = StudyText(
      text,
      style: theme.textTheme.bodyLarge?.copyWith(
        color: foreground,
        fontWeight: selected || mark != null ? FontWeight.w600 : null,
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: inGroup ? true : null,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: border,
            width: selected || mark != null ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  if (number case final number?) ...[
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      child: Text(
                        '$number',
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (fill) Expanded(child: label) else Flexible(child: label),
                  if (mark != null)
                    Icon(
                      mark == Mark.right ? AppIcons.check : AppIcons.close,
                      size: 18,
                      color: foreground,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
