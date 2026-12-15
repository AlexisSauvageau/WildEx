import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Une carte blanche arrondie qui regroupe plusieurs lignes (SettingsTile), séparées par un trait. Utilisée dans Profile et Settings
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;
    return Container(
      decoration: AppTheme.cardDecoration(context, radius: 18),
      // ClipRRect + Material : pour que l'effet "ripple" au toucher reste bien dans les coins arrondis
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(height: 1, indent: 52, endIndent: 16, color: outline),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Une ligne : icône + libellé + (texte à droite) + chevron ">".
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.label,
    this.trailingText,
    this.onTap,
    this.color,
    this.showChevron = true,
  });

  final IconData icon;
  final String label;
  final String? trailingText; // ex: "English", "Version 1.0.0"
  final VoidCallback? onTap;
  final Color? color; // pour la ligne rouge "Log out"
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textColor = color ?? scheme.onSurface;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: textColor),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: textColor)),
            ),
            if (trailingText != null)
              Text(trailingText!,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant)),
            if (showChevron) ...[
              const SizedBox(width: 6),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ],
        ),
      ),
    );
  }
}