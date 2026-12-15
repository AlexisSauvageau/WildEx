import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Construit le "ThemeData" de Flutter à partir de la charte graphique
/// Une fois le thème défini, les widgets standards (boutons, textes...) prennent automatiquement les bonnes couleurs et polices
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  /// Ombre douce utilisée sous les cartes blanches
  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 14, offset: Offset(0, 5)),
  ];

  /// Décoration "carte blanche arrondie avec ombre"
  static BoxDecoration cardDecoration(BuildContext context,
      {double radius = 20}) {
    return BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: softShadow,
    );
  }

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    // On choisit les couleurs selon le mode clair / sombre
    final primary = isDark ? AppColors.darkOrange : AppColors.orange;
    final background = isDark ? AppColors.darkBackground : AppColors.offWhite;
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final textColor = isDark ? AppColors.darkText : AppColors.black;
    final textSecondary =
    isDark ? AppColors.darkTextSecondary : AppColors.textGray;
    final outline = isDark ? const Color(0xFF3A3F3B) : AppColors.softGray;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: Colors.white,
      secondary: isDark ? AppColors.darkYellow : AppColors.yellow,
      onSecondary: AppColors.black,
      error: AppColors.danger,
      onError: Colors.white,
      surface: surface,
      onSurface: textColor,
      onSurfaceVariant: textSecondary,
      outline: outline,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
    );

    // Polices : Inter pour le texte courant, Poppins Bold pour les titres
    final textTheme = GoogleFonts.interTextTheme(base.textTheme)
        .apply(bodyColor: textColor, displayColor: textColor)
        .copyWith(
      headlineLarge: GoogleFonts.poppins(
          fontSize: 32, fontWeight: FontWeight.w700, height: 1.15, color: textColor),
      headlineMedium: GoogleFonts.poppins(
          fontSize: 26, fontWeight: FontWeight.w700, height: 1.2, color: textColor),
      titleLarge: GoogleFonts.poppins(
          fontSize: 21, fontWeight: FontWeight.w700, color: textColor),
      titleMedium: GoogleFonts.poppins(
          fontSize: 17, fontWeight: FontWeight.w700, color: textColor),
    );

    return base.copyWith(
      textTheme: textTheme,

      // Gros bouton orange arrondi (les "Next", "Log in", "Scan now"...)
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: const StadiumBorder(),
          textStyle:
          GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      // Bouton secondaire blanc avec contour ("Retake", "Continue with Google"...)
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor,
          backgroundColor: surface,
          minimumSize: const Size.fromHeight(54),
          shape: const StadiumBorder(),
          side: BorderSide(color: outline),
          textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      // Les liens orange ("View all", "Forgot password?"...)
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),

      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}