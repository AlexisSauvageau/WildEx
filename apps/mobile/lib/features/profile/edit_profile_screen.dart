import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/services/profile_service.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/hero_illustration.dart';
import '../../core/widgets/user_avatar.dart';
import '../../core/services/session.dart';
import '../../core/models/user_profile.dart';

/// Écran "Edit Profile" : avatar, nom, pseudo, bio, bouton Save
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const int _bioMaxLength = 100;

  final _formKey = GlobalKey<FormState>();

  late TextEditingController _fullName;
  late TextEditingController _username;
  late TextEditingController _bio;

  bool _controllersInitialized = false;

  String? _avatarPath; // nouvelle photo choisie (null = on garde l'ancienne)
  bool _saving = false;

  // récupère les valeurs du profile
  void _initializeControllers(UserProfile profile) {
    if (_controllersInitialized) return;

    _fullName = TextEditingController(text: profile.fullName);
    _username = TextEditingController(text: profile.username);
    _bio = TextEditingController(text: profile.bio);

    _controllersInitialized = true;
  }

  @override
  void dispose() {
    _fullName.dispose();
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  /// Ouvre la galerie pour choisir un nouvel avatar.
  Future<void> _pickAvatar() async {
    try {
      final file = await ImagePicker()
          .pickImage(source: ImageSource.gallery, imageQuality: 85, maxWidth: 1024);
      if (file == null) return;
      setState(() => _avatarPath = file.path);
    } catch (_) {
      // TODO: permission refusée -> afficher un message explicatif.
    }
  }

  // sauvegarder les changements
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      await ProfileService.updateProfile(
        fullName: _fullName.text.trim(),
        username: _username.text.trim(),
        bio: _bio.text.trim(),
        avatarPath: _avatarPath,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save. Please try again.')));
      return;
    }

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(); // retour au profil
    messenger.showSnackBar(const SnackBar(content: Text('Profile updated')));
  }

  /// Style commun des champs de texte (arrondis, fond blanc).
  InputDecoration _decoration() {
    final scheme = Theme.of(context).colorScheme;
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w));
    return InputDecoration(
      filled: true,
      fillColor: scheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(scheme.outline),
      enabledBorder: border(scheme.outline),
      focusedBorder: border(scheme.primary, 2),
      errorBorder: border(scheme.error),
      focusedErrorBorder: border(scheme.error, 2),
    );
  }

  // écoute Session.user et se rafraîchit quand il change
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserProfile?>(
      valueListenable: Session.user,
      builder: (context, profile, _) {
        if (profile != null) {
          _initializeControllers(profile);
          return _content(context, profile);
        }

        // si le profil est pas encore chargé : image de chargement
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context, UserProfile profile) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // ---------- Bandeau + retour + titre + avatar ----------
            Stack(
              clipBehavior: Clip.none,
              children: [
                const HeroIllustration(
                    asset: 'assets/images/profile_banner.png', height: 200, radius: 0),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          IconButton.filledTonal(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 5,
                            height: 28,
                            decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(3)),
                          ),
                          const SizedBox(width: 10),
                          Text('Edit Profile', style: theme.textTheme.headlineMedium),
                        ],
                      ),
                    ),
                  ),
                ),
                // Avatar centré, avec le petit bouton appareil photo
                Positioned(
                  bottom: -60,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: GestureDetector(
                      onTap: _pickAvatar,
                      child: Stack(
                        children: [
                          UserAvatar(
                            size: 130,
                            asset: profile.avatarAsset,
                            filePath: _avatarPath,
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                              child: const Icon(Icons.photo_camera,
                                  size: 20, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 84), // place pour la moitié basse de l'avatar

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _FieldLabel(icon: Icons.person_outline, text: 'Full name'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _fullName,
                    decoration: _decoration(),
                    validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'This field is required' : null,
                  ),
                  const SizedBox(height: 18),

                  const _FieldLabel(icon: Icons.alternate_email, text: 'Username'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _username,
                    decoration: _decoration(),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'This field is required';
                      if (v.contains(' ')) return 'No spaces allowed';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  const _FieldLabel(icon: Icons.edit_outlined, text: 'Bio'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _bio,
                    maxLines: 3,
                    maxLength: _bioMaxLength,
                    decoration: _decoration(),
                    // Compteur "20 / 100" sous le champ, comme sur la maquette
                    buildCounter: (context,
                        {required currentLength,
                          required isFocused,
                          maxLength}) =>
                        Text('$currentLength / $maxLength',
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                  ),
                  const SizedBox(height: 20),

                  PrimaryButton(
                    label: _saving ? 'Saving...' : 'Save changes',
                    onPressed: _saving ? null : _save,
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

/// Libellé au-dessus d'un champ : petite icône + texte en gras.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Text(text,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}