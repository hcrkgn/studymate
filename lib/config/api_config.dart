import 'package:flutter/foundation.dart';

/// Central API configuration for StudyMate.
///
/// Automatically picks the right host per platform:
/// - Web / Windows / macOS / Linux / iOS Simulator -> http://localhost:5000/api
/// - Android Emulator -> http://10.0.2.2:5000/api
///
/// For a real physical phone on the same Wi-Fi, pass your PC IP at build/run time:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.25:5000/api
class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:5000/api';
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:5000/api';
      default:
        return 'http://localhost:5000/api';
    }
  }

  static const Duration requestTimeout = Duration(seconds: 12);
}
