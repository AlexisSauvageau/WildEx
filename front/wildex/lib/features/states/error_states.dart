import 'package:flutter/material.dart';

import '../../core/services/identification_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/state_view.dart';
import '../scan/species_detail_screen.dart';

// =====================================================================
//  Tous les écrans "vides" et "erreurs" de l'application.
//  Ils utilisent tous le même modèle (StateView) : seuls les textes et
//  les icônes changent.
// =====================================================================

/// Habille un StateView pour en faire un écran complet (centré + scrollable
/// pour ne pas déborder sur les petits téléphones).
class _FullScreen extends StatelessWidget {
  const _FullScreen({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(child: Center(child: SingleChildScrollView(child: child))),
    );
  }
}

/// Affiche quelques conseils pour une meilleure photo (bouton "See tips")
void showPhotoTips(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Tips for a better photo'),
      content: const Text(
        '• Get as close as safely possible\n'
            '• Keep the animal centered and in focus\n'
            '• Use natural light, avoid backlight\n'
            '• Stay still for a second before shooting',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Got it')),
      ],
    ),
  );
}

// ---------------------------------------------------------------------
//  États "vides" (affichés DANS un écran existant, pas en plein écran)
// ---------------------------------------------------------------------

/// Collection vide : "Your collection is empty".
class EmptyCollectionView extends StatelessWidget {
  const EmptyCollectionView({super.key, required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return StateView(
      icon: Icons.collections_bookmark_outlined,
      title: 'Your collection is empty',
      message: 'Scan your first animal to discover a new species.',
      primaryLabel: 'Scan now',
      primaryIcon: Icons.photo_camera_outlined,
      onPrimary: onScan,
    );
  }
}

/// Explore sans observation : "No observations here yet".
class NoObservationsView extends StatelessWidget {
  const NoObservationsView({super.key, required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return StateView(
      icon: Icons.map_outlined,
      badgeIcon: Icons.location_on,
      badgeColor: AppColors.leafGreen,
      title: 'No observations here yet',
      message: 'Be the first to explore this area and share a discovery !',
      primaryLabel: 'Scan an animal',
      primaryIcon: Icons.photo_camera_outlined,
      onPrimary: onScan,
    );
  }
}

// ---------------------------------------------------------------------
//  Écrans d'erreur plein écran
// ---------------------------------------------------------------------

/// Pas d'internet
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _FullScreen(
      child: StateView(
        icon: Icons.wifi_off_rounded,
        badgeIcon: Icons.close,
        title: "You're offline",
        message: 'Check your internet connection and try again.',
        primaryLabel: 'Retry',
        primaryIcon: Icons.refresh,
        onPrimary: onRetry,
      ),
    );
  }
}

/// Permission caméra refusée
class CameraPermissionDeniedScreen extends StatelessWidget {
  const CameraPermissionDeniedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _FullScreen(
      child: StateView(
        icon: Icons.photo_camera_outlined,
        badgeIcon: Icons.close,
        title: 'Camera access needed',
        message: 'Allow camera access to take photos and identify animals.',
        primaryLabel: 'Allow access',
        // TODO: package `permission_handler` -> openAppSettings() pour ouvrir
        // les réglages du téléphone, ou Permission.camera.request().
        onPrimary: () {},
        secondaryLabel: 'How to enable it ?',
        secondaryIcon: Icons.info_outline,
        // TODO: afficher un petit tuto "Réglages > WildEx > Appareil photo".
        onSecondary: () {},
      ),
    );
  }
}

/// Permission de localisation refusée (facultative)
class LocationPermissionDeniedScreen extends StatelessWidget {
  const LocationPermissionDeniedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _FullScreen(
      child: StateView(
        icon: Icons.location_on_outlined,
        badgeIcon: Icons.close,
        title: 'Location access (optional)',
        message: 'Allow location access to save the exact location of your observations.',
        primaryLabel: 'Allow access',
        // TODO: package `geolocator` -> Geolocator.requestPermission()
        onPrimary: () {},
        secondaryLabel: 'Continue without location',
        secondaryIcon: Icons.info_outline,
        onSecondary: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}

/// L'IA n'a rien reconnu
class IdentificationFailedScreen extends StatelessWidget {
  const IdentificationFailedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _FullScreen(
      child: StateView(
        icon: Icons.search_rounded,
        badgeIcon: Icons.question_mark,
        badgeColor: AppColors.orange,
        title: "We couldn't identify the animal",
        message: 'The photo may be unclear or the animal may not be in our database.',
        primaryLabel: 'Try another photo',
        // pop() ramène à l'écran caméra (les écrans intermédiaires ont été remplacés).
        onPrimary: () => Navigator.of(context).maybePop(),
        secondaryLabel: 'See tips for a better photo',
        secondaryIcon: Icons.info_outline,
        onSecondary: () => showPhotoTips(context),
      ),
    );
  }
}

/// L'IA a une suggestion mais n'est pas sûre (confiance < 80 %)
class LowConfidenceScreen extends StatelessWidget {
  const LowConfidenceScreen({super.key, required this.result});

  final IdentificationResult result;

  @override
  Widget build(BuildContext context) {
    final percent = (result.confidence * 100).round();
    return _FullScreen(
      child: StateView(
        icon: Icons.flutter_dash,
        badgeIcon: Icons.question_mark,
        badgeColor: AppColors.orange,
        title: 'Uncertain identification',
        message:
        "We think it might be a ${result.species.name}, but we're not 100% sure.",
        // Petite pastille jaune "74% confidence"
        extra: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.yellow.withAlpha(70),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text('$percent% confidence',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
        ),
        primaryLabel: 'View suggestion',
        onPrimary: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => SpeciesDetailScreen(species: result.species))),
        secondaryLabel: 'Try another photo',
        onSecondary: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}