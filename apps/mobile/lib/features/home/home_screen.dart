import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/data/mock_data.dart';
import '../../core/models/species.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/hero_illustration.dart';
import '../../core/widgets/rarity_chip.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/species_card.dart';
import '../../core/widgets/wild_image.dart';
import '../../core/widgets/wildex_logo.dart';
import '../scan/species_detail_screen.dart';

/// Écran d'accueil
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onGoToTab, required this.onScan});

  /// Permet de changer d'onglet depuis l'accueil ("View all", "Open Explore").
  final ValueChanged<int> onGoToTab;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grey = theme.colorScheme.onSurfaceVariant;

    return SafeArea(
      bottom: false,
      child: ListView(
        // Gros padding en bas pour que le contenu ne passe pas sous la barre de navigation
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
        children: [
          // ---------- En-tête : logo + cloche ----------
          Row(
            children: [
              const WildexLogo(height: 40),
              const Spacer(),
              IconButton(
                // TODO(backend): écran des notifications
                onPressed: () {},
                icon: const Icon(Icons.notifications_none_rounded, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Text('Ready to explore?', style: theme.textTheme.headlineLarge),
          const SizedBox(height: 4),
          Text('Discover the wildlife around you.',
              style: theme.textTheme.bodyLarge?.copyWith(color: grey)),
          const SizedBox(height: 16),
          const HeroIllustration(asset: 'assets/images/hero_home.png', height: 200),
          const SizedBox(height: 24),

          // ---------- Ma collection : 2 chiffres clés ----------
          SectionTitle('Your collection',
              actionLabel: 'View all', onAction: () => onGoToTab(2)),
          const SizedBox(height: 12),
          // TODO(backend): GET /api/me/stats -> { cardsCollected, speciesDiscovered }
          const Row(
            children: [
              Expanded(
                child: _StatCard(
                    icon: Icons.style_outlined,
                    value: MockData.cardsCollected,
                    label: 'Cards collected'),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                    icon: Icons.pets,
                    value: MockData.speciesDiscovered,
                    label: 'Species discovered'),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ---------- Dernière découverte ----------
          const SectionTitle('Latest discovery'),
          const SizedBox(height: 12),
          // TODO(backend): GET /api/me/observations?limit=1
          const _LatestDiscoveryCard(species: MockData.redFox),
          const SizedBox(height: 24),

          // ---------- Explorer les alentours ----------
          const SectionTitle('Explore your surroundings'),
          const SizedBox(height: 12),
          Container(
            decoration: AppTheme.cardDecoration(context, radius: 24),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                const HeroIllustration(
                    asset: 'assets/images/hero_explore.png', height: 170, radius: 0),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('Discover wildlife near you.',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        'Explore different habitats, spot new species and grow your collection.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(color: grey),
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: 'Open Explore',
                        trailingArrow: true,
                        onPressed: () => onGoToTab(1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ---------- Slogan ----------
          const HeroIllustration(
              asset: 'assets/images/hero_discovery.png', height: 170, radius: 0),
          /*Center(
            child: Text(
              'Every encounter is\na new discovery.',
              textAlign: TextAlign.center,
              // Police manuscrite uniquement pour les slogans (comme sur les maquettes).
              style: GoogleFonts.caveat(
                  fontSize: 30, fontWeight: FontWeight.w700, height: 1.1),
            ),
          ),*/
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(
                  child: SpeciesCard(
                      species: MockData.redFox, tilt: -0.08, showPawBadge: true)),
              SizedBox(width: 10),
              Expanded(child: SpeciesCard(species: MockData.barnOwl)),
              SizedBox(width: 10),
              Expanded(child: SpeciesCard(species: MockData.pondTurtle, tilt: 0.08)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Petite carte "24 Cards collected".
class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.value, required this.label});

  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.cardDecoration(context),
      child: Row(
        children: [
          Icon(icon, size: 32, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$value', style: theme.textTheme.headlineMedium),
                Text(label,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte "Latest discovery" : photo à gauche, infos à droite.
class _LatestDiscoveryCard extends StatelessWidget {
  const _LatestDiscoveryCard({required this.species});

  final Species species;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void openDetails() => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => SpeciesDetailScreen(species: species)));

    return GestureDetector(
      onTap: openDetails,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: AppTheme.cardDecoration(context),
        child: Row(
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: WildImage(asset: species.imageAsset, radius: 16),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(species.name, style: theme.textTheme.titleLarge),
                  Text(species.latinName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  RarityChip(species.rarity),
                  const SizedBox(height: 8),
                  Row(children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 14, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text('Discovered today', style: theme.textTheme.bodySmall),
                  ]),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: openDetails,
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                        Text('View card'),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded, size: 16),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}