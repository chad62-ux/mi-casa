import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_scaffold.dart';
import '../../profile/presentation/help_screen.dart';

/// Version Android non supportée (maquette Stitch).
///
/// En démonstration, cet écran est atteignable depuis les paramètres ;
/// sur un vrai appareil, le `minSdk` (API 24) empêche l'installation
/// en dessous — l'écran sert de réponse officielle support.
class UnsupportedVersionScreen extends StatelessWidget {
  const UnsupportedVersionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return StatusScaffold(
      icon: Icons.phone_android_outlined,
      badge: 'Obsolète',
      title: 'Version Android non supportée',
      message:
          'Pour garantir la sécurité de vos échanges et de vos '
          'paiements, MI CASA nécessite une version plus récente '
          'd’Android.',
      details: [
        StatusInfoCard(
          children: [
            _versionRow(
              context,
              label: 'Version détectée',
              value: 'Android 7.1',
              badgeLabel: 'Obsolète',
              isError: true,
            ),
            _versionRow(
              context,
              label: 'Version minimale requise',
              value: 'Android 9.0',
              badgeLabel: 'Requise',
              isError: false,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Vérifiez si une mise à jour système est disponible dans '
              'les paramètres de votre téléphone.',
              style: AppTypography.bodyMd.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
      secondaryLabel: 'Aide et appareils compatibles',
      secondaryKey: const ValueKey('unsupported_help'),
      tertiaryLabel: 'Retour',
      tertiaryKey: const ValueKey('unsupported_back'),
      onTertiary: () => Navigator.of(context).pop(),
      onSecondary: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const HelpScreen()));
      },
      footnoteIcon: Icons.help_outline,
      footnote: 'MI CASA · Support technique Gabon',
    );
  }

  Widget _versionRow(
    BuildContext context, {
    required String label,
    required String value,
    required String badgeLabel,
    required bool isError,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMd.copyWith(color: scheme.onSurface),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.labelMd.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _badge(context, badgeLabel, isError: isError),
        ],
      ),
    );
  }

  Widget _badge(BuildContext context, String label, {required bool isError}) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: isError ? scheme.errorContainer : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(
          color: isError ? scheme.onErrorContainer : scheme.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
