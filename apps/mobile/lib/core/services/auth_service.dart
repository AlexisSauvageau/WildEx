import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Erreur d'authentification avec un message affichable à l'utilisateur.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Tout ce qui touche à la connexion / l'inscription.
/// Convention : en cas d'erreur, la fonction LÈVE une exception
/// ([AuthException] avec un message lisible) ; les écrans l'affichent.
class AuthService {
  AuthService._();

  /// Adresse du back. Surchargeable : `flutter run --dart-define=API_URL=http://192.168.1.20:8080`
  /// L'émulateur Android voit le PC sur 10.0.2.2 (localhost = l'émulateur lui-même).
  static final String apiUrl = const String.fromEnvironment('API_URL').isNotEmpty
      ? const String.fromEnvironment('API_URL')
      : (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
          ? 'http://10.0.2.2:8080'
          : 'http://localhost:8080';

  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'auth_token';

  /// Le JWT à mettre dans `Authorization: Bearer ...` pour les autres appels.
  static Future<String?> token() => _storage.read(key: _tokenKey);

  /// Crée un compte et connecte l'utilisateur.
  static Future<void> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) =>
      _authenticate('/api/auth/register', {
        'fullName': fullName,
        'username': username,
        'email': email,
        'password': password,
      });

  /// Connexion par email + mot de passe.
  static Future<void> logIn({
    required String email,
    required String password,
  }) =>
      _authenticate('/api/auth/login', {'email': email, 'password': password});

  /// Vrai si un token est stocké et que le back l'accepte encore.
  static Future<bool> isLoggedIn() async {
    final t = await token();
    if (t == null) return false;
    try {
      final res = await http
          .get(Uri.parse('$apiUrl/api/me'), headers: {'Authorization': 'Bearer $t'})
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) return true;
      if (res.statusCode == 401) await logOut();
      return false;
    } catch (_) {
      return false; // back injoignable : on repasse par l'onboarding
    }
  }

  /// Connexion avec Google.
  /// TODO: package `google_sign_in`, puis envoyer le token à POST /api/auth/google
  static Future<void> signInWithGoogle() async {
    throw const AuthException('Google sign-in is not available yet.');
  }

  /// Connexion avec Apple.
  /// TODO: package `sign_in_with_apple`, puis envoyer le token à POST /api/auth/apple
  static Future<void> signInWithApple() async {
    throw const AuthException('Apple sign-in is not available yet.');
  }

  /// "Forgot password?" : demande un email de réinitialisation.
  /// TODO(backend): POST /api/auth/forgot-password  body : { email }
  static Future<void> forgotPassword({required String email}) async {
    // TODO(backend): à implémenter.
  }

  /// Déconnexion : supprime le token stocké sur le téléphone.
  static Future<void> logOut() => _storage.delete(key: _tokenKey);

  static Future<void> _authenticate(String path, Map<String, String> body) async {
    final http.Response res;
    try {
      res = await http
          .post(Uri.parse('$apiUrl$path'),
              headers: {'Content-Type': 'application/json'}, body: jsonEncode(body))
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      throw const AuthException("Can't reach the server. Check your connection.");
    }
    if (res.statusCode == 200 || res.statusCode == 201) {
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      await _storage.write(key: _tokenKey, value: json['token'] as String);
      return;
    }
    throw AuthException(switch (res.statusCode) {
      401 => 'Wrong email or password.',
      409 => 'This email or username is already taken.',
      400 => 'Please check the form fields.',
      _ => 'Something went wrong. Please try again.',
    });
  }
}
