/// Central API configuration for StudyMate.
///
/// Uses the deployed Render backend by default across Web, Android, iOS, and desktop.
/// To point to a local backend during development, pass:
///   flutter run --dart-define=API_BASE_URL=http://localhost:5000/api
class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static const String productionBaseUrl =
      'https://studymate-api-setn.onrender.com/api';

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    return productionBaseUrl;
  }

  /// Longer timeout accommodates Render free-tier cold starts.
  static const Duration requestTimeout = Duration(seconds: 45);
}
