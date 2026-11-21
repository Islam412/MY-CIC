import 'package:shared_preferences/shared_preferences.dart';

class LocalStore {
  static SharedPreferences? _instance;

  static Future<void> init() async {
    _instance ??= await SharedPreferences.getInstance();
  }

  static String? read(String key) => _instance?.getString(key);

  static Future<void> write(String key, String value) async {
    try {
      await _instance?.setString(key, value);
    } catch (_) {}
  }

  static Future<void> clear(String key) async {
    try {
      await _instance?.remove(key);
    } catch (_) {}
  }

  static Map<String, String> snapshot() {
    final prefs = _instance;
    if (prefs == null) return const {};
    final result = <String, String>{};
    for (final key in prefs.getKeys().where((key) => key.startsWith('ci_') || key.startsWith('appearance.') || key.startsWith('ai.'))) {
      result[key] = prefs.get(key)?.toString() ?? '';
    }
    return result;
  }

  static Future<void> restore(Map<String, dynamic> values) async {
    final prefs = _instance;
    if (prefs == null) return;
    final keys = prefs.getKeys().where((key) => key.startsWith('ci_') || key.startsWith('appearance.') || key.startsWith('ai.')).toList();
    for (final key in keys) {
      await prefs.remove(key);
    }
    for (final entry in values.entries) {
      if (entry.value is String) await prefs.setString(entry.key, entry.value as String);
    }
  }
}
