import 'package:flutter/material.dart';

import '../../core/services/identification_service.dart';
import '../states/error_states.dart';
import 'result_known_screen.dart';
import 'result_new_screen.dart';

/// Écran affiché pendant que l'IA travaille. Dès que la réponse arrive, on choisit le bon écran de résultat
class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  @override
  void initState() {
    super.initState();
    _identify(); // on lance l'identification dès l'ouverture de l'écran
  }

  Future<void> _identify() async {
    Widget next;

    try {
      final result = await IdentificationService.identify(widget.imagePath);

      if (result!.confidence < IdentificationService.minConfidence) {
        next = LowConfidenceScreen(result: result); // "Uncertain identification"
      } else if (result.alreadyInCollection) {
        next = ResultKnownScreen(result: result, imagePath: widget.imagePath);
      } else {
        next = ResultNewScreen(result: result, imagePath: widget.imagePath);
      }
    } on OfflineException {
      // Pas d'internet -> "You're offline" avec un bouton Retry qui relance tout.
      next = OfflineScreen(
        onRetry: () => Navigator.of(context).pushReplacement(MaterialPageRoute(
            builder: (_) => ProcessingScreen(imagePath: widget.imagePath))),
      );
    } catch (_) {
      next = const IdentificationFailedScreen(); // "We couldn't identify the animal"
    }

    // L'écran a peut-être été fermé pendant l'attente : on vérifie.
    if (!mounted) return;
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      // On empêche le retour arrière pendant l'analyse (sinon la réponse
      // arriverait sur un écran qui n'existe plus).
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Gros cercle avec l'étincelle "IA"
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primary.withAlpha(25),
                    border: Border.all(
                        color: theme.colorScheme.primary.withAlpha(90), width: 4),
                  ),
                  child: Icon(Icons.auto_awesome,
                      size: 70, color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 28),
                Text('Identifying species...', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('Analyzing your photo with AI...',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 28),
                // Barre de progression "cosmétique" qui se remplit en 3 s.
                // TODO: si le back peut renvoyer une vraie progression, l'utiliser.
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 0.85),
                  duration: const Duration(seconds: 3),
                  builder: (_, value, __) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      color: theme.colorScheme.primary,
                      backgroundColor: theme.colorScheme.outline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}