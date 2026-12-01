/// Restaurant ou café proche d'une plage (données OpenStreetMap via le serveur).
class LieuProche {
  final String nom;
  final String categorie; // restaurant | café
  final int distanceM; // distance à la plage, en mètres

  const LieuProche({
    required this.nom,
    required this.categorie,
    required this.distanceM,
  });

  factory LieuProche.fromJson(Map<String, dynamic> json) {
    return LieuProche(
      nom: json['nom'] as String,
      categorie: json['categorie'] as String,
      distanceM: (json['distance_m'] as num).toInt(),
    );
  }

  bool get estCafe => categorie == 'café';
}
