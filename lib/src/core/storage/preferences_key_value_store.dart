import 'package:lehieu_core/lehieu_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [KeyValueStore] over shared_preferences, for lehieu_* packages that
/// persist non-secret state (the app guard's cached policy and snooze).
class PreferencesKeyValueStore implements KeyValueStore {
  @override
  Future<String?> read(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  @override
  Future<void> write(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  @override
  Future<void> delete(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
