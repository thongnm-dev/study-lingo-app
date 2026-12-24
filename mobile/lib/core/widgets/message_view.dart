import 'package:flutter/material.dart';

import 'mascot.dart';

/// A card that explains an empty part of the app, with the way on. Shows the
/// mascot of [languageCode], or all three.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.languageCode,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final String? languageCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            if (languageCode case final code?)
              Mascot(languageCode: code, size: 120)
            else
              const MascotTrio(size: 88),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
