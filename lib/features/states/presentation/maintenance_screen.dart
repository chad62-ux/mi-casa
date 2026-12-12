import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_scaffold.dart';
import '../../profile/presentation/service_status_screen.dart';

/// Écran « Maintenance » (maquette Stitch).
class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return StatusScaffold(
      icon: Icons.engineering_outlined,
      badge: 'Maintenance',
      title: 'MI CASA revient très vite',
      message:
          'Nous effectuons une mise à jour planifiée pour améliorer la '
          'rapidité et la sécurité de la plateforme.',
      details: [
        StatusInfoCard(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.schedule, size: 20, color: scheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Retour estimé',
                              style: AppTypography.labelSm.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentGoldSoft,
                              borderRadius: BorderRadius.circular(
                                AppRadius.full,
                              ),
                            ),
                            child: Text(
                              '~20 min',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.onAccentGold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Aujourd’hui à 14h30 (WAT)',
                        style: AppTypography.labelMd.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Vos annonces et favoris sont préservés',
                        style: AppTypography.bodyMd.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
      primaryLabel: 'Réessayer',
      primaryKey: const ValueKey('maintenance_retry'),
      onPrimary: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mise à jour en cours — retour estimé à 14h30'),
          ),
        );
      },
      secondaryLabel: 'Consulter l’état du service',
      secondaryKey: const ValueKey('maintenance_service_status'),
      onSecondary: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ServiceStatusScreen()),
        );
      },
      footnote: 'Merci de votre patience.',
      footnoteIcon: Icons.favorite_border,
    );
  }
}
