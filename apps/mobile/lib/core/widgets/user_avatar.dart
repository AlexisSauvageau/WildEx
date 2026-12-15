import 'dart:io';

import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Photo de profil ronde avec un liseré blanc
/// Priorité : photo choisie sur le téléphone (`filePath`), puis image du serveur (`url`), puis image de l'appli (`asset`), puis une silhouette
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    this.size = 100,
    this.asset,
    this.filePath,
    this.url,
  });

  final double size;
  final String? asset;
  final String? filePath;
  final String? url; // avatar hébergé par le back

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
    if (url != null && url!.isNotEmpty) {
      return Image.network(ApiConfig.resolveUrl(url!),
          fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallback());
    }
    if (asset != null) {
      return Image.asset(asset!,
          fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallback());
    }
    return _fallback();
  }
}