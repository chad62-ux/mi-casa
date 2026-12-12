import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_scaffold.dart';

/// Écran « Autoriser la localisation » (maquette Stitch).
///
/// Démonstration : la permission système réelle viendra avec le Lot B
/// (même pattern que le prompt de notifications).
class LocationPromptScreen extends StatelessWidget {
  const LocationPromptScreen({super.key, this.onEnabled});

  /// Appelé quand l'autorisation est acceptée dans le dialogue système simulé.
  final VoidCallback? onEnabled;

  Future<void> _requestPermission(BuildContext context) async {
    final allowed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Autoriser la localisation ?'),
        content: const Text(
          'MI CASA souhaite utiliser votre position pour afficher les '
          'biens proches de votre quartier, à Libreville et partout au '
          'Gabon.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Refuser'),
          ),
          FilledButton(
            key: const ValueKey('location_prompt_allow'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Autoriser'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (allowed ?? false) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Localisation activée')));
      onEnabled?.call();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StatusScaffold(
      icon: Icons.location_on_outlined,
      title: 'Trouvez les biens près de vous',
      message:
          'Activez la localisation pour explorer les logements '
          'disponibles autour de vous à Libreville et partout au Gabon.',
      details: [
        StatusInfoCard(
          children: [
            _benefit(
              context,
              icon: Icons.near_me_outlined,
              title: 'Annonces à proximité',
              description:
                  'Affichez en un coup d’œil les biens situés dans votre '
                  'quartier.',
            ),
            _benefit(
              context,
              icon: Icons.directions_outlined,
              title: 'Distances précises',
              description:
                  'Repérez la distance réelle jusqu’aux écoles, axes et '
                  'commerces.',
            ),
            _benefit(
              context,
              icon: Icons.notifications_active_outlined,
              title: 'Alertes de secteur',
              description:
                  'Recevez les nouveautés publiées dans votre zone de '
                  'recherche.',
              last: true,
            ),
          ],
        ),
      ],
      primaryLabel: 'Autoriser la localisation',
      primaryKey: const ValueKey('location_prompt_enable'),
      onPrimary: () => _requestPermission(context),
      tertiaryLabel: 'Pas maintenant',
      tertiaryKey: const ValueKey('location_prompt_later'),
      onTertiary: () => Navigator.of(context).pop(),
      footnoteIcon: Icons.near_me_outlined,
      footnote:
          'Votre position précise n’est jamais partagée avec les '
          'annonceurs.',
    );
  }

  Widget _benefit(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    bool last = false,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, size: 18, color: scheme.primary),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.labelMd.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                Text(
                  description,
                  style: AppTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
