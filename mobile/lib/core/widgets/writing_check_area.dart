import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../constants/app_icons.dart';
import '../stroke/writing_check_cubit.dart';
import 'writing_feedback.dart';

/// The check button, replaced by the verdict once the drawing is scored, or a
/// note when the character has no stroke data. The height is the same for all
/// so the canvas does not move under the finger.
class WritingCheckArea extends StatelessWidget {
  const WritingCheckArea({
    super.key,
    required this.state,
    required this.onCheck,
    this.available = true,
  });

  final WritingCheckState state;

  /// Null disables the button, e.g. while nothing is drawn.
  final VoidCallback? onCheck;

  /// Whether the character can be checked at all.
  final bool available;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = state.result;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 96),
      child: Center(
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: !available
              ? Text(
                  l10n.writingNotChecked,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              : result != null
              ? WritingFeedback(result: result)
              : FilledButton.icon(
                  onPressed: onCheck,
                  icon: const Icon(AppIcons.check),
                  label: Text(l10n.writingCheck),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(200, 52),
                  ),
                ),
        ),
      ),
    );
  }
}
