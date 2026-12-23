/// Keys of what a signed-in session keeps in secure storage. Signing out
/// deletes all of them.
abstract class SessionKeys {
  const SessionKeys._();

  static const token = 'session_token';
  static const user = 'session_user';

  /// Last answers of the server, so the app opens at once with the right theme
  /// and languages.
  static const account = 'session_account';
  static const enrollments = 'session_enrollments';

  static const all = [token, user, account, enrollments];
}
