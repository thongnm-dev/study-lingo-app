import 'package:flutter/material.dart';

import '../../features/auth/domain/repositories/auth_repository.dart';

void showMessage(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(behavior: SnackBarBehavior.floating, content: Text(message)),
      );

/// Runs a change on the server and shows the message when it fails. Returns
/// whether it succeeded.
Future<bool> trySave(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
    return true;
  } on AuthException catch (e) {
    if (context.mounted) {
      showMessage(context, e.fields.values.firstOrNull ?? e.message);
    }
    return false;
  }
}
