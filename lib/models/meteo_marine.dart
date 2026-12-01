/// Météo de la mer et du ciel pour une plage (données envoyées par le serveur).
/// Les textes affichés (« 0,4 m », « Mer calme »…) sont produits dans Textes.
class MeteoMarine {
  final double hauteurVagues; // en mètres
  final double periode; // en secondes
  final double temperatureEau; // en °C
  final int vent; // en km/h
  final int uv; // indice UV

  const MeteoMarine({
    required this.hauteurVagues,
    required this.periode,
    required this.temperatureEau,
    required this.vent,
    required this.uv,
  });

  factory MeteoMarine.fromJson(Map<String, dynamic> json) {
    return MeteoMarine(
      hauteurVagues: (json['hauteur_vagues'] as num).toDouble(),
      periode: (json['periode'] as num).toDouble(),
      temperatureEau: (json['temperature_eau'] as num).toDouble(),
      vent: (json['vent'] as num).toInt(),
      uv: (json['uv'] as num).toInt(),
    );
  }
}
