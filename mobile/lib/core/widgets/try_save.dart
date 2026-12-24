import 'package:flutter/material.dart';

import '../../features/auth/domain/repositories/auth_repository.dart';
import 'app_toast.dart';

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
      AppToast.error(context, e.fields.values.firstOrNull ?? e.message);
    }
    return false;
  }
}
