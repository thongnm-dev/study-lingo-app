import 'auth_repository.dart' show AuthException;

/// Contract for the "forgot password" flow, kept separate from [AuthRepository]
/// so the sign-in/out contract stays focused. The Bloc depends on this
/// interface only — swap a fake for Firebase/REST without touching presentation.
///
/// Every method may throw [AuthException]; its [AuthException.message] is safe
/// to surface to the user.
abstract class PasswordResetRepository {
  /// Emails a one-time code to [email] and returns the token to pass to
  /// [verifyOtp]. Succeeds even when no account uses the address, so the app
  /// can't be used to find out who has one.
  Future<String> requestOtp({required String email});

  /// Validate the [code] the user received. Returns a
  /// short-lived reset token to be passed to [resetPassword] — proving the
  /// code was verified without re-sending it. Throws [AuthException] when the
  /// code is wrong or expired.
  Future<String> verifyOtp({
    required String verificationToken,
    required String code,
  });

  /// Set a new password using the [resetToken] obtained from [verifyOtp].
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  });
}
