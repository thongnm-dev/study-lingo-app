abstract class AppConstants {
  static const String appName = 'LangLoop';

  /// Set with `--dart-define=API_BASE_URL=...`. The default reaches a backend on
  /// the same computer; Android needs `adb reverse tcp:4000 tcp:4000` first.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:4000',
  );
  static const Duration httpConnectTimeout = Duration(seconds: 30);
  static const Duration httpReceiveTimeout = Duration(seconds: 30);
}
