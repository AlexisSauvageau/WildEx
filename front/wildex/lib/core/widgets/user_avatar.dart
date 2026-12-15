import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Photo de profil ronde avec un liseré blanc
/// Priorité : photo choisie sur le téléphone (`filePath`), puis image de l'appli (`asset`), puis une silhouette par défaut
/// TODO(backend): ajouter un paramètre `url` quand l'avatar viendra du serveur.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, this.size = 100, this.asset, this.filePath});

  final double size;
  final String? asset;
  final String? filePath;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.yellow,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: AppTheme.softShadow,
      ),
      child: ClipOval(child: _image()),
    );
  }

  Widget _fallback() => Center(
      child: Icon(Icons.person, size: size * 0.55, color: AppColors.black));

  Widget _image() {
    if (filePath != null) {
      return Image.file(File(filePath!),
          fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallback());
    }
    if (asset != null) {
      return Image.asset(asset!,
          fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallback());
    }
    return _fallback();
  }
}