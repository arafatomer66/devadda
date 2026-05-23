class ApiConfig {
  // Android emulator reaches host via 10.0.2.2; iOS sim & desktop use localhost.
  // Override at run time with: flutter run --dart-define=API_BASE_URL=...
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api',
  );
}
