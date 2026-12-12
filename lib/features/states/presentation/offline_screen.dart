import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_scaffold.dart';

/// Écran « Hors connexion » (maquette Stitch).
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key, this.onOpenFavorites});

  final VoidCallback? onOpenFavorites;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return StatusScaffold(
      icon: Icons.wifi_off_rounded,
      badge: 'Hors ligne',
      title: 'Pas de connexion',
      message:
          'Vérifiez votre réseau mobile ou Wi-Fi. Vos annonces récentes et '
          'vos favoris restent disponibles en cache.',
      details: [
        StatusInfoCard(
          title: 'Disponible hors ligne',
          icon: Icons.offline_pin_outlined,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                key: const ValueKey('offline_recent'),
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () => Navigator.of(context).pop(),
                child: const StatusInfoRow(
                  label: 'Annonces récentes',
                  value: '12 biens consultés en cache',
                  icon: Icons.history,
                  trailing: Icon(Icons.chevron_right, size: 18),
                ),
              ),
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            Material(
              color: Colors.transparent,
              child: InkWell(
                key: const ValueKey('offline_favorites'),
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: onOpenFavorites,
                child: const StatusInfoRow(
                  label: 'Favoris enregistrés',
                  value: '5 biens sauvegardés',
                  icon: Icons.favorite_border,
                  trailing: Icon(Icons.chevron_right, size: 18),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Aujourd’hui à 10:42',
              style: AppTypography.labelSm.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ],
      primaryLabel: 'Réessayer',
      primaryKey: const ValueKey('offline_retry'),
      onPrimary: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Toujours hors ligne — vérifiez votre réseau mobile ou Wi-Fi',
            ),
          ),
        );
      },
      footnote: 'Dernière mise à jour : aujourd’hui à 10:42',
    );
  }
}
