import 'package:flutter/material.dart';

import '../../core/models/species.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/rarity_chip.dart';
import '../../core/widgets/wild_image.dart';

/// La fiche complète d'une espèce
class SpeciesDetailScreen extends StatefulWidget {
  const SpeciesDetailScreen({super.key, required this.species});

  final Species species;

  @override
  State<SpeciesDetailScreen> createState() => _SpeciesDetailScreenState();
}

class _SpeciesDetailScreenState extends State<SpeciesDetailScreen> {
  bool _favorite = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grey = theme.colorScheme.onSurfaceVariant;
    final s = widget.species;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ---------- Grande photo avec boutons par-dessus ----------
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(28)),
                child: SizedBox(
                  height: 320,
                  width: double.infinity,
                  child: WildImage(asset: s.imageAsset, radius: 0),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _CircleButton(
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      _CircleButton(
                        icon: _favorite ? Icons.favorite : Icons.favorite_border,
                        color: _favorite ? theme.colorScheme.primary : null,
                        // TODO(backend): PUT /api/me/favorites/{speciesId}
                        onTap: () => setState(() => _favorite = !_favorite),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ---------- Infos ----------
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(s.name, style: theme.textTheme.headlineMedium)),
                    RarityChip(s.rarity),
                  ],
                ),
                Text(s.latinName,
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(fontStyle: FontStyle.italic, color: grey)),
                const SizedBox(height: 14),
                Text(s.description,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
                const SizedBox(height: 18),

                // Deux petites tuiles : groupe + habitat
                Row(
                  children: [
                    Expanded(
                        child: _InfoTile(
                            icon: Icons.pets, label: 'Animal group', value: s.group)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _InfoTile(
                            icon: Icons.park_outlined,
                            label: 'Habitat',
                            value: s.habitat)),
                  ],
                ),
                const SizedBox(height: 24),

                // ---------- Mes observations ----------
                Row(
                  children: [
                    Expanded(
                        child: Text('Your observations',
                            style: theme.textTheme.titleMedium)),
                    // TODO(backend): GET /api/me/observations?speciesId=...
                    Text('7 total',
                        style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: AppTheme.cardDecoration(context, radius: 16),
                  child: Row(
                    children: [
                      SizedBox(
                          width: 56,
                          height: 56,
                          child: WildImage(asset: s.imageAsset, radius: 12)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Latest observation',
                                style: theme.textTheme.labelLarge
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Row(children: [
                              Icon(Icons.location_on,
                                  size: 14, color: theme.colorScheme.primary),
                              const SizedBox(width: 4),
                              Text('Lyon', style: theme.textTheme.bodySmall),
                            ]),
                            Row(children: [
                              Icon(Icons.calendar_today_outlined, size: 12, color: grey),
                              const SizedBox(width: 4),
                              Text('20 Nov 2026', style: theme.textTheme.bodySmall),
                            ]),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: grey),
                    ],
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

/// Bouton rond blanc posé sur la photo.
class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap, this.color});

  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 42,
        height: 42,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Icon(icon, color: color ?? Colors.black87, size: 22),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.cardDecoration(context, radius: 16),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}