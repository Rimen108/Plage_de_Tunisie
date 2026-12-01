import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Profil, transport et priorités utilisés par l'assistant de recommandation (EF7).
/// Les réglages sont gardés sur l'appareil.
class ProfilProvider extends ChangeNotifier {
  static const String _cleProfil = 'profil';
  static const String _cleTransport = 'transport';
  static const String _clePriorites = 'priorites';

  String _profil = 'Jeune';
  String _transport = 'Voiture normale';
  Set<String> _prioritesChoisies = {};

  ProfilProvider() {
    _charger();
  }

  String get profil => _profil;

  String get transport => _transport;

  Set<String> get prioritesChoisies => Set.unmodifiable(_prioritesChoisies);

  Future<void> _charger() async {
    final prefs = await SharedPreferences.getInstance();
    _profil = prefs.getString(_cleProfil) ?? _profil;
    _transport = prefs.getString(_cleTransport) ?? _transport;
    _prioritesChoisies = (prefs.getStringList(_clePriorites) ?? <String>[]).toSet();
    notifyListeners();
  }

  Future<void> setProfil(String valeur) async {
    _profil = valeur;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cleProfil, valeur);
  }

  Future<void> setTransport(String valeur) async {
    _transport = valeur;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cleTransport, valeur);
  }

  Future<void> setPriorites(Set<String> valeurs) async {
    _prioritesChoisies = Set.of(valeurs);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_clePriorites, _prioritesChoisies.toList());
  }
}
