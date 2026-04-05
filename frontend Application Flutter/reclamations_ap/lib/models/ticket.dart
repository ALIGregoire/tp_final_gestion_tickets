class Ticket {
  final int id;
  final String titre;
  final String description;
  final String typeTicket;
  final String statut;
  final String priorite;
  final String auteurNom;
  final String dateCreation;
  final String? assigneA;
  final int? assigneAId;
  final List<Map<String, dynamic>>? commentaires;
  final List<Map<String, dynamic>>? historique;

  Ticket({
    required this.id,
    required this.titre,
    required this.description,
    required this.typeTicket,
    required this.statut,
    required this.priorite,
    required this.auteurNom,
    required this.dateCreation,
    this.assigneA,
    this.assigneAId,
    this.commentaires,
    this.historique,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    final auteur = json['auteur'] as Map<String, dynamic>?;
    final assigne = json['assigne_a'] as Map<String, dynamic>?;
    List<Map<String, dynamic>>? comments;
    List<Map<String, dynamic>>? history;
    if (json['commentaires'] != null) {
      comments = List<Map<String, dynamic>>.from(
        (json['commentaires'] as List).map((c) => Map<String, dynamic>.from(c)),
      );
    }
    if (json['historique'] != null) {
      history = List<Map<String, dynamic>>.from(
        (json['historique'] as List).map((h) => Map<String, dynamic>.from(h)),
      );
    }
    return Ticket(
      id: json['id'],
      titre: json['titre'] ?? '',
      description: json['description'] ?? '',
      typeTicket: json['type_ticket'] ?? '',
      statut: json['statut'] ?? '',
      priorite: json['priorite'] ?? '',
      auteurNom: auteur != null
          ? '${auteur["first_name"] ?? ""} ${auteur["last_name"] ?? ""}'.trim()
          : 'Inconnu',
      dateCreation: json['date_creation'] ?? '',
      assigneA: assigne != null
          ? '${assigne["first_name"] ?? ""} ${assigne["last_name"] ?? ""}'
              .trim()
          : null,
      assigneAId: assigne != null ? assigne["id"] as int? : null,
      commentaires: comments,
      historique: history,
    );
  }

  Map<String, dynamic> toJson() => {
        'titre': titre,
        'description': description,
        'type_ticket': typeTicket,
        'priorite': priorite,
      };
}
