import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'mascot.dart';

/// Shared empty-state for load failures: mascot + message + retry button.
///
/// Use this anywhere a screen needs to surface a "failed to load" state with a
/// retry action. Callers supply the resolved [message] (already falling back to
/// a feature-specific default) and the [onRetry] callback.
class ErrorRetryView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  /// Wrap content in a [Center]. Set to false when the host already centers
  /// (e.g. inside an [Expanded] column with `mainAxisAlignment: center`).
  final bool centered;

  /// Shows the mascot of this language instead of all three.
  final String? languageCode;

  const ErrorRetryView({
    super.key,
    required this.message,
    required this.onRetry,
    this.centered = true,
    this.languageCode,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (languageCode case final code?)
            Mascot(languageCode: code, size: 96)
          else
            const MascotTrio(size: 72),
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onRetry,
            child: Text(AppLocalizations.of(context).retry),
          ),
        ],
      ),
    );
    return centered ? Center(child: content) : content;
  }
}
