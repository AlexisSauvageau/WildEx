/// Le profil de l'utilisateur connecté
///
/// TODO(backend): à remplir depuis GET /api/me
/// (+ `factory UserProfile.fromJson(...)` le moment venu).
class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.username,
    required this.bio,
    required this.speciesCount,
    required this.observationsCount,
    required this.daysActive,
    this.avatarAsset,
  });

  final String fullName;
  final String username; // sans le "@"
  final String bio;
  final String? avatarAsset;

  // Statistiques "Your activity"
  final int speciesCount;
  final int observationsCount;
  final int daysActive;
}