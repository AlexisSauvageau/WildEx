import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Garde le token de connexion (JWT) sur le téléphone, de façon chiffrée (Keychain sur iOS, Keystore sur Android)
class TokenStorage {
  TokenStorage._();

  static const _key = 'auth_token';
  static const _storage = FlutterSecureStorage();

  static Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } catch (_) {
      // Arrive parfois sur Android après une réinstallation : on considère qu'il n'y a pas de token.
      return null;
    }
  }

  static Future<void> save(String token) => _storage.write(key: _key, value: token);

  static Future<void> delete() async {
    try {
      await _storage.delete(key: _key);
    } catch (_) {}
  }
}