import 'package:flutter/material.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/network/api_client.dart';
import '../../core/services/auth_service.dart';
import '../../routes.dart';
import 'widgets/social_buttons.dart';

/// Écran "Log in".
class LogInScreen extends StatefulWidget {
  const LogInScreen({super.key});

  @override
  State<LogInScreen> createState() => _LogInScreenState();
}

class _LogInScreenState extends State<LogInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    await _run(() => AuthService.logIn(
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

  /// "Forgot password?" : demande l'email de réinitialisation
  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter your email first.')));
      return;
    }
    try {
      await AuthService.forgotPassword(email: email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('If this email exists, a reset link is on its way.')));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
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
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton.filledTonal(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Log in',
                    textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(
                  'Welcome back! Continue your wildlife adventure.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 28),
                AppTextField(
                  hint: 'Email', icon: Icons.mail_outline, controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  hint: 'Password', icon: Icons.lock_outline, controller: _password,
                  obscure: true,
                  validator: (v) => (v == null || v.isEmpty) ? 'Enter your password' : null,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _forgotPassword,
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: _loading ? 'Please wait...' : 'Log in',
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
                    Text("Don't have an account?", style: theme.textTheme.bodyMedium),
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context).pushReplacementNamed(Routes.signUp),
                      child: const Text('Sign up'),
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