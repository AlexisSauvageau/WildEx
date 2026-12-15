import '../models/user_profile.dart';
import '../network/api_client.dart';
import 'session.dart';
import 'token_storage.dart';

/// Tout ce qui touche à la connexion / l'inscription, branché sur le back :
///   POST /api/auth/register  ·  POST /api/auth/login  ·  GET /api/me
///
/// En cas d'erreur, les fonctions lèvent une `ApiException` dont le
/// `message` est directement affichable (les écrans le font déjà).
class AuthService {
  AuthService._();

  /// Crée un compte, puis connecte directement l'utilisateur.
  static Future<void> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) async {
    final json = await ApiClient.post(
      '/api/auth/register',
      auth: false, // pas encore de token à ce stade
      body: {
        'fullName': fullName,
        'username': username,
        'email': email,
        'password': password,
      },
    );
    await _startSession(json);
  }

  /// Connexion par email + mot de passe.
  static Future<void> logIn({
    required String email,
    required String password,
  }) async {
    try {
      final json = await ApiClient.post(
        '/api/auth/login',
        auth: false,
        body: {'email': email, 'password': password},
      );
      await _startSession(json);
    } on ApiException catch (e) {
      // Ici un 401 veut dire "mauvais identifiants", pas "session expirée".
      if (e.statusCode == 401) {
        throw const ApiException('Wrong email or password.', statusCode: 401);
      }
      rethrow;
    }
  }

  /// Au démarrage de l'appli : est-ce qu'on est déjà connecté ?
  /// Renvoie true si un token est stocké et accepté par le back.
  /// Ne lève jamais d'exception (c'est appelé par l'écran de démarrage).
  static Future<bool> restoreSession() async {
    final token = await TokenStorage.read();
    if (token == null) return false;

    try {
      await refreshProfile(handleUnauthorized: false);
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await TokenStorage.delete(); // token expiré : on repart de zéro
        return false;
      }
      // Pas de réseau / serveur en panne : on garde le token et on laisse
      // entrer dans l'appli ; le profil se rechargera plus tard.
      return true;
    } catch (_) {
      return true;
    }
  }

  /// Recharge le profil (nom, stats...) depuis GET /api/me.
  static Future<void> refreshProfile({bool handleUnauthorized = true}) async {
    final json = await ApiClient.get('/api/me',
        handleUnauthorized: handleUnauthorized);
    Session.user.value = UserProfile.fromJson(json);
  }

  /// Déconnexion : le token est un JWT sans état côté serveur, il suffit
  /// donc de l'effacer du téléphone.
  static Future<void> logOut() async {
    await TokenStorage.delete();
    Session.user.value = null;
  }

  // ---------------------------------------------------------------
  //  Pas encore disponibles côté back : on le dit clairement à
  //  l'utilisateur au lieu de faire semblant que ça a marché.
  // ---------------------------------------------------------------

  /// TODO: package `google_sign_in`, puis POST /api/auth/google
  static Future<void> signInWithGoogle() async {
    throw const ApiException('Google sign-in is not available yet.');
  }

  /// TODO: package `sign_in_with_apple`, puis POST /api/auth/apple
  static Future<void> signInWithApple() async {
    throw const ApiException('Apple sign-in is not available yet.');
  }

  /// TODO(backend): POST /api/auth/forgot-password  body : { email }
  static Future<void> forgotPassword({required String email}) async {
    throw const ApiException('Password reset is not available yet.');
  }

  static Future<void> _startSession(Map<String, dynamic> json) async {
    await TokenStorage.save(json['token'] as String);
    Session.user.value =
        UserProfile.fromJson(json['user'] as Map<String, dynamic>);
  }
}