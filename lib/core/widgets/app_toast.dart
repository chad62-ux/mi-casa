import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Variantes de toast système (maquette Stitch « Composant Toast ») :
/// confirmation, erreur et information avec action d'annulation rapide.
enum AppToastType { success, error, info }

/// Affiche un toast en bas d'écran, dans le style des maquettes.
void showAppToast(
  BuildContext context,
  String message, {
  AppToastType type = AppToastType.info,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final scheme = Theme.of(context).colorScheme;
  final (icon, background, foreground) = switch (type) {
    AppToastType.success => (
      Icons.check_circle,
      AppColors.deepGreen,
      AppColors.onDeepGreen,
    ),
    AppToastType.error => (Icons.error, scheme.error, scheme.onError),
    AppToastType.info => (
      Icons.info_outline,
      AppColors.deepGreen,
      AppColors.onDeepGreen,
    ),
  };

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: background,
      content: Row(
        children: [
          Icon(icon, size: 20, color: foreground),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodyMd.copyWith(color: foreground),
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel,
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.accentGold,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
