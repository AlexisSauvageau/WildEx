import 'package:flutter/material.dart';

import '../../features/scan/species_detail_screen.dart';
import '../models/species.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'wild_image.dart';

/// Les 5 étoiles de niveau d'une carte (ex: 3 pleines + 2 vides)
class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.stars, this.size = 16});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < stars;
        return Icon(
          filled ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: filled ? AppColors.yellow : AppColors.softGray,
        );
      }),
    );
  }
}

/// La "carte à collectionner" : photo + nom + étoiles
/// `tilt` permet de l'incliner légèrement (en radians) pour l'effet "cartes posées en éventail"
class SpeciesCard extends StatelessWidget {
  const SpeciesCard({
    super.key,
    required this.species,
    this.tilt = 0,
    this.width,
    this.showPawBadge = false,
    this.onTap,
  });

  final Species species;
  final double tilt;
  final double? width; // null = prend la largeur que le parent lui donne
  final bool showPawBadge; // petite pastille jaune avec une patte
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Transform.rotate(
      angle: tilt,
      child: GestureDetector(
        // Par défaut, un tap ouvre la fiche détaillée de l'espèce.
        onTap: onTap ??
                () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => SpeciesDetailScreen(species: species))),
        child: Container(
          width: width,
          padding: const EdgeInsets.all(6),
          decoration: AppTheme.cardDecoration(context, radius: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    WildImage(asset: species.imageAsset, radius: 12),
                    if (showPawBadge)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                              color: AppColors.yellow, shape: BoxShape.circle),
                          child: const Icon(Icons.pets,
                              size: 14, color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                species.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              StarRating(stars: species.stars, size: 14),
              const SizedBox(height: 2),
            ],
          ),
        ),
      ),
    );
  }
}