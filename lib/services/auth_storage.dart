import 'package:shared_preferences/shared_preferences.dart';

class AuthStorageKeys {
  static const String onboardingSeen = 'qode.onboardingSeen';
  static const String accounts = 'qode.accounts';
  static const String sessionEmail = 'qode.sessionEmail';
}

abstract class AuthStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SharedPrefsAuthStorage implements AuthStorage {
  SharedPrefsAuthStorage();

  @override
  Future<String?> read(String key) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(key);
  }

  @override
  Future<void> write(String key, String value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(key, value);
  }

  @override
  Future<void> delete(String key) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(key);
  }
}

class InMemoryAuthStorage implements AuthStorage {
  InMemoryAuthStorage([Map<String, String> initial = const {}])
    : _values = Map.of(initial);

  final Map<String, String> _values;

  Map<String, String> get values => Map.unmodifiable(_values);

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }
}
