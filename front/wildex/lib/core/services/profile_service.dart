/// Tout ce qui concerne le profil de l'utilisateur
/// Fonctions vides pour l'instant (voir auth_service.dart pour le principe).
class ProfileService {
  ProfileService._();

  /// Enregistre les modifications faites dans "Edit profile".
  /// TODO(backend): PUT /api/me
  ///   body : { fullName, username, bio }
  ///   + envoi de l'avatar si `avatarPath` n'est pas null
  ///     (multipart : POST /api/me/avatar).
  static Future<void> updateProfile({
    required String fullName,
    required String username,
    required String bio,
    String? avatarPath,
  }) async {
    // TODO(backend): à implémenter.
  }
}