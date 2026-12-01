import 'lieu_proche.dart';
import 'meteo_marine.dart';

/// Une plage de Tunisie, telle que la renvoie le serveur (GET /api/plages).
class Plage {
  final String id;
  final String nom;
  final String gouvernorat;
  final String description;
  final double latitude;
  final double longitude;
  final String accesRoute; // goudronnee | piste_praticable | piste_4x4
  final bool parking;
  final String escaliers; // aucun | peu | nombreux
  final bool ombre;
  final bool toilettes;
  final int accessibiliteSeniors; // note de 1 à 5
  final double distanceKm;
  final int dureeMin;
  final MeteoMarine meteo;
  final List<LieuProche> lieux;

  const Plage({
    required this.id,
    required this.nom,
    required this.gouvernorat,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.accesRoute,
    required this.parking,
    required this.escaliers,
    required this.ombre,
    required this.toilettes,
    required this.accessibiliteSeniors,
    required this.distanceKm,
    required this.dureeMin,
    required this.meteo,
    required this.lieux,
  });

  factory Plage.fromJson(Map<String, dynamic> json) {
    return Plage(
      id: json['id'].toString(),
      nom: json['nom'] as String,
      gouvernorat: json['gouvernorat'] as String,
      description: json['description'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      accesRoute: json['acces_route'] as String,
      parking: json['parking'] as bool,
      escaliers: json['escaliers'] as String,
      ombre: json['ombre'] as bool,
      toilettes: json['toilettes'] as bool,
      accessibiliteSeniors: (json['accessibilite_seniors'] as num).toInt(),
      distanceKm: (json['distance_km'] as num).toDouble(),
      dureeMin: (json['duree_min'] as num).toInt(),
      meteo: MeteoMarine.fromJson(json['meteo'] as Map<String, dynamic>),
      lieux: (json['lieux'] as List<dynamic>)
          .map((e) => LieuProche.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
