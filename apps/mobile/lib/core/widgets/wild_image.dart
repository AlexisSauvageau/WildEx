import 'dart:io';

import 'package:flutter/material.dart';

/// Affiche une photo d'animal : soit une image de l'appli (`asset`), soit une photo prise avec le téléphone (`filePath`)
/// S'il n'y a rien (ou si le fichier est introuvable), on met un joli placeholder vert avec une patte
/// TODO(backend): quand les images viendront du serveur, ajouter un paramètre `url` et utiliser Image.network(...).
class WildImage extends StatelessWidget {
  const WildImage({
    super.key,
    this.asset,
    this.filePath,
    this.radius = 16,
    this.fit = BoxFit.cover,
  });

  final String? asset;
  final String? filePath;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (filePath != null) {
      child = Image.file(File(filePath!),
          fit: fit, errorBuilder: (_, __, ___) => _placeholder());
    } else if (asset != null) {
      child = Image.asset(asset!,
          fit: fit, errorBuilder: (_, __, ___) => _placeholder());
    } else {
      child = _placeholder();
    }

    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: child);
  }

  Widget _placeholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9DBF63), Color(0xFF3F6B2A)],
        ),
      ),
      child: const Center(
        child: Icon(Icons.pets, color: Colors.white70, size: 32),
      ),
    );
  }
}