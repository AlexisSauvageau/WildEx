/// Le profil de l'utilisateur connecté
/// Correspond au JSON `Profile` renvoyé par le back (GET /api/me et la réponse de login / register)
class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.username,
    required this.bio,
    required this.speciesCount,
    required this.observationsCount,
    required this.daysActive,
    this.avatarAsset,
    this.avatarUrl,
  });

  final String fullName;
  final String username; // sans le "@"
  final String bio;
  final String? avatarAsset; // image locale (utilisée par les fausses données)
  final String? avatarUrl; // image envoyée par le back (peut être null)

  // Statistiques "Your activity"
  final int speciesCount;
  final int observationsCount;
  final int daysActive;

  /// Construit un profil à partir du JSON du back
  /// Les `?? ...` évitent un plantage si un champ est absent ou null
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['fullName'] as String? ?? '',
      username: json['username'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      speciesCount: (json['speciesCount'] as num?)?.toInt() ?? 0,
      observationsCount: (json['observationsCount'] as num?)?.toInt() ?? 0,
      daysActive: (json['daysActive'] as num?)?.toInt() ?? 0,
    );
  }
}