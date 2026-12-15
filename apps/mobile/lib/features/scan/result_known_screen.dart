import 'package:flutter/material.dart';

import '../../core/services/identification_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/wild_image.dart';
import 'species_detail_screen.dart';

/// "Species already in your collection" (espèce déjà découverte). On ajoute simplement une observation de plus.
class ResultKnownScreen extends StatelessWidget {
  const ResultKnownScreen({super.key, required this.result, required this.imagePath});

  final IdentificationResult result;
  final String imagePath;

  // Objectif d'observations pour "compléter" la carte (valeur de la maquette).
  static const int _goal = 10;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final species = result.species;
    final count = result.observationsCount;

    // TODO(backend): l'observation est enregistrée via
    //   POST /api/observations  (speciesId, photo, position)
    // et le back renvoie le nouveau total (observationsCount).

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            children: [
              Text('Species already\nin your collection',
                  textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 20),
              SizedBox(
                height: 180,
                width: 180,
                child: WildImage(filePath: imagePath, radius: 24),
              ),
              const SizedBox(height: 16),
              Text(species.name, style: theme.textTheme.titleLarge),
              Text(species.latinName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 18),

              // Pastille verte "Observation added !"
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.leafGreen.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: AppColors.leafGreen, size: 20),
                    SizedBox(width: 8),
                    Text('Observation added !',
                        style: TextStyle(
                            color: AppColors.leafGreen, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Text('$count / $_goal observations', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (count / _goal).clamp(0.0, 1.0),
                  minHeight: 10,
                  color: theme.colorScheme.primary,
                  backgroundColor: theme.colorScheme.outline,
                ),
              ),

              const Spacer(),
              PrimaryButton(
                label: 'View species card',
                // On ferme le parcours de scan et on revient à l'accueil
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => SpeciesDetailScreen(species: species))),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                child: const Text('Back to home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}