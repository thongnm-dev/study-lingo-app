import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Asks before a step the user may not have meant. Returns whether they agreed.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  String? cancel,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(cancel ?? AppLocalizations.of(dialog).dialogCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
