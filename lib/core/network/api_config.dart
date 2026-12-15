/// Where the driver app talks to the Wasalni API.
abstract final class ApiConfig {
  /// The deployed API. Override with --dart-define=WASALNI_API_URL=... for a
  /// local server.
  static const String baseUrl = String.fromEnvironment(
    'WASALNI_API_URL',
    defaultValue: 'https://wasalni-api-65v8.onrender.com',
  );

  static const String apiPrefix = '$baseUrl/api/v1';
}
