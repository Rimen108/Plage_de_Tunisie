import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/textes.dart';

/// Langue de l'interface (fr, en ou ar). Le choix est gardé sur l'appareil.
class LangueProvider extends ChangeNotifier {
  static const String _cle = 'langue';
  String _code = 'fr';

  LangueProvider() {
    _charger();
  }

  String get code => _code;

  Textes get textes => Textes(_code);

  Locale get locale => Locale(_code);

  Future<void> _charger() async {
    final prefs = await SharedPreferences.getInstance();
    final sauvegarde = prefs.getString(_cle);
    if (sauvegarde != null && sauvegarde != _code) {
      _code = sauvegarde;
      notifyListeners();
    }
  }

  Future<void> changer(String nouveauCode) async {
    if (nouveauCode == _code) return;
    _code = nouveauCode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cle, nouveauCode);
  }
}
