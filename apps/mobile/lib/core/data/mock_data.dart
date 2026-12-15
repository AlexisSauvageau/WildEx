import '../models/species.dart';
import '../models/user_profile.dart';

/// Fausses données pour que l'appli soit visible AVANT que le back existe.
///
/// TODO(backend): quand l'API Spring Boot sera prête, on supprimera ce
/// fichier et on le remplacera par des appels réseau (dans un "repository").
class MockData {
  MockData._();

  static const redFox = Species(
    id: 'red-fox',
    name: 'Red Fox',
    latinName: 'Vulpes vulpes',
    rarity: Rarity.rare,
    group: 'Mammal',
    habitat: 'Forest · Meadow',
    stars: 3,
    imageAsset: 'assets/images/red_fox.png',
    description:
    'A slender, agile predator with a bushy tail. Mostly active at dusk and dawn, it adapts to forests, fields and even towns.',
  );

  static const barnOwl = Species(
    id: 'barn-owl',
    name: 'Barn Owl',
    latinName: 'Tyto alba',
    rarity: Rarity.common,
    group: 'Bird',
    habitat: 'Farmland · Barns',
    stars: 3,
    imageAsset: 'assets/images/barn_owl.png',
    description:
    'A pale, heart-shaped-faced owl that hunts silently at night over open fields.',
  );

  static const pondTurtle = Species(
    id: 'pond-turtle',
    name: 'Pond Turtle',
    latinName: 'Emys orbicularis',
    rarity: Rarity.uncommon,
    group: 'Reptile',
    habitat: 'Ponds · Wetlands',
    stars: 3,
    imageAsset: 'assets/images/pond_turtle.png',
    description:
    'A shy freshwater turtle that loves to bask on logs in the sun.',
  );

  static const robin = Species(
    id: 'squirrel',
    name: 'Squirrel',
    latinName: 'Erithacus rubecula',
    rarity: Rarity.common,
    group: 'Bird',
    habitat: 'Forest · Urban',
    stars: 3,
    imageAsset: 'assets/images/squirrel.png',
    description:
    'A small, familiar bird with a bright orange-red breast, found in gardens, parks and forests.',
  );

  static const redDeer = Species(
    id: 'red-deer',
    name: 'Red Deer',
    latinName: 'Cervus elaphus',
    rarity: Rarity.common,
    group: 'Mammal',
    habitat: 'Forest · Mountain',
    stars: 3,
    imageAsset: 'assets/images/red_deer.png',
    description: 'One of the largest land mammals of Europe. Males carry impressive antlers.',
  );

  static const kingfisher = Species(
    id: 'common-kingfisher',
    name: 'Common Kingfisher',
    latinName: 'Alcedo atthis',
    rarity: Rarity.uncommon,
    group: 'Bird',
    habitat: 'Riverside',
    stars: 4,
    imageAsset: 'assets/images/kingfisher.png',
    description: 'A tiny, dazzling blue bird that dives to catch small fish.',
  );

  static const hedgehog = Species(
    id: 'european-hedgehog',
    name: 'European Hedgehog',
    latinName: 'Erinaceus europaeus',
    rarity: Rarity.common,
    group: 'Mammal',
    habitat: 'Gardens · Hedgerows',
    stars: 4,
    imageAsset: 'assets/images/hedgehog.png',
    description: 'A spiny night-time insect hunter that rolls into a ball when scared.',
  );

  /// Cartes que l'utilisateur possède déjà.
  static const collection = [
    redFox, barnOwl, pondTurtle, robin, redDeer, kingfisher, hedgehog,
  ];

  /// Observations proches (écran Explore).
  /// Mets une liste vide pour voir l'état "No observations here yet".
  static const nearby = [
    Observation(species: redFox, distanceKm: 0.8, seenAt: 'Today, 10:24'),
    Observation(species: barnOwl, distanceKm: 1.6, seenAt: 'Today, 08:47'),
    Observation(species: pondTurtle, distanceKm: 2.1, seenAt: 'Yesterday, 17:32'),
  ];

  /// Espèces populaires autour de l'utilisateur.
  static const popular = [redDeer, kingfisher, hedgehog];

  // Écran Collection : "24 / 120" espèces découvertes.
  // (Mets `collection = []` plus haut pour voir l'état vide.)
  static const collectionTotal = 120;
  static const collectionDiscovered = 24;

  /// Profil de l'utilisateur. TODO(backend): GET /api/me
  static const profile = UserProfile(
    fullName: 'Alex Martin',
    username: 'alex_explores',
    bio: 'Nature enthusiast 🌿',
    avatarAsset: 'assets/images/avatar_default.png',
    speciesCount: 24,
    observationsCount: 68,
    daysActive: 12,
  );

  // Chiffres affichés sur l'accueil.
  static const cardsCollected = 24;
  static const speciesDiscovered = 18;
}