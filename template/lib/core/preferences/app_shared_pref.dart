import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive key-value storage. Tokens belong in [Preferences].
class AppSharedPref {
  AppSharedPref(this._prefs);

  final SharedPreferences _prefs;

  Future<bool> setStringValue(String key, String value) =>
      _prefs.setString(key, value);

  String? getStringValue(String key) => _prefs.getString(key);

  Future<bool> saveBoolValue(String key, {required bool value}) =>
      _prefs.setBool(key, value);

  bool getBoolValue(String key, {bool fallback = false}) =>
      _prefs.getBool(key) ?? fallback;

  Future<bool> saveIntValue(String key, int value) => _prefs.setInt(key, value);

  int? getIntValue(String key) => _prefs.getInt(key);

  Future<bool> remove(String key) => _prefs.remove(key);

  Future<bool> clearAll() => _prefs.clear();
}
