abstract interface class SecureStore {
  Future<void> saveToken(String token);
  Future<String?> readToken();
  Future<void> clear();
}
