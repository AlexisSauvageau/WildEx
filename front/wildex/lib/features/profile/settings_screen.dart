import 'package:flutter/material.dart';

import '../../core/widgets/section_title.dart';
import '../../core/widgets/settings_list.dart';
import 'edit_profile_screen.dart';

/// Écran "Settings"
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            // ---------- En-tête : retour + titre ----------
            Row(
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
                Text('Settings', style: theme.textTheme.headlineMedium),
              ],
            ),
            const SizedBox(height: 24),

            const SectionTitle('Account'),
            const SizedBox(height: 10),
            SettingsGroup(children: [
              SettingsTile(
                icon: Icons.person_outline,
                label: 'Personal information',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const EditProfileScreen())),
              ),
            ]),
            const SizedBox(height: 22),

            const SectionTitle('Preferences'),
            const SizedBox(height: 10),
            SettingsGroup(children: [
              SettingsTile(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                  onTap: () {}), // TODO
              SettingsTile(
                  icon: Icons.language,
                  label: 'Language',
                  trailingText: 'English',
                  onTap: () {}), // TODO
            ]),
            const SizedBox(height: 22),

            const SectionTitle('Privacy & permissions'),
            const SizedBox(height: 10),
            SettingsGroup(children: [
              SettingsTile(
                  icon: Icons.shield_outlined,
                  label: 'Privacy & permissions',
                  onTap: () {}), // TODO: permissions caméra / localisation
            ]),
            const SizedBox(height: 22),

            const SectionTitle('About & support'),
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
                  icon: Icons.description_outlined,
                  label: 'Privacy Policy',
                  onTap: () {}), // TODO: ouvrir la page web (url_launcher)
              SettingsTile(
                  icon: Icons.description_outlined,
                  label: 'Terms & Conditions',
                  onTap: () {}), // TODO: ouvrir la page web (url_launcher)
            ]),
          ],
        ),
      ),
    );
  }
}