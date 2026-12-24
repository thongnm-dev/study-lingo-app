import 'package:flutter/services.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

import '../config/di/service_locator.dart';
import '../config/router/app_router.dart';
import '../config/router/route_names.dart';
import '../core/session/current_user.dart';
import '../features/account/presentation/bloc/account_cubit.dart';
import '../features/auth/domain/entities/auth_user.dart';
import '../features/auth/domain/repositories/auth_repository.dart';

/// Signs the user back in from this device's storage, without the network.
Future<void> restoreSession() async {
  getIt<CurrentUser>().value = await getIt<AuthRepository>().restoreSession();
  await getIt<AccountCubit>().restore();
}

/// Returns to the login page when the server no longer accepts the session,
/// for example after a password reset on another device.
Future<void> signOutIfRevoked() async {
  final user = getIt<CurrentUser>().value;
  if (user == null || await getIt<AuthRepository>().isSessionActive()) return;
  // Leave a newer sign-in alone.
  if (!identical(getIt<CurrentUser>().value, user)) return;
  getIt<CurrentUser>().value = null;
  appRouter.go(RouteNames.auth);
}

/// Starts the session of [user] and returns the first page to open: the
/// language choice until there is a language, then the overview.
Future<String> startSession(AuthUser user, {bool isNewAccount = false}) async {
  getIt<CurrentUser>().value = user;
  final account = getIt<AccountCubit>();
  await account.load();
  if (isNewAccount) {
    final timezone = await deviceTimezone();
    try {
      if (timezone != null) await account.update(timezone: timezone);
    } on AuthException {
      // The user can still change it in Settings.
    }
  }
  return account.state.account != null && account.state.enrollments.isEmpty
      ? RouteNames.chooseLanguage
      : RouteNames.overview;
}

/// IANA time zone of this device, or null when the system doesn't tell.
Future<String?> deviceTimezone() async {
  try {
    final zone = (await FlutterTimezone.getLocalTimezone()).identifier;
    // Some systems still use the old name.
    return zone == 'Asia/Saigon' ? 'Asia/Ho_Chi_Minh' : zone;
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}
