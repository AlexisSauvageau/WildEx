import 'package:flutter/material.dart';

import '../../core/widgets/hero_illustration.dart';
import '../../core/widgets/wildex_logo.dart';
import '../../routes.dart';

/// Écran de démarrage : logo au centre, paysage en bas. Il reste 2 secondes puis passe à l'onboarding
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _goNext();
  }

  Future<void> _goNext() async {
    await Future.delayed(const Duration(seconds: 2));
    // "mounted" = l'écran est toujours affiché. Si l'utilisateur a quitté
    // l'appli entre-temps, on ne fait rien (sinon ça plante).
    if (!mounted) return;

    // TODO(backend): vérifier si un token de connexion est stocké sur le
    // téléphone (ex: flutter_secure_storage) et qu'il est encore valide
    // (GET /api/auth/me). Si oui -> aller directement sur Routes.home.
    Navigator.of(context).pushReplacementNamed(Routes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Column(
        children: [
          // Le haut : logo + nom, centrés dans l'espace disponible
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Le logo complet (icône + "WildeX"), en grand
                  const WildexLogo(height: 84),
                  const SizedBox(height: 12),
                  Text(
                    'WILDLIFE COLLECTION',
                    style: theme.textTheme.labelLarge?.copyWith(
                        letterSpacing: 1.5,
                        color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          // Le bas : l'illustration (renard dans la forêt)
          const HeroIllustration(
              asset: 'assets/images/splash_forest.png', height: 280, radius: 0),
        ],
      ),
    );
  }
}