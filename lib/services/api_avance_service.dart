import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiAvanceException implements Exception {
  final String message;

  const ApiAvanceException(this.message);

  @override
  String toString() => message;
}

class ApiAvanceService {
  static const Duration _timeout = Duration(seconds: 20);

  static String get _baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3001';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3001';
    }

    return 'http://localhost:3001';
  }

  static Uri _uri(String chemin, [Map<String, String>? parametres]) {
    return Uri.parse('$_baseUrl$chemin').replace(
      queryParameters: parametres,
    );
  }

  static Map<String, dynamic> _decoder(http.Response response) {
    final texte = utf8.decode(response.bodyBytes);

    dynamic resultat;

    try {
      resultat = jsonDecode(texte);
    } catch (_) {
      throw const ApiAvanceException(
        'Réponse invalide reçue du serveur.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (resultat is Map && resultat['erreur'] != null) {
        throw ApiAvanceException(resultat['erreur'].toString());
      }

      throw ApiAvanceException(
        'Erreur serveur (${response.statusCode}).',
      );
    }

    if (resultat is! Map<String, dynamic>) {
      throw const ApiAvanceException('Format de réponse inattendu.');
    }

    return resultat;
  }

  static List<Map<String, dynamic>> _decoderListe(
    http.Response response,
  ) {
    final texte = utf8.decode(response.bodyBytes);

    dynamic resultat;

    try {
      resultat = jsonDecode(texte);
    } catch (_) {
      throw const ApiAvanceException(
        'Réponse invalide reçue du serveur.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (resultat is Map && resultat['erreur'] != null) {
        throw ApiAvanceException(resultat['erreur'].toString());
      }

      throw ApiAvanceException(
        'Erreur serveur (${response.statusCode}).',
      );
    }

    if (resultat is! List) {
      throw const ApiAvanceException('Liste de données invalide.');
    }

    return resultat
        .whereType<Map>()
        .map((element) => Map<String, dynamic>.from(element))
        .toList();
  }

  static Future<Map<String, dynamic>> rechercherPlage(
    String nom,
  ) async {
    try {
      final response = await http
          .get(
            _uri('/api/plages/recherche', {'q': nom.trim()}),
          )
          .timeout(_timeout);

      return _decoder(response);
    } catch (e) {
      if (e is ApiAvanceException) rethrow;

      throw const ApiAvanceException(
        'Impossible de rechercher cette plage. Vérifie ta connexion.',
      );
    }
  }

  static Future<List<Map<String, dynamic>>> getLieuxProches(
    String plageId,
  ) async {
    try {
      final response = await http
          .get(_uri('/api/plages/$plageId/lieux'))
          .timeout(_timeout);

      return _decoderListe(response);
    } catch (e) {
      if (e is ApiAvanceException) rethrow;

      throw const ApiAvanceException(
        'Impossible de charger les cafés et restaurants.',
      );
    }
  }

  static Future<List<Map<String, dynamic>>> getPhotos(
    String plageId,
  ) async {
    try {
      final response = await http
          .get(_uri('/api/plages/$plageId/photos'))
          .timeout(_timeout);

      return _decoderListe(response);
    } catch (e) {
      if (e is ApiAvanceException) rethrow;

      throw const ApiAvanceException(
        'Impossible de charger les photos.',
      );
    }
  }

  static Future<Map<String, dynamic>> getItineraire({
    required String plageId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await http
          .get(
            _uri('/api/plages/$plageId/itineraire', {
              'latitude': latitude.toString(),
              'longitude': longitude.toString(),
            }),
          )
          .timeout(_timeout);

      return _decoder(response);
    } catch (e) {
      if (e is ApiAvanceException) rethrow;

      throw const ApiAvanceException(
        'Impossible de calculer cet itinéraire.',
      );
    }
  }

  static Future<Map<String, dynamic>> demanderAssistant({
    required String question,
    Map<String, dynamic> contexte = const {},
  }) async {
    try {
      final response = await http
          .post(
            _uri('/api/assistant'),
            headers: const {
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
            body: utf8.encode(
              jsonEncode({
                'question': question,
                'contexte': contexte,
              }),
            ),
          )
          .timeout(const Duration(seconds: 25));

      return _decoder(response);
    } catch (e) {
      if (e is ApiAvanceException) rethrow;

      throw const ApiAvanceException(
        'CHATT est momentanément indisponible. Réessaie.',
      );
    }
  }
}
