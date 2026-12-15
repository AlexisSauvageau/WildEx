import 'package:flutter/material.dart';

import '../../core/data/mock_data.dart';
import '../../core/services/identification_service.dart';
import 'error_states.dart';

/// Écran de DEBUG (accessible depuis Profile) :
///  1) choisir le scénario simulé du scan (nouvelle espèce, erreur...)
///  2) ouvrir directement chaque écran d'erreur / état vide pour le regarder.
/// À supprimer (ou cacher derrière un flag) avant la mise en production.
class StatesGalleryScreen extends StatefulWidget {
  const StatesGalleryScreen({super.key});

  @override
  State<StatesGalleryScreen> createState() => _StatesGalleryScreenState();
}

class _StatesGalleryScreenState extends State<StatesGalleryScreen> {
  void _open(Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  // Pour les états "inline", on les met dans un Scaffold le temps de les voir.
  Widget _wrap(Widget child) => Scaffold(
      appBar: AppBar(), body: Center(child: SingleChildScrollView(child: child)));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Debug : états')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Résultat simulé du prochain scan', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          // Menu déroulant qui change le scénario du faux service d'identification
          /*DropdownButton<DemoScenario>(
            isExpanded: true,
            value: IdentificationService.demoScenario,
            items: [
              for (final s in DemoScenario.values)
                DropdownMenuItem(value: s, child: Text(s.name)),
            ],
            onChanged: (v) {
              if (v == null) return;
              setState(() => IdentificationService.demoScenario = v);
            },
          ),*/
          const Divider(height: 32),
          Text('Écrans d\'erreur / vides', style: theme.textTheme.titleMedium),
          ListTile(
            title: const Text('Empty collection'),
            onTap: () => _open(_wrap(EmptyCollectionView(onScan: () {}))),
          ),
          ListTile(
            title: const Text('No observations (Explore)'),
            onTap: () => _open(_wrap(NoObservationsView(onScan: () {}))),
          ),
          ListTile(
            title: const Text('No internet connection'),
            onTap: () => _open(OfflineScreen(onRetry: () {})),
          ),
          ListTile(
            title: const Text('Camera permission denied'),
            onTap: () => _open(const CameraPermissionDeniedScreen()),
          ),
          ListTile(
            title: const Text('Location permission denied'),
            onTap: () => _open(const LocationPermissionDeniedScreen()),
          ),
          ListTile(
            title: const Text('Identification failed'),
            onTap: () => _open(const IdentificationFailedScreen()),
          ),
          ListTile(
            title: const Text('Low confidence result'),
            onTap: () => _open(const LowConfidenceScreen(
              result: IdentificationResult(
                  species: MockData.robin,
                  confidence: 0.74,
                  alreadyInCollection: false,
                  observationsCount: 0),
            )),
          ),
        ],
      ),
    );
  }
}