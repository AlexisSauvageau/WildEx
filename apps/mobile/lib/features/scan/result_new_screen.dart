import 'package:flutter/material.dart';

import '../../core/services/identification_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/rarity_chip.dart';
import '../../core/widgets/wild_image.dart';
import 'species_detail_screen.dart';

/// "New species discovered !"
class ResultNewScreen extends StatefulWidget {
  const ResultNewScreen({super.key, required this.result, required this.imagePath});

  final IdentificationResult result;
  final String imagePath; // la photo prise par l'utilisateur

  @override
  State<ResultNewScreen> createState() => _ResultNewScreenState();
}

class _ResultNewScreenState extends State<ResultNewScreen> {
  bool _saving = false;

  Future<void> _addToCollection() async {
    setState(() => _saving = true);

    // TODO(backend): enregistrer la découverte :
    //   POST /api/collection   (multipart : photo + speciesId + lat/lng + date)
    //   -> le back crée la carte et renvoie la carte créée.
    await Future.delayed(const Duration(milliseconds: 700)); // simulation

    if (!mounted) return;

    // On récupère le "messager" AVANT de quitter l'écran, pour afficher le message de confirmation sur l'écran d'accueil
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).popUntil((route) => route.isFirst); // retour à l'accueil
    messenger.showSnackBar(
        const SnackBar(content: Text('Added to your collection!')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final species = widget.result.species;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          child: Column(
            children: [
              Text('New species discovered !',
                  style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
              const SizedBox(height: 20),

              // La carte, légèrement penchée, avec le badge NEW
              Expanded(
                child: Center(
                  child: Transform.rotate(
                    angle: -0.03,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: AppTheme.cardDecoration(context, radius: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AspectRatio(
                            aspectRatio: 1.1,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                WildImage(filePath: widget.imagePath, radius: 18),
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF3E9B2F),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text('NEW',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(species.name, style: theme.textTheme.headlineMedium),
                          Text(species.latinName,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  fontStyle: FontStyle.italic,
                                  color: theme.colorScheme.onSurfaceVariant)),
                          const SizedBox(height: 8),
                          RarityChip(species.rarity),
                          const SizedBox(height: 6),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),
              PrimaryButton(
                label: _saving ? 'Saving...' : 'Add to my collection',
                onPressed: _saving ? null : _addToCollection,
              ),
              const SizedBox(height: 12),
              SecondaryButton(
                label: 'View species details',
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => SpeciesDetailScreen(species: species))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}