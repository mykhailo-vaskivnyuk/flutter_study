import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockSharedPreferencesAsync extends Fake
    implements SharedPreferencesAsync {
  MockSharedPreferencesAsync([Map<String, Object>? data])
    : _data = Map<String, Object>.from(data ?? const {});

  final Map<String, Object> _data;

  @override
  Future<String?> getString(String key) async => _data[key] as String?;

  @override
  Future<void> setString(String key, String value) async {
    _data[key] = value;
  }
}
