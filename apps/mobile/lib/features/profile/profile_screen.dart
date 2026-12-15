import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';

import '../../core/models/user_profile.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/hero_illustration.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/settings_list.dart';
import '../../core/widgets/state_view.dart';
import '../../core/widgets/user_avatar.dart';
import '../../routes.dart';
import '../states/states_gallery_screen.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';

/// Onglet Profile
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _failed = false; // le chargement du profil a échoué

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Recharge le profil depuis le back (GET /api/me) pour avoir des stats à jour.
  /// TODO: aussi rafraîchir quand on revient sur l'onglet Profile.
  Future<void> _load() async {
    try {
      await AuthService.refreshProfile();
    } catch (_) {
      // Si on a déjà un profil (venant du login), on le garde tel quel
      if (mounted && Session.user.value == null) setState(() => _failed = true);
    }
  }

  // TODO: lire la vraie version avec le package `package_info_plus`.
  static const _appVersion = '1.0.0';

  void _push(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  Future<void> _logOut(BuildContext context) async {
    await AuthService.logOut();
    // "context.mounted" : l'écran existe-t-il encore après l'attente ?
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.logIn, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    // On écoute la session : dès que le profil arrive, l'écran se redessine
    return ValueListenableBuilder<UserProfile?>(
      valueListenable: Session.user,
      builder: (context, profile, _) {
        if (profile != null) return _content(context, profile);

        // Pas (encore) de profil : chargement ou erreur avec bouton Retry.
        return SafeArea(
          child: Center(
            child: _failed
                ? StateView(
              icon: Icons.wifi_off_rounded,
              title: "Can't load your profile",
              message: 'Check your internet connection and try again.',
              primaryLabel: 'Retry',
              primaryIcon: Icons.refresh,
              onPrimary: () {
                setState(() => _failed = false);
                _load();
              },
            )
                : const CircularProgressIndicator(),
          ),
        );
      },
    );
  }

  /// Le contenu de l'écran, une fois le profil connu
  Widget _content(BuildContext context, UserProfile profile) {
    final theme = Theme.of(context);
    final grey = theme.colorScheme.onSurfaceVariant;

    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        // ---------- Bandeau paysage + titre + avatar ----------
        Stack(
          clipBehavior: Clip.none, // l'avatar a le droit de dépasser du bandeau
          children: [
            const HeroIllustration(
                asset: 'assets/images/profile_banner.png', height: 170, radius: 0),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
                  child: Row(
                    children: [
                      Container(
                        width: 5,
                        height: 28,
                        decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(3)),
                      ),
                      const SizedBox(width: 10),
                      Text('Profile', style: theme.textTheme.headlineMedium),
                      const Spacer(),
                      IconButton(
                        onPressed: () => _push(context, const SettingsScreen()),
                        icon: const Icon(Icons.settings_outlined, size: 28),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              bottom: -55,
              child: UserAvatar(
                  size: 110, url: profile.avatarUrl, asset: profile.avatarAsset),
            ),
          ],
        ),

        // ---------- Nom, pseudo, bio, bouton "Edit profile" ----------
        Padding(
          padding: const EdgeInsets.fromLTRB(146, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(profile.fullName, style: theme.textTheme.headlineMedium),
              Text('@${profile.username}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: grey)),
              const SizedBox(height: 2),
              Text(profile.bio, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _push(context, const EditProfileScreen()),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Edit profile'),
                style: OutlinedButton.styleFrom(
                  // On écrase la taille "pleine largeur" du thème pour un petit bouton.
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  foregroundColor: theme.colorScheme.primary,
                  side: BorderSide(color: theme.colorScheme.primary),
                  backgroundColor: Colors.transparent,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- Your activity ----------
              const SectionTitle('Your activity'),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: AppTheme.cardDecoration(context, radius: 18),
                child: Row(
                  children: [
                    _ActivityStat(
                        icon: Icons.pets,
                        value: profile.speciesCount,
                        label: 'Species'),
                    _VerticalSeparator(color: theme.colorScheme.outline),
                    _ActivityStat(
                        icon: Icons.photo_camera_outlined,
                        value: profile.observationsCount,
                        label: 'Observations'),
                    _VerticalSeparator(color: theme.colorScheme.outline),
                    _ActivityStat(
                        icon: Icons.event_available_outlined,
                        value: profile.daysActive,
                        label: 'Days active'),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ---------- Account ----------
              const SectionTitle('Account'),
              const SizedBox(height: 10),
              SettingsGroup(children: [
                SettingsTile(
                  icon: Icons.person_outline,
                  label: 'Personal information',
                  onTap: () => _push(context, const EditProfileScreen()),
                ),
                SettingsTile(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                  onTap: () {}, // TODO: écran des réglages de notifications
                ),
                SettingsTile(
                  icon: Icons.shield_outlined,
                  label: 'Privacy & permissions',
                  onTap: () {}, // TODO: écran confidentialité / permissions
                ),
                SettingsTile(
                  icon: Icons.language,
                  label: 'Language',
                  trailingText: 'English',
                  onTap: () {}, // TODO: choix de la langue
                ),
              ]),
              const SizedBox(height: 20),

              // ---------- Support ----------
              const SectionTitle('Support'),
              const SizedBox(height: 10),
              SettingsGroup(children: [
                SettingsTile(
                    icon: Icons.info_outline,
                    label: 'About the app',
                    onTap: () {}), // TODO
                SettingsTile(
                    icon: Icons.help_outline,
                    label: 'Help & FAQ',
                    onTap: () {}), // TODO
                SettingsTile(
                    icon: Icons.chat_bubble_outline,
                    label: 'Send feedback',
                    onTap: () {}), // TODO: formulaire / email de feedback
              ]),
              const SizedBox(height: 16),

              // ---------- Log out ----------
              SettingsGroup(children: [
                SettingsTile(
                  icon: Icons.logout,
                  label: 'Log out',
                  color: AppColors.danger,
                  trailingText: 'Version $_appVersion',
                  showChevron: false,
                  onTap: () => _logOut(context),
                ),
              ]),

              // Visible uniquement quand on lance l'appli en mode debug
              if (kDebugMode)
                ListTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: const Text('Debug : écrans'),
                  onTap: () => _push(context, const StatesGalleryScreen()),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Une des 3 statistiques : icône orange, gros chiffre, libellé.
class _ActivityStat extends StatelessWidget {
  const _ActivityStat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(height: 4),
          Text('$value', style: theme.textTheme.titleLarge),
          Text(label,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _VerticalSeparator extends StatelessWidget {
  const _VerticalSeparator({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 52, color: color);
}