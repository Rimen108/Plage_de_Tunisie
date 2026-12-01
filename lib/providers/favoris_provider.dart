import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Plages mises en favori (EF5). Les favoris sont gardés sur l'appareil.
class FavorisProvider extends ChangeNotifier {
  static const String _cle = 'favoris';
  static const List<String> favorisInitiaux = ['1', '5', '8'];

  Set<String> _ids = favorisInitiaux.toSet();

  FavorisProvider() {
    _charger();
  }

  Set<String> get ids => Set.unmodifiable(_ids);

  bool estFavori(String plageId) => _ids.contains(plageId);

  Future<void> _charger() async {
    final prefs = await SharedPreferences.getInstance();
    final sauvegarde = prefs.getStringList(_cle);
    if (sauvegarde != null) {
      _ids = sauvegarde.toSet();
      notifyListeners();
    }
  }

  /// Ajoute la plage aux favoris, ou la retire si elle y est déjà.
  Future<void> basculer(String plageId) async {
    if (!_ids.add(plageId)) _ids.remove(plageId);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_cle, _ids.toList());
  }
}
