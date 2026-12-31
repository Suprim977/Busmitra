import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the login token in the phone's encrypted storage.
class TokenStorage {
  const TokenStorage();

  static const _key = 'auth_token';
  static const _storage = FlutterSecureStorage();

  Future<String?> read() => _storage.read(key: _key);
  Future<void> save(String token) => _storage.write(key: _key, value: token);
  Future<void> delete() => _storage.delete(key: _key);
}
