import 'package:flutter/material.dart';

/// Toutes les couleurs de la charte graphique
class AppColors {
  AppColors._();

  // ---------- Thème clair ----------
  static const orange = Color(0xFFF57C00); // Orange coucher de soleil : actions
  static const yellow = Color(0xFFFFC533); // Jaune doré : accents
  static const black = Color(0xFF111111); // Noir profond : titres
  static const offWhite = Color(0xFFF7F5F0); // Blanc cassé : fonds
  static const softGray = Color(0xFFD9D3CC); // Gris doux : séparateurs
  static const textGray = Color(0xFF6E6E6E); // Gris texte

  // ---------- Thème sombre ----------
  static const darkOrange = Color(0xFFFF8C1A);
  static const darkYellow = Color(0xFFFFD45A);
  static const darkBackground = Color(0xFF0F1111);
  static const darkSurface = Color(0xFF1B1F1C);
  static const darkText = Color(0xFFEDE8E0);
  static const darkTextSecondary = Color(0xFFA7A29B);

  // ---------- Extras ----------
  static const danger = Color(0xFFE53935); // petite pastille rouge des erreurs
  static const leafGreen = Color(0xFF3E7B1F); // badge "Common"
}