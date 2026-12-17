import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// La langue de TOUTE l'app : 'fr' (français) ou 'en' (anglais).
// Gardée après la fermeture de l'app (shared_preferences).
class LanguageProvider extends ChangeNotifier {
  static const _key = 'language';

  String _lang = 'fr';

  LanguageProvider({bool persist = true}) {
    if (persist) _readSaved();
  }

  String get lang => _lang;
  bool get isFrench => _lang == 'fr';

  void setLang(String lang) {
    if (lang == _lang) return;
    _lang = lang;
    notifyListeners();
    _save();
  }

  Future<void> _readSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key);
      if (saved == 'fr' || saved == 'en') {
        _lang = saved!;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Langue non relue : $e');
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, _lang);
    } catch (e) {
      debugPrint('Langue non sauvegardée : $e');
    }
  }
}
