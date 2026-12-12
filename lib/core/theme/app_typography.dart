import 'package:flutter/material.dart';

/// Typographie MI CASA, fidèle aux jetons Stitch.
///
/// - Titres / display : Playfair Display (serif éditorial)
/// - Texte courant, labels, headline : Inter
///
/// Les deux polices sont des polices variables embarquées
/// (`assets/fonts/`) : la graisse est appliquée via [FontVariation]
/// pour un rendu identique hors ligne sur toutes les plateformes.
abstract final class AppTypography {
  static const _inter = 'Inter';
  static const _playfair = 'Playfair';

  static TextStyle _style({
    required String family,
    required double size,
    required double lineHeight,
    required int weight,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: lineHeight / size,
      letterSpacing: letterSpacing,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      fontVariations: [FontVariation('wght', weight.toDouble())],
    );
  }

  static TextStyle _interStyle(
    double size,
    double lineHeight,
    int weight, {
    double letterSpacing = 0,
  }) => _style(
    family: _inter,
    size: size,
    lineHeight: lineHeight,
    weight: weight,
    letterSpacing: letterSpacing,
  );

  static TextStyle _playfairStyle(
    double size,
    double lineHeight,
    int weight, {
    double letterSpacing = 0,
  }) => _style(
    family: _playfair,
    size: size,
    lineHeight: lineHeight,
    weight: weight,
    letterSpacing: letterSpacing,
  );

  // --- Échelle de titres -------------------------------------------------
  static final displayLg = _playfairStyle(44, 52, 700, letterSpacing: -0.5);
  static final displayLgMobile = _playfairStyle(
    32,
    40,
    700,
    letterSpacing: -0.25,
  );
  static final headlineLg = _interStyle(36, 44, 700, letterSpacing: 3);
  static final headlineLgMobile = _interStyle(28, 34, 700, letterSpacing: 2.5);
  static final headlineMd = _interStyle(24, 30, 700, letterSpacing: -0.4);
  static final titleMd = _playfairStyle(18, 26, 500, letterSpacing: 0.15);

  // --- Corps de texte ---------------------------------------------------
  static final bodyMd = _interStyle(15, 22, 400);
  static final labelLg = _interStyle(15, 20, 600, letterSpacing: 0.1);
  static final labelMd = _interStyle(14, 20, 500, letterSpacing: 0.1);
  static final labelSm = _interStyle(12, 16, 400, letterSpacing: 0.5);

  /// TextTheme Material complet, mappé sur les jetons MI CASA.
  static TextTheme textTheme(Color onSurface, Color onSurfaceVariant) {
    final base = TextTheme(
      displayLarge: displayLg,
      displayMedium: displayLgMobile,
      headlineLarge: headlineLg,
      headlineMedium: headlineLgMobile,
      headlineSmall: headlineMd,
      titleLarge: titleMd,
      titleMedium: labelLg,
      titleSmall: labelMd,
      bodyLarge: bodyMd,
      bodyMedium: bodyMd,
      bodySmall: labelSm,
      labelLarge: labelLg,
      labelMedium: labelMd,
      labelSmall: labelSm,
    );
    return base.apply(bodyColor: onSurface, displayColor: onSurface);
  }
}
