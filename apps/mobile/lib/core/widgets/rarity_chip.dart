import 'package:flutter/material.dart';

import '../models/species.dart';

/// Petite pastille icône + "Rare" / "Common" / "Uncommon"
class RarityChip extends StatelessWidget {
  const RarityChip(this.rarity, {super.key});

  final Rarity rarity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: rarity.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(rarity.icon, size: 14, color: rarity.iconColor),
          const SizedBox(width: 4),
          Text(
            rarity.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: rarity.foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}