/// App-wide configuration. Values can be overridden at build time with
/// `--dart-define`, for example `--dart-define=API_BASE_URL=https://api.acme.com`.
class AppConfig {
  const AppConfig._();

  static const String appName = 'GetX MVP Template';

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.example.com',
  );

  /// When true the app runs on in-memory fake repositories and needs no
  /// backend. Switch to the real API with `--dart-define=USE_FAKE_DATA=false`.
  static const bool useFakeData = bool.fromEnvironment(
    'USE_FAKE_DATA',
    defaultValue: true,
  );
}
