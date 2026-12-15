/// Tout ce qui touche à la connexion / l'inscription.
/// Les fonctions sont VIDES pour l'instant : elles ne font rien et ne
/// plantent pas, donc l'appli reste utilisable pendant le développement
/// (les écrans passent à la suite comme si ça avait marché).
/// Quand le back Spring Boot sera prêt, il suffira de remplir ces corps de
/// fonctions : les écrans n'auront pas à changer.
/// Convention : en cas d'erreur (mauvais mot de passe, pas de réseau...),
/// la fonction doit LEVER une exception ; les écrans l'attrapent déjà
/// et affichent un message
class AuthService {
  AuthService._();

  /// Crée un compte.
  /// TODO(backend): POST /api/auth/register
  ///   body : { fullName, username, email, password }
  ///   réponse : { token, user } -> stocker le token de façon sécurisée
  ///   (ex: flutter_secure_storage).
  static Future<void> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) async {
    // TODO(backend): à implémenter.
  }

  /// Connexion par email + mot de passe.
  /// TODO(backend): POST /api/auth/login  body : { email, password }
  ///   -> récupérer le token JWT et le stocker. Sur erreur 401 : lever une exception.
  static Future<void> logIn({
    required String email,
    required String password,
  }) async {
    // TODO(backend): à implémenter.
  }

  /// Connexion avec Google.
  /// TODO: package `google_sign_in`, puis envoyer le token à
  ///   POST /api/auth/google
  static Future<void> signInWithGoogle() async {
    // TODO: à implémenter.
  }

  /// Connexion avec Apple.
  /// TODO: package `sign_in_with_apple`, puis envoyer le token à
  ///   POST /api/auth/apple
  static Future<void> signInWithApple() async {
    // TODO: à implémenter.
  }

  /// "Forgot password?" : demande un email de réinitialisation.
  /// TODO(backend): POST /api/auth/forgot-password  body : { email }
  static Future<void> forgotPassword({required String email}) async {
    // TODO(backend): à implémenter.
  }

  /// Déconnexion : supprimer le token stocké sur le téléphone
  /// (+ éventuellement POST /api/auth/logout).
  static Future<void> logOut() async {
    // TODO(backend): à implémenter.
  }
}