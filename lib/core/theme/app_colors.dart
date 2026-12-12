import 'package:flutter/material.dart';

/// Palette officielle MI CASA, extraite du design system Stitch.
///
/// Vert profond = couleur primaire de la marque, or = accent.
abstract final class AppColors {
  // Marque
  static const deepGreen = Color(0xFF1F4E3D);
  static const onDeepGreen = Color(0xFFFFFFFF);
  static const deepGreenMuted = Color(0xFFA0D1BB);
  static const deepGreenSoft = Color(0xFFBBEDD6);
  static const deepGreenTrack = Color(0xFF396755);
  static const accentGold = Color(0xFFC9A227);
  static const onAccentGold = Color(0xFF1A1C1B);
  static const accentGoldSoft = Color(0xFFF6EFD8);
  static const surfaceWhite = Color(0xFFFFFFFF);
  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);

  // Thème clair
  static const lightPrimary = Color(0xFF1F4E3D);
  static const lightOnPrimary = Color(0xFFFFFFFF);
  static const lightPrimaryContainer = Color(0xFFBBEDD6);
  static const lightErrorContainer = Color(0xFFF9DEDC);
  static const lightOnErrorContainer = Color(0xFF410E0B);
  static const lightOnPrimaryContainer = Color(0xFF002116);
  static const lightSecondary = Color(0xFF394B42);
  static const lightOnSecondary = Color(0xFFFFFFFF);
  static const lightSurface = Color(0xFFFCFDF9);
  static const lightOnSurface = Color(0xFF1A1C1B);
  static const lightSurfaceVariant = Color(0xFFDCE5DE);
  static const lightOnSurfaceVariant = Color(0xFF414944);
  static const lightOutline = Color(0xFF717974);
  static const lightOutlineVariant = Color(0xFFC0C8C3);

  // Thème sombre
  static const darkPrimary = Color(0xFFA0D1BB);
  static const darkOnPrimary = Color(0xFF002116);
  static const darkPrimaryContainer = Color(0xFF204F3E);
  static const darkOnPrimaryContainer = Color(0xFFBBEDD6);
  static const darkSecondary = Color(0xFFB7CBC0);
  static const darkOnSecondary = Color(0xFF23342C);
  static const darkSurface = Color(0xFF161D1A);
  static const darkOnSurface = Color(0xFFE2E3E0);
  static const darkSurfaceVariant = Color(0xFF2A322E);
  static const darkOnSurfaceVariant = Color(0xFFC0C8C3);
  static const darkOutline = Color(0xFF8A938D);
  static const darkOutlineVariant = Color(0xFF414944);
}
