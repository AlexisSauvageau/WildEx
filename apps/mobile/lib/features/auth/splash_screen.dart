import 'package:flutter/material.dart';

import '../../core/widgets/hero_illustration.dart';
import '../../core/widgets/wildex_logo.dart';
import '../../core/services/auth_service.dart';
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
    // On vérifie la session PENDANT les 2 secondes d'affichage du logo
    final restoring = AuthService.restoreSession();
    await Future.delayed(const Duration(seconds: 2));
    final loggedIn = await restoring; // true = token valide trouvé

    // "mounted" = l'écran est toujours affiché. Si l'utilisateur a quitté l'appli entre-temps, on ne fait rien
    if (!mounted) return;

    // Déjà connecté -> accueil ; sinon -> présentation
    Navigator.of(context)
        .pushReplacementNamed(loggedIn ? Routes.home : Routes.onboarding);
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Image de fond : occupe tout l'écran
          Image.asset(
            'assets/images/splash_forest.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),

          // Logo et nom de l'application par-dessus l'image
          Align(
            alignment: const Alignment(0, -0.75),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const WildexLogo(height: 110),
                const SizedBox(height: 12),

                Text(
                  'WILDLIFE COLLECTION',
                  style: theme.textTheme.labelLarge?.copyWith(
                    letterSpacing: 1.5,
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}