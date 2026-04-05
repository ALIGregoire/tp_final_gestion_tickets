import 'dart:io' show Platform;

class ApiConfig {
  static const String _envHost =
      String.fromEnvironment('API_HOST', defaultValue: '');
  static const String _envScheme =
      String.fromEnvironment('API_SCHEME', defaultValue: 'http');
  static const int _envPort = int.fromEnvironment('API_PORT', defaultValue: 8000);

  static String get host {
    if (_envHost.isNotEmpty) return _envHost;
    if (Platform.isAndroid) return '10.0.2.2'; // localhost depuis émulateur Android
    return '127.0.0.1'; // Windows/macOS/Linux/iOS simulator
  }

  static String get baseUrl => '$_envScheme://$host:$_envPort/api';
  static String get ticketsBaseUrl => '$baseUrl/tickets';
}
