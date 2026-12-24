import '../entities/auth_user.dart';

/// Thrown by [AuthRepository] when authentication fails. [message] is safe to
/// surface to the user.
class AuthException implements Exception {
  const AuthException(this.message, {this.fields = const {}, this.status});
  final String message;

  /// HTTP status of the answer. Null when the server was not reached.
  final int? status;

  /// Messages for single form fields, by their name in the API.
  final Map<String, String> fields;

  @override
  String toString() => 'AuthException: $message';
}

/// Contract the auth Bloc depends on. The Bloc never knows whether this is
/// backed by a fake, Firebase, or a custom REST API — swap the implementation
/// in the data layer without touching presentation.
abstract class AuthRepository {
  /// Emails a 6-digit code and returns the token to pass to [verifyEmail].
  /// Only call it after the user confirmed their age and accepted the terms.
  /// The account does not exist until the code is verified.
  Future<String> signUpWithEmail({
    required String email,
    required String password,
  });

  /// Creates the account and signs in.
  Future<AuthUser> verifyEmail({
    required String verificationToken,
    required String code,
  });

  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthUser> signInWithGoogle();

  Future<AuthUser> signInWithFacebook();

  /// The user saved on this device, or `null` when signed out. Works offline.
  Future<AuthUser?> restoreSession();

  /// Asks the server whether the saved session still works. Returns `true`
  /// when the server can't be reached, so losing the network never signs the
  /// user out.
  Future<bool> isSessionActive();

  /// Clears the session on this device first, then revokes it on the server.
  Future<void> signOut();
}
