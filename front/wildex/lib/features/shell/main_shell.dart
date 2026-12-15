import 'package:flutter/material.dart';

import '../collection/collection_screen.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import '../scan/scan_screen.dart';

/// La barre de navigation du bas + l'écran correspondant à l'onglet choisi
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0; // 0 Home, 1 Explore, 2 Collection, 3 Profile

  void _goTo(int index) => setState(() => _index = index);

  // Ouvre le parcours de scan par-dessus tout le reste (plein écran).
  void _openScan() => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => const ScanScreen()));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      // IndexedStack garde tous les onglets "en vie" : quand on revient sur
      // Explore, la position du scroll est conservée.
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onGoToTab: _goTo, onScan: _openScan),
          ExploreScreen(onScan: _openScan),
          CollectionScreen(onGoToTab: _goTo, onScan: _openScan),
          const ProfileScreen(),
        ],
      ),

      // Le gros bouton orange "appareil photo", posé au milieu de la barre.
      floatingActionButton: FloatingActionButton(
        onPressed: _openScan,
        backgroundColor: scheme.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.photo_camera_outlined, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const CircularNotchedRectangle(), // le "creux" pour le bouton photo
        notchMargin: 8,
        padding: EdgeInsets.zero,
        child: Row(
          children: [
            _NavItem(icon: Icons.home_rounded, label: 'Home',
                selected: _index == 0, onTap: () => _goTo(0)),
            _NavItem(icon: Icons.explore_outlined, label: 'Explore',
                selected: _index == 1, onTap: () => _goTo(1)),
            const SizedBox(width: 72), // place libre sous le bouton photo
            _NavItem(icon: Icons.style_outlined, label: 'Collection',
                selected: _index == 2, onTap: () => _goTo(2)),
            _NavItem(icon: Icons.person_outline, label: 'Profile',
                selected: _index == 3, onTap: () => _goTo(3)),
          ],
        ),
      ),
    );
  }
}

/// Un onglet de la barre : icône + libellé, orange s'il est sélectionné.
class _NavItem extends StatelessWidget {
  const _NavItem({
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
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 2),
              Text(label,
                  style: TextStyle(
                      fontSize: 11,
                      color: color,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}