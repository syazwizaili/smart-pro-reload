abstract interface class LocalStorage {
  Future<Map<String, Object?>?> readJson(String key);

  Future<void> writeJson(String key, Map<String, Object?> value);
}
