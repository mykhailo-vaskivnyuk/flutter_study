import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  LocalStorage({
    required this._key,
    required this._prefs,
  });

  final SharedPreferencesAsync _prefs;
  final String _key;

  Future<Object?> getData() async {
    /// Delay to emulate network delay.
    await Future<void>.delayed(const Duration(seconds: 1));
    final value = await _prefs.getString(_key);

    if (value == null) {
      return null;
    }

    return jsonDecode(value);
  }

  Future<void> saveData(Object json) async {
    final value = jsonEncode(json);

    /// Delay to emulate network delay.
    await Future<void>.delayed(const Duration(seconds: 1));
    await _prefs.setString(_key, value);
  }
}
