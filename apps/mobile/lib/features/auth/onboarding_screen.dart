import 'package:flutter/material.dart';

import '../../core/data/mock_data.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/hero_illustration.dart';
import '../../core/widgets/species_card.dart';
import '../../routes.dart';

/// Les 2 écrans de présentation, qu'on fait glisser (PageView)
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController(); // pilote le PageView (aller à la page suivante...)
  int _page = 0; // page actuellement visible

  @override
  void dispose() {
    _controller.dispose(); // on libère la mémoire quand l'écran disparaît
    super.dispose();
  }

  void _goToSignUp() => Navigator.of(context).pushNamed(Routes.signUp);

  void _next() {
    if (_page < 1) {
      _controller.nextPage(
          duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    } else {
      _goToSignUp(); // dernière page -> inscription
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Bouton "Skip" en haut à droite
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 12, top: 4),
                child: TextButton(
                  onPressed: _goToSignUp,
                  child: Text('Skip',
                      style: TextStyle(color: scheme.onSurfaceVariant)),
                ),
              ),
            ),

            // Les pages
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: const [
                  _OnboardingPage(
                    title: 'Identify\nanimals easily',
                    text: 'Take a photo and let AI recognize the species in seconds.',
                    visual: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: HeroIllustration(
                        asset: 'assets/images/onboarding_1.png',
                        height: 300,
                        fallbackIcon: Icons.photo_camera_outlined,
                      ),
                    ),
                  ),
                  _OnboardingPage(
                    title: 'Build your\ncollection',
                    text: 'Collect species cards, track your observations and learn about wildlife.',
                    visual: _CardFan(),
                  ),
                ],
              ),
            ),

            // Les petits points de pagination
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(2, (i) {
                final active = i == _page;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active ? scheme.primary : scheme.outline,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: PrimaryButton(label: 'Next', trailingArrow: true, onPressed: _next),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// Une page : une illustration en haut, un titre et un texte en dessous.
class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.title, required this.text, required this.visual});

  final String title;
  final String text;
  final Widget visual;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Expanded(child: Center(child: visual)),
          Text(title, textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/// Trois cartes en éventail (hibou, renard au centre, tortue)
class _CardFan extends StatelessWidget {
  const _CardFan();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Transform.translate décale la carte vers la gauche / droite
          Transform.translate(
            offset: const Offset(-90, 12),
            child: const SpeciesCard(species: MockData.barnOwl, tilt: -0.12, width: 110),
          ),
          Transform.translate(
            offset: const Offset(90, 12),
            child: const SpeciesCard(species: MockData.pondTurtle, tilt: 0.12, width: 110),
          ),
          // La carte du milieu est dessinée en dernier = elle passe devant
          const SpeciesCard(species: MockData.redFox, width: 140),
        ],
      ),
    );
  }
}