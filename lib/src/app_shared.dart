import 'package:shared_preferences/shared_preferences.dart';

class AppShared {
  static late SharedPreferences _prefs;
  static Future<void> initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    if (_prefs.getStringList('searches') == null) {
      await _prefs.setStringList('searches', []);
    }
    getSearches();
  }

  static Future<void> saveSearch(keyword) async {
    final list = getSearches().toSet().toList();
    list.add(keyword);
    _prefs.setStringList('searches', list);
  }

  static List<String> getSearches() => _prefs.getStringList('searches')!;
  static Future<void> clearSearches() async =>
      await _prefs.setStringList('searches', []);
}
