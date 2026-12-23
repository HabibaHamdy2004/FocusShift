import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline-first JSON persistence backed by SharedPreferences.
/// Keeps all user data safely on the device across app restarts.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStore> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStore(prefs);
  }

  Map<String, dynamic>? readJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Ignore corrupt payload safely rather than crashing startup.
    }
    return null;
  }

  Future<bool> writeJson(String key, Map<String, dynamic> data) =>
      _prefs.setString(key, jsonEncode(data));

  Future<bool> remove(String key) => _prefs.remove(key);

  Future<bool> clearAll() => _prefs.clear();
}
