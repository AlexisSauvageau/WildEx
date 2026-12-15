import 'package:flutter/material.dart';

/// Titre de section avec la petite barre orange verticale à gauche,
/// un sous-titre facultatif et un lien d'action facultatif ("View all →")
class SectionTitle extends StatelessWidget {
  const SectionTitle(
      this.title, {
        super.key,
        this.subtitle,
        this.actionLabel,
        this.onAction,
        this.trailingText,
      });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? trailingText; // petit texte gris à droite, ex: "24 cards"

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // La fameuse barre orange
        Container(
          width: 5,
          height: subtitle == null ? 26 : 42,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleLarge),
              if (subtitle != null)
                Text(subtitle!,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
        if (trailingText != null)
          Text(trailingText!,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            child: Row(children: [
              Text(actionLabel!),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_rounded, size: 16),
            ]),
          ),
      ],
    );
  }
}