import 'package:flutter/material.dart';

/// Couleurs de fond et de texte d'une carte.
class CardColors {
  const CardColors({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}

const List<Color> _lightPalette = [
  Color(0xFFFFE0E0),
  Color(0xFFDDEBF7),
  Color(0xFFE2F0D9),
  Color(0xFFFFF2CC),
  Color(0xFFEADCF8),
  Color(0xFFD9F2F0),
  Color(0xFFFCE4D6),
  Color(0xFFE4E7F5),
];

const List<Color> _darkPalette = [
  Color(0xFF4A2F36),
  Color(0xFF263B4D),
  Color(0xFF2E4032),
  Color(0xFF4A4127),
  Color(0xFF3B2E4D),
  Color(0xFF234340),
  Color(0xFF4D3528),
  Color(0xFF333A52),
];

/// Retourne une couleur stable pour un élément donné.
///
/// Le même identifiant produit toujours la même couleur, contrairement à
/// l'ancien tirage `Random()` effectué à chaque reconstruction.
CardColors cardColorsFor(Object seed, Brightness brightness) {
  final palette = brightness == Brightness.dark ? _darkPalette : _lightPalette;
  final index = (seed.hashCode & 0x7fffffff) % palette.length;
  final background = palette[index];
  final foreground =
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark
          ? Colors.white
          : const Color(0xFF1F2933);
  return CardColors(background: background, foreground: foreground);
}
