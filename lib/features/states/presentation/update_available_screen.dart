import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_scaffold.dart';

/// Écran « Mise à jour disponible » (maquette Stitch).
class UpdateAvailableScreen extends StatelessWidget {
  const UpdateAvailableScreen({super.key});

  static const _features = [
    'Recherche sur carte plus fluide à Libreville et Port-Gentil',
    'Notifications instantanées pour vos alertes et messages',
    'Correctifs de stabilité et sécurité renforcée',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return StatusScaffold(
      icon: Icons.system_update_alt,
      title: 'Mise à jour disponible',
      message:
          'Une nouvelle version de MI CASA est prête. Mettez à jour pour '
          'profiter des dernières améliorations.',
      details: [
        StatusInfoCard(
          children: [
            Row(
              children: [
                Expanded(
                  child: _VersionTile(
                    label: 'Installée',
                    version: 'Version 1.0.0',
                    current: true,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: Icon(
                    Icons.arrow_forward,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Expanded(
                  child: _VersionTile(
                    label: 'Nouvelle',
                    version: 'Version 1.2.0',
                    current: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Divider(height: 1, color: scheme.outlineVariant),
            const SizedBox(height: AppSpacing.md),
            for (final feature in _features)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        feature,
                        style: AppTypography.bodyMd.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
      primaryLabel: 'Mettre à jour',
      primaryKey: const ValueKey('update_install'),
      onPrimary: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Téléchargement de MI CASA 1.2.0 depuis le Play Store…',
            ),
          ),
        );
      },
      secondaryLabel: 'Plus tard',
      secondaryKey: const ValueKey('update_later'),
      onSecondary: () => Navigator.of(context).pop(),
      footnote: 'Mise à jour recommandée · 24 Mo',
    );
  }
}

class _VersionTile extends StatelessWidget {
  const _VersionTile({
    required this.label,
    required this.version,
    required this.current,
  });

  final String label;
  final String version;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: current
            ? scheme.surfaceContainerHighest
            : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: current ? scheme.onSurfaceVariant : scheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            version,
            style: AppTypography.labelMd.copyWith(color: scheme.onSurface),
          ),
        ],
      ),
    );
  }
}
