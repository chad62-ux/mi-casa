import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_scaffold.dart';
import '../../profile/presentation/support_screen.dart';

/// Écran « Erreur serveur » (maquette Stitch).
class ServerErrorScreen extends StatelessWidget {
  const ServerErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return StatusScaffold(
      icon: Icons.cloud_off_outlined,
      title: 'Une erreur est survenue',
      message:
          'Nos serveurs rencontrent un problème momentané. Veuillez réessayer '
          'dans quelques instants.',
      details: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            children: [
              Icon(
                Icons.error_outline,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Code erreur : 500 · REF-8492',
                  style: AppTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
      primaryLabel: 'Réessayer',
      primaryKey: const ValueKey('server_error_retry'),
      onPrimary: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nouvelle tentative de connexion…')),
        );
      },
      secondaryLabel: 'Contacter le support',
      secondaryKey: const ValueKey('server_error_support'),
      onSecondary: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const SupportScreen()));
      },
      footnote: 'Si le problème persiste, indiquez la référence REF-8492.',
      footnoteIcon: Icons.info_outline,
    );
  }
}
