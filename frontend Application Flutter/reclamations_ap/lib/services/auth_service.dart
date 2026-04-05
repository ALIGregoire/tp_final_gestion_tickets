import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class AuthService {
  static String get baseUrl => ApiConfig.baseUrl;
  static const _skewSeconds = 10;

  // ── Login ────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/login/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', data['access']);
        await prefs.setString('refresh_token', data['refresh']);
        await _chargerProfil(data['access']);
        return {'success': true};
      }
      final err = jsonDecode(response.body);
      return {
        'success': false,
        'message': err['detail'] ?? 'Email ou mot de passe incorrect.'
      };
    } catch (_) {
      return {
        'success': false,
        'message': 'Connexion impossible au serveur. Verifiez l API et le reseau.',
      };
    }
  }

  // ── Register ─────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
    String telephone = '',
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/register/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'first_name': firstName,
              'last_name': lastName,
              'username': username,
              'email': email,
              'password': password,
              'telephone': telephone,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 201) return {'success': true};
      final err = jsonDecode(response.body);
      final msgs = err is Map
          ? err.values.expand((v) => v is List ? v : [v]).join(' ')
          : 'Erreur lors de l\'inscription.';
      return {'success': false, 'message': msgs};
    } catch (_) {
      return {
        'success': false,
        'message': 'Inscription impossible tant que le serveur ne repond pas.',
      };
    }
  }

  // ── Profil ───────────────────────────────────────────────────────────────
  Future<void> _chargerProfil(String token) async {
    try {
      final resp = await http
          .get(
            Uri.parse('$baseUrl/auth/profil/'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 8));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_role', data['role'] ?? 'CITOYEN');
        final nom =
            '${data['first_name'] ?? ''} ${data['last_name'] ?? ''}'.trim();
        await prefs.setString(
            'user_nom', nom.isNotEmpty ? nom : data['email'] ?? '');
        await prefs.setString('user_email', data['email'] ?? '');
      }
    } catch (_) {}
  }

  // ── Logout ───────────────────────────────────────────────────────────────
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ── Token ────────────────────────────────────────────────────────────────
  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<bool> isLoggedIn() async {
    final token = await getValidAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<String> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role') ?? 'CITOYEN';
  }

  Future<String> getNom() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_nom') ?? 'Utilisateur';
  }

  // ── Refresh ──────────────────────────────────────────────────────────────
  Future<bool> refreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final refresh = prefs.getString('refresh_token');
    if (refresh == null) return false;
    try {
      final resp = await http
          .post(
            Uri.parse('$baseUrl/auth/refresh/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'refresh': refresh}),
          )
          .timeout(const Duration(seconds: 8));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        await prefs.setString('access_token', data['access']);
        return true;
      }
    } catch (_) {
      return false;
    }
    await logout();
    return false;
  }

  Future<String?> getValidAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token == null || token.isEmpty) return null;

    if (!_isExpiredJwt(token)) {
      // Profil en cache absent ? On le recharge sans bloquer.
      if ((prefs.getString('user_role') ?? '').isEmpty) {
        _chargerProfil(token);
      }
      return token;
    }

    final ok = await refreshToken();
    if (!ok) return null;
    return prefs.getString('access_token');
  }

  bool _isExpiredJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;
      final payload = _decodeBase64Url(parts[1]);
      final data = jsonDecode(payload) as Map<String, dynamic>;
      final exp = data['exp'];
      if (exp is! int) return true;
      final now = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      return now >= (exp - _skewSeconds);
    } catch (_) {
      return true;
    }
  }

  String _decodeBase64Url(String input) {
    final normalized = base64Url.normalize(input);
    return utf8.decode(base64Url.decode(normalized));
  }
}
