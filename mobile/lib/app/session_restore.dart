import '../config/di/service_locator.dart';
import '../config/router/app_router.dart';
import '../config/router/route_names.dart';
import '../core/session/current_user.dart';
import '../features/auth/domain/repositories/auth_repository.dart';

/// Signs the user back in from this device's storage, without the network.
Future<void> restoreSession() async {
  getIt<CurrentUser>().value = await getIt<AuthRepository>().restoreSession();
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
