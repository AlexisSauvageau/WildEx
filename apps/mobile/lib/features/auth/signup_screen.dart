import 'package:flutter/material.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/network/api_client.dart';
import '../../core/services/auth_service.dart';
import '../../routes.dart';
import 'widgets/social_buttons.dart';

/// Écran "Create an account"
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // La clé du formulaire : permet de lancer la validation de tous les champs d'un coup
  final _formKey = GlobalKey<FormState>();

  // Un controller par champ = on peut lire ce que l'utilisateur a tapé
  final _fullName = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _loading = false;

  @override
  void dispose() {
    _fullName.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Règles de validation très simples (le back refera ses propres contrôles !)
  String? _emailRule(String? v) =>
      (v == null || !v.contains('@')) ? 'Enter a valid email' : null;
  // Ces règles reprennent celles du back (RegisterRequest)
  String? _fullNameRule(String? v) {
    if (v == null || v.trim().isEmpty) return 'This field is required';
    if (v.trim().length > 100) return '100 characters maximum';
    return null;
  }

  String? _usernameRule(String? v) {
    final ok = v != null && RegExp(r'^[A-Za-z0-9_.]{3,30}$').hasMatch(v);
    return ok ? null : '3 to 30 characters: letters, numbers, _ or .';
  }

  String? _passwordRule(String? v) {
    if (v == null || v.length < 8) return 'At least 8 characters';
    if (v.length > 72) return '72 characters maximum';
    return null;
  }

  Future<void> _submit() async {
    // Si un champ est invalide, validate() affiche les erreurs et renvoie false.
    if (!_formKey.currentState!.validate()) return;

    await _run(() => AuthService.register(
      fullName: _fullName.text.trim(),
      username: _username.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
    ));
  }

  /// Lance une authentification (inscription, connexion, Google...), affiche le chargement, gère les erreurs, puis ouvre l'accueil
  Future<void> _run(Future<void> Function() action) async {
    setState(() => _loading = true);
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      // Les erreurs du service (ApiException) ont déjà un message lisible :
      // mauvais mot de passe, email déjà utilisé, pas de réseau...
      final message = e is ApiException
          ? e.message
          : 'Something went wrong. Please try again.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      return;
    } finally {
      if (mounted) setState(() => _loading = false);
    }

    if (!mounted) return;
    // On va à l'accueil et on efface l'historique (pas de retour possible vers ce formulaire).
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Bouton retour rond
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton.filledTonal(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Create an account',
                    textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(
                  'Save your discoveries, sync your collection and explore more.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 28),

                AppTextField(
                    hint: 'Full name', icon: Icons.person_outline,
                    controller: _fullName, validator: _fullNameRule),
                const SizedBox(height: 12),
                AppTextField(
                    hint: 'Username', icon: Icons.alternate_email,
                    controller: _username, validator: _usernameRule),
                const SizedBox(height: 12),
                AppTextField(
                    hint: 'Email', icon: Icons.mail_outline,
                    controller: _email, keyboardType: TextInputType.emailAddress,
                    validator: _emailRule),
                const SizedBox(height: 12),
                AppTextField(
                    hint: 'Password', icon: Icons.lock_outline,
                    controller: _password, obscure: true, validator: _passwordRule),
                const SizedBox(height: 24),

                // Pendant le chargement, onPressed = null -> bouton désactivé
                PrimaryButton(
                  label: _loading ? 'Please wait...' : 'Create account',
                  onPressed: _loading ? null : _submit,
                ),
                const SizedBox(height: 20),
                const OrDivider(),
                const SizedBox(height: 16),
                SocialButtons(
                  onGoogle: _loading ? null : () => _run(AuthService.signInWithGoogle),
                  onApple: _loading ? null : () => _run(AuthService.signInWithApple),
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Already have an account?', style: theme.textTheme.bodyMedium),
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context).pushReplacementNamed(Routes.logIn),
                      child: const Text('Log in'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}