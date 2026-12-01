import 'plage.dart';

/// Une plage recommandée par l'agent (GET /api/recommandations).
/// `raisons` contient des codes (ex. « mer_calme ») traduits par Textes.
class Recommandation {
  final Plage plage;
  final int score; // de 0 à 100
  final List<String> raisons;

  const Recommandation({
    required this.plage,
    required this.score,
    required this.raisons,
  });

  factory Recommandation.fromJson(Map<String, dynamic> json) {
    return Recommandation(
      plage: Plage.fromJson(json['plage'] as Map<String, dynamic>),
      score: (json['score'] as num).toInt(),
      raisons: (json['raisons'] as List<dynamic>).map((e) => e as String).toList(),
    );
  }
}
