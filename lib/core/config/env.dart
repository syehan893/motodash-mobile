/// Runtime configuration for Motodash mobile.
///
/// Override at launch:
/// ```
/// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
/// flutter run --dart-define=USE_MOCK_API=true
/// ```
abstract final class Env {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api/v1',
  );

  /// When true, always use in-memory mock data (ignores network).
  static const bool forceMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: false,
  );

  /// Automatically fall back to mocks when the Nest API is unreachable.
  static const bool mockFallback = bool.fromEnvironment(
    'MOCK_FALLBACK',
    defaultValue: true,
  );

  static const Duration connectTimeout = Duration(seconds: 8);
  static const Duration receiveTimeout = Duration(seconds: 15);

  /// Optional UI bootstrap for demos/screenshots: `login` | `branch` | `home`.
  /// Also readable from web query `?demo=branch|home`.
  static const String demoScreen = String.fromEnvironment(
    'DEMO_SCREEN',
    defaultValue: '',
  );
}
