import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/plage.dart';
import '../models/recommandation.dart';
import '../models/signalement.dart';
import 'textes.dart';

/// Erreur de communication avec le serveur.
/// `cle` est une clé de Textes (message principal), `detail` le message renvoyé
/// par le serveur (en français), `horsLigne` vaut vrai si le serveur ne répond pas.
class ApiException implements Exception {
  final String cle;
  final bool horsLigne;
  final String? detail;

  const ApiException(this.cle, {this.horsLigne = false, this.detail});

  String messagePour(Textes t) {
    final principal = t[cle];
    if (horsLigne) return '$principal\n${t['erreur.serveur']}';
    if (detail != null) return '$principal\n$detail';
    return principal;
  }
}

/// Appels à l'API du backend Chatt (même structure que ApiService de Rihla).
class ApiService {
  /// Message à afficher pour n'importe quelle erreur levée par ce service.
  static String messagePour(Object erreur, Textes t, String cleParDefaut) {
    if (erreur is ApiException) return erreur.messagePour(t);
    return '${t[cleParDefaut]}\n${t['erreur.serveur']}';
  }

  static Uri _uri(String chemin, [Map<String, String>? requete]) {
    return Uri.parse('${ApiConfig.baseUrl}$chemin').replace(queryParameters: requete);
  }

  /// Lit la réponse : en cas d'erreur HTTP, lève une ApiException avec le détail.
  static dynamic _decoder(http.Response reponse, String cle) {
    final corps = reponse.bodyBytes.isEmpty ? null : jsonDecode(utf8.decode(reponse.bodyBytes));
    if (reponse.statusCode >= 400) {
      throw ApiException(cle, detail: _detailErreur(corps));
    }
    return corps;
  }

  static String? _detailErreur(dynamic corps) {
    if (corps is! Map<String, dynamic>) return null;
    final erreurs = corps['erreurs'];
    if (erreurs is List) return erreurs.join('\n');
    final erreur = corps['erreur'];
    return erreur is String ? erreur : null;
  }

  /// Exécute une requête. Toute panne (pas de réponse, délai dépassé) devient
  /// une ApiException « hors ligne ».
  static Future<dynamic> _executer(
    Future<http.Response> Function() requete,
    String cle,
  ) async {
    try {
      final reponse = await requete().timeout(ApiConfig.timeout);
      return _decoder(reponse, cle);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(cle, horsLigne: true);
    }
  }

  /// GET /api/plages
  static Future<List<Plage>> getPlages() async {
    final corps = await _executer(() => http.get(_uri('/api/plages')), 'erreur.plages');
    return (corps as List<dynamic>)
        .map((e) => Plage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /api/plages/:id/signalements
  static Future<List<Signalement>> getSignalements(String plageId) async {
    final corps = await _executer(
      () => http.get(_uri('/api/plages/$plageId/signalements')),
      'erreur.signalements',
    );
    return (corps as List<dynamic>)
        .map((e) => Signalement.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// POST /api/signalements : renvoie le signalement enregistré (avec son id).
  static Future<Signalement> creerSignalement(Signalement signalement) async {
    final corps = await _executer(
      () => http.post(
        _uri('/api/signalements'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(signalement.toJson()),
      ),
      'erreur.envoi',
    );
    return Signalement.fromJson(corps as Map<String, dynamic>);
  }

  /// GET /api/recommandations : les 3 meilleures plages pour ce profil.
  static Future<List<Recommandation>> getRecommandations({
    required String profil,
    required String transport,
    required List<String> priorites,
  }) async {
    final uri = _uri('/api/recommandations', {
      'profil': profil,
      'transport': transport,
      'priorites': priorites.join(','),
    });
    final corps = await _executer(() => http.get(uri), 'erreur.recommandations');
    return (corps as List<dynamic>)
        .map((e) => Recommandation.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
