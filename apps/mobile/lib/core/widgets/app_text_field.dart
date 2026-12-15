import 'package:flutter/material.dart';

/// Champ de saisie arrondi avec une icône à gauche (et un petit "œil" pour afficher/masquer un mot de passe)
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.hint,
    required this.icon,
    this.controller,
    this.obscure = false,
    this.keyboardType,
    this.validator,
  });

  final String hint;
  final IconData icon;
  final TextEditingController? controller;
  final bool obscure; // true = champ mot de passe
  final TextInputType? keyboardType;
  final String? Function(String?)? validator; // renvoie un message d'erreur ou null

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  // Est-ce que le texte est actuellement masqué ?
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        prefixIcon: Icon(widget.icon, color: scheme.onSurface),
        suffixIcon: widget.obscure
            ? IconButton(
          icon: Icon(
              _hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: scheme.onSurfaceVariant),
          // setState = "redessine l'écran avec la nouvelle valeur"
          onPressed: () => setState(() => _hidden = !_hidden),
        )
            : null,
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: border(scheme.outline),
        enabledBorder: border(scheme.outline),
        focusedBorder: border(scheme.primary, 2),
        errorBorder: border(scheme.error),
        focusedErrorBorder: border(scheme.error, 2),
      ),
    );
  }
}