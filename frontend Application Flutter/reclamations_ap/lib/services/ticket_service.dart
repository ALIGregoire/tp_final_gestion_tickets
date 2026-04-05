import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ticket.dart';
import 'api_config.dart';
import 'auth_service.dart';

class TicketService {
  static String get _base => ApiConfig.ticketsBaseUrl;
  static String get _authBase => '${ApiConfig.baseUrl}/auth';
  final AuthService _auth = AuthService();

  Future<Map<String, String>> _headers() async {
    final token = await _auth.getValidAccessToken();
    if (token == null || token.isEmpty) {
      throw Exception('Non authentifié.');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> _request(
    String method,
    Uri uri, {
    Map<String, dynamic>? jsonBody,
  }) async {
    Future<http.Response> send(Map<String, String> headers) {
      switch (method) {
        case 'GET':
          return http.get(uri, headers: headers);
        case 'POST':
          return http.post(uri,
              headers: headers, body: jsonEncode(jsonBody ?? {}));
        case 'PATCH':
          return http.patch(uri,
              headers: headers, body: jsonEncode(jsonBody ?? {}));
        case 'DELETE':
          return http.delete(uri, headers: headers);
        default:
          throw Exception('Méthode HTTP non supportée: $method');
      }
    }

    var headers = await _headers();
    var resp = await send(headers);
    if (resp.statusCode == 401) {
      final ok = await _auth.refreshToken();
      if (!ok) return resp;
      headers = await _headers();
      resp = await send(headers);
    }
    return resp;
  }

  Future<List<Ticket>> listerTickets({
    String? statut,
    String? priorite,
    String? typeTicket,
    int? assigneAId,
    String? search,
    String? ordering,
    int? page,
  }) async {
    final params = <String, String>{};
    if (statut != null) {
      params['statut'] = statut;
    }
    if (priorite != null) {
      params['priorite'] = priorite;
    }
    if (typeTicket != null) {
      params['type_ticket'] = typeTicket;
    }
    if (assigneAId != null) {
      params['assigne_a'] = assigneAId.toString();
    }
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (ordering != null && ordering.trim().isNotEmpty) {
      params['ordering'] = ordering.trim();
    }
    if (page != null) {
      params['page'] = page.toString();
    }

    final uri = Uri.parse('$_base/')
        .replace(queryParameters: params.isEmpty ? null : params);
    final response = await _request('GET', uri);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List results = data['results'] ?? data;
      return results.map((j) => Ticket.fromJson(j)).toList();
    }
    throw Exception('Impossible de charger les tickets.');
  }

  Future<Ticket> getTicket(int id) async {
    final response = await _request('GET', Uri.parse('$_base/$id/'));
    if (response.statusCode == 200) {
      return Ticket.fromJson(jsonDecode(response.body));
    }
    throw Exception('Ticket introuvable.');
  }

  Future<Ticket> creerTicket(Map<String, dynamic> data) async {
    final response =
        await _request('POST', Uri.parse('$_base/'), jsonBody: data);
    if (response.statusCode == 201) {
      return Ticket.fromJson(jsonDecode(response.body));
    }
    throw Exception('Erreur lors de la création du ticket.');
  }

  Future<void> changerStatut(int id, String nouveauStatut) async {
    final r = await _request(
      'PATCH',
      Uri.parse('$_base/$id/changer_statut/'),
      jsonBody: {'statut': nouveauStatut},
    );
    if (r.statusCode >= 400) {
      throw Exception('Erreur changement statut (${r.statusCode}).');
    }
  }

  Future<void> commenter(int id, String contenu) async {
    final r = await _request(
      'POST',
      Uri.parse('$_base/$id/commenter/'),
      jsonBody: {'contenu': contenu},
    );
    if (r.statusCode >= 400) {
      throw Exception('Erreur commentaire (${r.statusCode}).');
    }
  }

  Future<void> assigner(int id, int technicienId) async {
    final r = await _request(
      'PATCH',
      Uri.parse('$_base/$id/assigner/'),
      jsonBody: {'technicien_id': technicienId},
    );
    if (r.statusCode >= 400) {
      throw Exception('Erreur assignation (${r.statusCode}).');
    }
  }

  Future<void> desassigner(int id) async {
    final r = await _request(
      'PATCH',
      Uri.parse('$_base/$id/assigner/'),
      jsonBody: {'technicien_id': null},
    );
    if (r.statusCode >= 400) {
      throw Exception('Erreur desassignation (${r.statusCode}).');
    }
  }

  Future<void> assignerAuto(int id) async {
    final r = await _request(
      'PATCH',
      Uri.parse('$_base/$id/assigner_auto/'),
    );
    if (r.statusCode >= 400) {
      throw Exception('Erreur assignation automatique (${r.statusCode}).');
    }
  }

  Future<List<Map<String, dynamic>>> listerTechniciens() async {
    final r = await _request('GET', Uri.parse('$_authBase/techniciens/'));
    if (r.statusCode == 200) {
      final data = jsonDecode(r.body);
      final List results = data['results'] ?? data;
      return results.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    throw Exception('Impossible de charger les techniciens.');
  }

  Future<Map<String, int>> getStats() async {
    // Endpoint optimisé côté backend (admin), sinon fallback.
    try {
      final r = await _request('GET', Uri.parse('$_base/stats/'));
      if (r.statusCode == 200) {
        final d = jsonDecode(r.body) as Map<String, dynamic>;
        final by = (d['by_statut'] as Map?)?.cast<String, dynamic>() ?? {};
        final byP = (d['by_priorite'] as Map?)?.cast<String, dynamic>() ?? {};
        final total = (d['total'] ?? 0) as int;
        return {
          'total': total,
          'ouvert': (by['OUVERT'] ?? 0) as int,
          'en_cours': (by['EN_COURS'] ?? 0) as int,
          'resolu': (by['RESOLU'] ?? 0) as int,
          'clos': (by['CLOS'] ?? 0) as int,
          'critique': (byP['CRITIQUE'] ?? 0) as int,
          'haute': (byP['HAUTE'] ?? 0) as int,
        };
      }
    } catch (_) {}

    final tickets = await listerTickets();
    return {
      'total': tickets.length,
      'ouvert': tickets.where((t) => t.statut == 'OUVERT').length,
      'en_cours': tickets.where((t) => t.statut == 'EN_COURS').length,
      'resolu': tickets.where((t) => t.statut == 'RESOLU').length,
      'clos': tickets.where((t) => t.statut == 'CLOS').length,
      'critique': tickets.where((t) => t.priorite == 'CRITIQUE').length,
      'haute': tickets.where((t) => t.priorite == 'HAUTE').length,
    };
  }

  Future<Map<String, dynamic>> getPlatformConfig() async {
    final response = await _request(
        'GET', Uri.parse('${ApiConfig.baseUrl}/configurations/'));
    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    }
    throw Exception('Impossible de charger la configuration.');
  }

  Future<List<Map<String, dynamic>>> listerNotifications() async {
    final response =
        await _request('GET', Uri.parse('${ApiConfig.baseUrl}/notifications/'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List results = data['results'] ?? data;
      return results.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    throw Exception('Impossible de charger les notifications.');
  }

  Future<void> marquerNotificationLue(int id) async {
    final response = await _request(
      'PATCH',
      Uri.parse('${ApiConfig.baseUrl}/notifications/$id/'),
      jsonBody: {'lue': true},
    );
    if (response.statusCode >= 400) {
      throw Exception('Erreur notification (${response.statusCode}).');
    }
  }

  Future<void> marquerToutesNotificationsLues() async {
    final response = await _request(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}/notifications/mark_all_read/'),
    );
    if (response.statusCode >= 400) {
      throw Exception('Erreur notifications (${response.statusCode}).');
    }
  }
}
