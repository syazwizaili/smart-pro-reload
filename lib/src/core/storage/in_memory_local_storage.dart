import 'local_storage.dart';

class InMemoryLocalStorage implements LocalStorage {
  final Map<String, Object?> _store = {};

  @override
  Future<Map<String, Object?>?> readJson(String key) async {
    final value = _store[key];
    if (value is Map<String, Object?>) {
      return Map<String, Object?>.from(value);
    }
    return null;
  }

  @override
  Future<void> writeJson(String key, Map<String, Object?> value) async {
    _store[key] = Map<String, Object?>.from(value);
  }
}
