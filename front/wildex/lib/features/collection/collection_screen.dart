import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/data/mock_data.dart';
import '../../core/models/species.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/hero_illustration.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/species_card.dart'; // pour StarRating
import '../../core/widgets/wild_image.dart';
import '../../core/widgets/wildex_logo.dart';
import '../scan/species_detail_screen.dart';

/// Les 3 filtres du haut : toutes les cartes / découvertes / à découvrir.
enum _Filter { all, discovered, undiscovered }

/// Onglet Collection. Il couvre les 4 variantes de la maquette :
///  - Default      : progression + grille des cartes
///  - Empty        : aucune carte découverte (0 / 120)
///  - Undiscovered : filtre "Undiscovered" (cartes verrouillées)
///  - Locked card  : tap sur une carte verrouillée -> bandeau du bas
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({
    super.key,
    required this.onScan,
    required this.onGoToTab,
  });

  final VoidCallback onScan; // ouvre l'appareil photo
  final ValueChanged<int> onGoToTab; // change d'onglet (1 = Explore)

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  _Filter _filter = _Filter.all;

  // Nombre de cartes verrouillées réellement dessinées (pour la démo).
  // TODO(backend): paginer (GET /api/me/collection?filter=...&page=...).
  static const int _lockedPreview = 12;

  // TODO(backend): GET /api/me/collection
  //   -> { total: 120, discoveredCount: 24, discovered: [...espèces...] }
  List<Species> get _discovered => MockData.collection;
  int get _total => MockData.collectionTotal;
  int get _discoveredCount =>
      _discovered.isEmpty ? 0 : MockData.collectionDiscovered;
  int get _remaining => _total - _discoveredCount;

  /// Bandeau "Species not discovered" qui monte du bas quand on touche
  /// une carte verrouillée.
  void _showLockedSheet() {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // La petite poignée grise en haut
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: theme.colorScheme.outline,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 18),
            const _LockedArt(),
            const SizedBox(height: 18),
            Text('Species not discovered', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              'Explore your surroundings and scan an animal to unlock a new card.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Start exploring',
              trailingArrow: true,
              onPressed: () {
                Navigator.of(sheetContext).pop(); // ferme le bandeau
                widget.onGoToTab(1); // va sur l'onglet Explore
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Quelles cartes afficher selon le filtre choisi ?
    final showEmpty = _discovered.isEmpty && _filter != _Filter.undiscovered;
    final discoveredShown = _filter == _Filter.undiscovered ? 0 : _discovered.length;
    final lockedShown =
    _filter == _Filter.discovered ? 0 : math.min(_remaining, _lockedPreview);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          // ---------- Tout le haut de la page ----------
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WildexLogo(height: 40),
                  const SizedBox(height: 16),

                  // Titre + bouton filtre
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Collection', style: theme.textTheme.headlineLarge),
                            Text('Your discoveries, gathered together',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      IconButton(
                        // TODO: ouvrir un panneau de filtres/tri
                        // (rareté, groupe d'animaux, date de découverte...).
                        onPressed: () {},
                        icon: const Icon(Icons.tune_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: theme.colorScheme.surface,
                          side: BorderSide(color: theme.colorScheme.outline),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _ProgressCard(discovered: _discoveredCount, total: _total),
                  const SizedBox(height: 16),

                  // Les 3 filtres, répartis sur toute la largeur
                  Row(
                    children: [
                      for (final f in _Filter.values) ...[
                        if (f != _Filter.all) const SizedBox(width: 8),
                        Expanded(
                          child: _FilterChip(
                            label: switch (f) {
                              _Filter.all => 'All cards',
                              _Filter.discovered => 'Discovered',
                              _Filter.undiscovered => 'Undiscovered',
                            },
                            selected: _filter == f,
                            onTap: () => setState(() => _filter = f),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Titre de la liste (absent dans la variante "Empty")
                  if (!showEmpty)
                    _filter == _Filter.undiscovered
                        ? SectionTitle('$_remaining cards remaining')
                        : SectionTitle('Your species',
                        trailingText: '$_discoveredCount cards'),
                  if (!showEmpty) const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // ---------- Variante "Empty" ----------
          if (showEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                child: Column(
                  children: [
                    const HeroIllustration(
                        asset: 'assets/images/collection_empty.png', height: 230),
                    const SizedBox(height: 12),
                    Text(
                      'Your collection is\nwaiting to grow.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.caveat(
                          fontSize: 34, fontWeight: FontWeight.w700, height: 1.05),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Scan your first animal to discover a new species.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'Start your first discovery',
                      trailingArrow: true,
                      onPressed: widget.onScan,
                    ),
                  ],
                ),
              ),
            )
          // ---------- Grille de cartes (3 colonnes) ----------
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  mainAxisExtent: 190, // hauteur fixe de chaque carte
                ),
                delegate: SliverChildBuilderDelegate(
                      (context, i) {
                    // D'abord les cartes découvertes, puis les verrouillées.
                    if (i < discoveredShown) {
                      return _DiscoveredCard(species: _discovered[i]);
                    }
                    return _LockedCard(onTap: _showLockedSheet);
                  },
                  childCount: discoveredShown + lockedShown,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Carte du haut : "Species discovered 24 / 120" + barre de progression.
class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.discovered, required this.total});

  final int discovered;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = total == 0 ? 0.0 : discovered / total;
    final percent = (ratio * 100).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.pets, size: 38, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Species discovered', style: theme.textTheme.labelLarge),
                    Text('$discovered / $total', style: theme.textTheme.headlineMedium),
                  ],
                ),
              ),
              // Petit décor "forêt" à droite
              Icon(Icons.forest_rounded,
                  size: 54, color: AppColors.leafGreen.withAlpha(170)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              color: theme.colorScheme.primary,
              backgroundColor: theme.colorScheme.outline,
            ),
          ),
          const SizedBox(height: 8),
          Text('$percent% of the collection completed',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

/// Pastille de filtre : orange si sélectionnée.
class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surface,
          borderRadius: BorderRadius.circular(22),
          boxShadow: selected ? null : AppTheme.softShadow,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Carte d'une espèce déjà découverte : photo, nom, étoiles, "Discovered".
class _DiscoveredCard extends StatelessWidget {
  const _DiscoveredCard({required this.species});

  final Species species;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => SpeciesDetailScreen(species: species))),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: AppTheme.cardDecoration(context, radius: 14),
        child: Column(
          children: [
            // La photo prend toute la place restante
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  WildImage(asset: species.imageAsset, radius: 10),
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                          color: AppColors.yellow, shape: BoxShape.circle),
                      child: const Icon(Icons.pets, size: 11, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(species.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            StarRating(stars: species.stars, size: 12),
            const SizedBox(height: 4),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 13, color: AppColors.leafGreen),
                SizedBox(width: 3),
                Text('Discovered', style: TextStyle(fontSize: 10)),
              ],
            ),
            const SizedBox(height: 2),
          ],
        ),
      ),
    );
  }
}

// Couleurs "sable" des cartes verrouillées.
const _sandTop = Color(0xFFF6E7CB);
const _sandBottom = Color(0xFFE4CBA2);
const _silhouette = Color(0xFF5A4636);

/// Carte verrouillée : silhouette + cadenas + "Undiscovered species".
/// TODO: afficher la vraie silhouette de l'espèce (image fournie par le back)
/// au lieu de l'icône de patte générique.
class _LockedCard extends StatelessWidget {
  const _LockedCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: AppTheme.cardDecoration(context, radius: 14),
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_sandTop, _sandBottom],
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(Icons.pets, size: 52, color: _silhouette.withAlpha(200)),
                    const _LockBadge(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text('Undiscovered\nspecies',
                textAlign: TextAlign.center,
                maxLines: 2,
                style: theme.textTheme.labelSmall
                    ?.copyWith(fontWeight: FontWeight.w600, height: 1.15)),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

/// Petit carré blanc avec un cadenas.
class _LockBadge extends StatelessWidget {
  const _LockBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(235),
        borderRadius: BorderRadius.circular(8),
        boxShadow: AppTheme.softShadow,
      ),
      child: const Icon(Icons.lock, size: 16, color: _silhouette),
    );
  }
}

/// Illustration du bandeau : une carte verrouillée entre deux cartes inclinées.
class _LockedArt extends StatelessWidget {
  const _LockedArt();

  Widget _card(Color color, double w, double h, {bool locked = false}) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: AppTheme.softShadow,
      ),
      child: locked
          ? Stack(alignment: Alignment.center, children: [
        Icon(Icons.pets, size: 54, color: _silhouette.withAlpha(200)),
        const _LockBadge(),
      ])
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: const Offset(-75, 8),
            child: Transform.rotate(
                angle: -0.18, child: _card(const Color(0xFFD7E6B5), 90, 120)),
          ),
          Transform.translate(
            offset: const Offset(75, 8),
            child: Transform.rotate(
                angle: 0.18, child: _card(const Color(0xFFBFDCCB), 90, 120)),
          ),
          _card(const Color(0xFFEBD7B5), 112, 142, locked: true),
        ],
      ),
    );
  }
}