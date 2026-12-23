import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../constants/app_icons.dart';
import '../stroke/writing_check_cubit.dart';
import 'writing_feedback.dart';

/// The check button, replaced by the verdict once the drawing is scored. The
/// height is fixed so the canvas does not move under the finger.
class WritingCheckArea extends StatelessWidget {
  const WritingCheckArea({
    super.key,
    required this.state,
    required this.onCheck,
  });

  final WritingCheckState state;

  /// Null disables the button, e.g. while nothing is drawn.
  final VoidCallback? onCheck;

  @override
  Widget build(BuildContext context) {
    final result = state.result;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 96),
      child: Center(
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: result != null
              ? WritingFeedback(result: result)
              : FilledButton.tonalIcon(
                  onPressed: onCheck,
                  icon: const Icon(AppIcons.check),
                  label: Text(AppLocalizations.of(context).writingCheck),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(200, 52),
                  ),
                ),
        ),
      ),
    );
  }
}
