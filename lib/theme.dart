import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Nom affiché dans toute l'application.
const nomApp = 'Boutique vêtements';

/// Largeur maximale du contenu, pour rester lisible sur grand écran.
const largeurContenu = 460.0;

/// Marge latérale qui centre le contenu sur un écran de cette largeur.
double margeLaterale(double largeurEcran) =>
    max(24.0, (largeurEcran - largeurContenu) / 2);

/// Grand titre en haut des pages.
const styleTitrePage = TextStyle(
  fontSize: 38,
  fontWeight: FontWeight.w300,
  letterSpacing: -1,
);

/// Palette de l'application : fond crème, texte encre, accent terracotta.
abstract final class AppColors {
  static const fond = Color(0xFFF6F2EC);
  static const surface = Color(0xFFFFFFFF);
  static const encre = Color(0xFF1F1B18);
  static const discret = Color(0xFF6B635B);
  static const accent = Color(0xFFB8532F);
  static const trait = Color(0xFFE4DDD3);
}

final appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.accent,
    primary: AppColors.accent,
    surface: AppColors.fond,
    onSurface: AppColors.encre,
  ),
  scaffoldBackgroundColor: AppColors.fond,
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    type: BottomNavigationBarType.fixed,
    backgroundColor: AppColors.surface,
    elevation: 0,
    selectedItemColor: AppColors.accent,
    unselectedItemColor: AppColors.discret,
    selectedLabelStyle: TextStyle(fontWeight: FontWeight.w700),
  ),
);
