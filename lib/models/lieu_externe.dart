class LieuExterne {
  final String nom;
  final String categorie;
  final int distanceM;
  final double? latitude;
  final double? longitude;

  const LieuExterne({
    required this.nom,
    required this.categorie,
    required this.distanceM,
    this.latitude,
    this.longitude,
  });

  factory LieuExterne.fromJson(Map<String, dynamic> json) {
    return LieuExterne(
      nom: json['nom']?.toString() ?? 'Lieu sans nom',
      categorie: json['categorie']?.toString() ?? 'autre',
      distanceM: (json['distance_m'] as num?)?.toInt() ?? 0,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  bool get estCafe => categorie == 'café';
  bool get estRestaurant => categorie == 'restaurant';
}
