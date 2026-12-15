import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// Logo complet de WildEx : l'icône ET le texte "WildeX" dans la même image
/// On ne règle que la HAUTEUR : la largeur se calcule toute seule pour garder les bonnes proportions
class WildexLogo extends StatelessWidget {
  const WildexLogo({super.key, this.height = 40});

  static const String logoAsset = 'assets/images/wildex_grand_logo.png';
  static const String logoDarkAsset = 'assets/images/wildex_grand_logo_dark.png';

  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Image.asset(
      isDark ? logoDarkAsset : logoAsset,
      height: height,
      fit: BoxFit.contain,
      // Lecteurs d'écran : "WildEx" au lieu de rien.
      semanticLabel: 'WildEx',
      // Si le fichier est introuvable (oubli dans assets/), on dessine un
      // logo de secours plutôt que d'afficher une erreur rouge.
      errorBuilder: (_, __, ___) => _fallback(context),
    );
  }

  /// Logo de secours dessiné en code : petite icône orange + texte "WildeX".
  Widget _fallback(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: height,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height * 0.26),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.yellow, AppColors.orange],
            ),
          ),
          child: Icon(Icons.pets, size: height * 0.55, color: AppColors.black),
        ),
        SizedBox(width: height * 0.25),
        Text.rich(
          TextSpan(
            style: GoogleFonts.poppins(
              fontSize: height * 0.65,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            children: const [
              TextSpan(text: 'Wilde'),
              TextSpan(text: 'X', style: TextStyle(color: AppColors.orange)),
            ],
          ),
        ),
      ],
    );
  }
}