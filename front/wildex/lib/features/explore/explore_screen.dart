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
import '../states/error_states.dart';

/// Écran Explore
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.onScan});

  final VoidCallback onScan;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  // Catégorie sélectionnée dans la barre de filtres (0 = "Nearby").
  int _category = 0;

  static const _categories = [
    (Icons.location_on_outlined, 'Nearby'),
    (Icons.pets, 'Mammals'),
    (Icons.flutter_dash, 'Birds'),
    (Icons.pest_control_rodent, 'Reptiles'),
    (Icons.pest_control, 'Insects'),
  ];

  // Habitats suggérés. TODO(backend): GET /api/habitats
  static const _habitats = [
    ('Forest', 'assets/images/habitat_forest.png'),
    ('Riverside', 'assets/images/habitat_river.png'),
    ('Meadow', 'assets/images/habitat_meadow.png'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
        children: [
          // ---------- En-tête ----------
          Row(
            children: [
              const WildexLogo(height: 40),
              const Spacer(),
              IconButton(
                // TODO: demander la permission de localisation (package geolocator)
                // et, si refusée, afficher LocationPermissionDeniedScreen.
                onPressed: () {},
                icon: const Icon(Icons.location_on_outlined, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ---------- Barre de recherche ----------
          TextField(
            // TODO(backend): GET /api/species/search?q=...
            decoration: InputDecoration(
              hintText: 'Search species or places',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: theme.colorScheme.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide(color: theme.colorScheme.outline),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide(color: theme.colorScheme.outline),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // ---------- Filtres par catégorie ----------
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_categories.length, (i) {
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: _CategoryChip(
                    icon: _categories[i].$1,
                    label: _categories[i].$2,
                    selected: _category == i,
                    onTap: () => setState(() => _category = i),
                    // TODO(backend): recharger la liste avec ?group=mammal etc.
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 22),

          // ---------- Carte "Explore around you" ----------
          const SectionTitle('Explore around you',
              subtitle: 'Find wildlife near your location.'),
          const SizedBox(height: 12),
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              const HeroIllustration(
                  asset: 'assets/images/hero_explore.png', height: 210),
              Padding(
                padding: const EdgeInsets.fromLTRB(60, 0, 60, 12),
                child: PrimaryButton(
                  label: 'Open map',
                  trailingArrow: true,
                  // TODO: écran carte (google_maps_flutter ou flutter_map)
                  onPressed: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ---------- Habitats suggérés ----------
          const SectionTitle('Suggested habitats'),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final h in _habitats)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _HabitatTile(label: h.$1, asset: h.$2),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),

          // ---------- Observations proches ----------
          const SectionTitle('Nearby observations',
              subtitle: 'Recently spotted wildlife close to you.'),
          const SizedBox(height: 12),
          // TODO(backend): GET /api/observations/nearby?lat=..&lng=..&radiusKm=10
          if (MockData.nearby.isEmpty)
          // État vide de la maquette : "No observations here yet"
            NoObservationsView(onScan: widget.onScan)
          else
            for (final o in MockData.nearby) ...[
              _ObservationTile(observation: o),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 14),

          // ---------- Espèces populaires ----------
          const SectionTitle('Popular species near you',
              subtitle: 'Often observed in your area.'),
          const SizedBox(height: 12),
          // TODO(backend): GET /api/species/popular?lat=..&lng=..
          Row(
            children: [
              for (final s in MockData.popular)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: SpeciesCard(species: s),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),

          // ---------- Bas de page : slogan + bouton + cartes ----------
          Center(
            child: Text(
              'Explore the wild\naround you.',
              textAlign: TextAlign.center,
              style: GoogleFonts.caveat(
                  fontSize: 30, fontWeight: FontWeight.w700, height: 1.1),
            ),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Find nearby species',
            trailingArrow: true,
            onPressed: () => setState(() => _category = 0),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                  child: SpeciesCard(
                      species: MockData.redFox, tilt: -0.08, showPawBadge: true)),
              const SizedBox(width: 10),
              Expanded(
                  child: SpeciesCard(species: MockData.barnOwl, showPawBadge: true)),
              const SizedBox(width: 10),
              Expanded(
                  child: SpeciesCard(
                      species: MockData.pondTurtle, tilt: 0.08, showPawBadge: true)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bouton de filtre (Nearby, Mammals...) : orange plein s'il est sélectionné.
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? Colors.white : scheme.onSurface;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 74,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.softShadow,
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? Colors.white : scheme.primary),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 12, color: fg, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

/// Vignette d'habitat (photo + nom dessous).
class _HabitatTile extends StatelessWidget {
  const _HabitatTile({required this.label, required this.asset});

  final String label;
  final String asset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: AppTheme.cardDecoration(context, radius: 14),
      child: Column(
        children: [
          AspectRatio(
              aspectRatio: 1.3, child: WildImage(asset: asset, radius: 10)),
          const SizedBox(height: 6),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Une ligne de la liste "Nearby observations".
class _ObservationTile extends StatelessWidget {
  const _ObservationTile({required this.observation});

  final Observation observation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = observation.species;
    final grey = theme.colorScheme.onSurfaceVariant;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => SpeciesDetailScreen(species: s))),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: AppTheme.cardDecoration(context, radius: 18),
        child: Row(
          children: [
            SizedBox(
                width: 84, height: 84, child: WildImage(asset: s.imageAsset, radius: 14)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name, style: theme.textTheme.titleMedium),
                  Text(s.latinName,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(fontStyle: FontStyle.italic, color: grey)),
                  const SizedBox(height: 6),
                  RarityChip(s.rarity),
                  const SizedBox(height: 6),
                  Row(children: [
                    Icon(Icons.location_on_outlined, size: 14, color: grey),
                    const SizedBox(width: 3),
                    Text('${observation.distanceKm} km',
                        style: theme.textTheme.bodySmall),
                    const SizedBox(width: 14),
                    Icon(Icons.schedule, size: 14, color: grey),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(observation.seenAt,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall),
                    ),
                  ]),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: grey),
          ],
        ),
      ),
    );
  }
}