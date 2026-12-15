import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'app_button.dart';

/// Modèle générique pour tous les écrans "vides" et "erreurs" de la maquette :
/// une grosse icône, un titre, un message et jusqu'à deux boutons
/// Ce widget n'a pas de scroll : c'est l'écran qui l'utilise qui décide (error_states.dart)
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.badgeIcon,
    this.badgeColor = AppColors.danger,
    this.extra,
    this.primaryLabel,
    this.primaryIcon,
    this.onPrimary,
    this.secondaryLabel,
    this.secondaryIcon,
    this.onSecondary,
  });

  final IconData icon; // grosse icône centrale
  final IconData? badgeIcon; // petite pastille (croix rouge, "?"...)
  final Color badgeColor;
  final String title;
  final String message;
  final Widget? extra; // widget bonus entre le message et les boutons
  final String? primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final IconData? secondaryIcon;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Cercle orange très pâle + icône + pastille d'état
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 60, color: theme.colorScheme.primary),
              ),
              if (badgeIcon != null)
                Positioned(
                  right: 0,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration:
                    BoxDecoration(color: badgeColor, shape: BoxShape.circle),
                    child: Icon(badgeIcon, size: 18, color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant, height: 1.4),
          ),
          if (extra != null) ...[const SizedBox(height: 14), extra!],
          const SizedBox(height: 28),
          if (primaryLabel != null)
            PrimaryButton(
                label: primaryLabel!, icon: primaryIcon, onPressed: onPrimary),
          if (secondaryLabel != null) ...[
            const SizedBox(height: 12),
            SecondaryButton(
                label: secondaryLabel!, icon: secondaryIcon, onPressed: onSecondary),
          ],
        ],
      ),
    );
  }
}