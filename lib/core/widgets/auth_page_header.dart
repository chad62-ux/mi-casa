import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'circle_icon_button.dart';

/// En-tête commun des écrans d'authentification : retour, wordmark MI CASA,
/// titre et sous-titre, conformément aux maquettes Stitch.
class AuthPageHeader extends StatelessWidget {
  const AuthPageHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.subtitle,
  });

  final String title;
  final VoidCallback onBack;
  final Widget? subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleIconButton(
              icon: Icons.arrow_back,
              tooltip: 'Retour',
              onPressed: onBack,
            ),
            Text(
              'MI CASA',
              style: AppTypography.labelMd.copyWith(
                color: scheme.onSurfaceVariant,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          title,
          style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.sm),
          subtitle!,
        ],
      ],
    );
  }
}
