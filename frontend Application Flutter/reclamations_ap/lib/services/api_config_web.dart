class ApiConfig {
  static const String _envHost =
      String.fromEnvironment('API_HOST', defaultValue: '');
  static const String _envScheme =
      String.fromEnvironment('API_SCHEME', defaultValue: 'http');
  static const int _envPort = int.fromEnvironment('API_PORT', defaultValue: 8000);

  static String get host => _envHost.isNotEmpty ? _envHost : '127.0.0.1';

  static String get baseUrl => '$_envScheme://$host:$_envPort/api';
  static String get ticketsBaseUrl => '$baseUrl/tickets';
}
