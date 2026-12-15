import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


/// Séparateur "────  or continue with  ────"
class OrDivider extends StatelessWidget {
  const OrDivider({super.key, this.text = 'or continue with'});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(child: Divider(color: scheme.outline)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(text,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant)),
        ),
        Expanded(child: Divider(color: scheme.outline)),
      ],
    );
  }
}

/// Les deux boutons "Continue with Google / Apple"
///
/// TODO(backend): brancher la vraie connexion sociale :
///  - packages `google_sign_in` et `sign_in_with_apple`
///  - envoyer le token reçu à Spring Boot (POST /api/auth/google, /api/auth/apple)
///  - remplacer le "G" et l'icône par les logos officiels (assets)
class SocialButtons extends StatelessWidget {
  const SocialButtons({super.key, this.onGoogle, this.onApple});

  final VoidCallback? onGoogle;
  final VoidCallback? onApple;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SocialButton(
          label: 'Continue with Google',
          leading: Text('G',
              style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF4285F4))),
          onPressed: onGoogle,
        ),
        const SizedBox(height: 12),
        _SocialButton(
          label: 'Continue with Apple',
          leading: const Icon(Icons.apple, size: 24),
          onPressed: onApple,
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.label, required this.leading, this.onPressed});

  final String label;
  final Widget leading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed ?? () {},
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [leading, const SizedBox(width: 10), Text(label)],
      ),
    );
  }
}