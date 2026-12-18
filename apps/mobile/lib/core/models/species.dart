import 'package:flutter/material.dart';

/// Rareté d'une espèce. Chaque niveau a son libellé, son icône et ses couleurs
/// (jaune = Rare, vert = Common, bleu = Uncommon sur les maquettes)
enum Rarity { common, uncommon, rare }

extension RarityStyle on Rarity {
  String get label => switch (this) {
    Rarity.common => 'Common',
    Rarity.uncommon => 'Uncommon',
    Rarity.rare => 'Rare',
  };

  IconData get icon => switch (this) {
    Rarity.common => Icons.eco,
    Rarity.uncommon => Icons.diamond,
    Rarity.rare => Icons.star,
  };

  Color get background => switch (this) {
    Rarity.common => const Color(0xFFDDF0C8),
    Rarity.uncommon => const Color(0xFFD6ECFF),
    Rarity.rare => const Color(0xFFFFC533),
  };

  Color get foreground => const Color(0xFF111111);

  Color get iconColor => switch (this) {
    Rarity.common => const Color(0xFF3E7B1F),
    Rarity.uncommon => const Color(0xFF1565C0),
    Rarity.rare => const Color(0xFFF57C00),
  };
}

/// Une espèce animale (= une carte à collectionner)
///
/// TODO(backend): ces champs devront correspondre au JSON renvoyé par
/// Spring Boot (ex: GET /api/species/{id}). On ajoutera alors un
/// `factory Species.fromJson(Map<String, dynamic> json)`.
class Species {
  const Species({
    required this.id,
    required this.name,
    required this.latinName,
    required this.rarity,
    required this.group,
    required this.habitat,
    required this.description,
    this.imageAsset,
    this.stars = 3,
  });

  final String id;
  final String name; // nom commun, ex: "Red Fox"
  final String latinName; // nom scientifique, ex: "Vulpes vulpes"
  final Rarity rarity;
  final String group; // Mammal, Bird, Reptile...
  final String habitat;
  final String description;
  final String? imageAsset; // chemin local pour l'instant (URL plus tard)
  final int stars; // niveau de la carte, de 1 à 5
}

/// Une observation = "j'ai vu cet animal à tel endroit, à telle heure".
/// Sert à l'écran Explore (observations proches).
class Observation {
  const Observation({
    required this.species,
    required this.distanceKm,
    required this.seenAt,
  });

  final Species species;
  final double distanceKm;
  final String seenAt; // texte déjà formaté pour l'instant ("Today, 10:24")
}