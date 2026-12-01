/// Un signalement publié par un utilisateur sur une plage (EF3 et EF6).
class Signalement {
  final String? id; // attribué par le serveur après l'envoi
  final String plageId;
  final String type; // Méduses | Propreté | Affluence | Drapeau rouge
  final int niveau; // de 1 à 5
  final DateTime dateHeure;
  final String commentaire;

  const Signalement({
    this.id,
    required this.plageId,
    required this.type,
    required this.niveau,
    required this.dateHeure,
    required this.commentaire,
  });

  factory Signalement.fromJson(Map<String, dynamic> json) {
    return Signalement(
      id: json['id'].toString(),
      plageId: json['plage_id'].toString(),
      type: json['type'] as String,
      niveau: (json['niveau'] as num).toInt(),
      dateHeure: DateTime.parse(json['date_heure'] as String).toLocal(),
      commentaire: json['commentaire'] as String,
    );
  }

  /// Corps envoyé au serveur (POST /api/signalements).
  Map<String, dynamic> toJson() {
    return {
      'plage_id': plageId,
      'type': type,
      'niveau': niveau,
      'commentaire': commentaire,
      'date_heure': dateHeure.toIso8601String(),
    };
  }

  /// Date au format « 12/11/2026 à 09:30 ».
  static String formaterDateHeure(DateTime d) {
    String deux(int n) => n.toString().padLeft(2, '0');
    return '${deux(d.day)}/${deux(d.month)}/${d.year} à ${deux(d.hour)}:${deux(d.minute)}';
  }

  String get dateAffichee => formaterDateHeure(dateHeure);
}
