import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'secure_store.dart';

class FlutterSecureStore implements SecureStore {
  const FlutterSecureStore();

  static const _storage = FlutterSecureStorage();
  static const _key = 'auth_token';

  @override
  Future<void> saveToken(String token) =>
      _storage.write(key: _key, value: token);

  @override
  Future<String?> readToken() => _storage.read(key: _key);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
