import 'package:flutter/foundation.dart';

/// Adresse du serveur Chatt (backend Node.js, port 3000).
///
/// « localhost » désigne la machine sur laquelle tourne l'application :
///  - Émulateur Android : l'émulateur est une machine à part. Le PC qui
///    lance le backend est joignable par l'adresse spéciale 10.0.2.2.
///  - Chrome / Windows : c'est votre PC, donc localhost fonctionne.
///  - Téléphone réel (même Wi-Fi) : utiliser l'adresse IP du PC
///    (ex. http://192.168.1.20:3000) et lancer le backend avec
///    `npm start` (il écoute déjà sur toutes les adresses).
class ApiConfig {
  static const int port = 3001;

  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:$port';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:$port';
    }
    return 'http://localhost:$port';
  }

  /// Durée maximale d'attente d'une réponse. Le premier appel peut être
  /// plus long : le serveur rafraîchit la météo des plages.
  static const Duration timeout = Duration(seconds: 15);
}
