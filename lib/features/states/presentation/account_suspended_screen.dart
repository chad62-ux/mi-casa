import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_scaffold.dart';
import '../../profile/presentation/legal_info_screen.dart';
import '../../profile/presentation/support_screen.dart';

/// Écran « Compte suspendu » (maquette Stitch).
class AccountSuspendedScreen extends StatelessWidget {
  const AccountSuspendedScreen({super.key, this.onLogout});

  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return StatusScaffold(
      icon: Icons.shield_outlined,
      badge: 'Compte suspendu',
      badgeColor: scheme.error,
      title: 'Compte suspendu',
      message:
          'L’accès à votre compte MI CASA est temporairement restreint le '
          'temps d’une vérification.',
      details: [
        StatusInfoCard(
          title: 'Motif indiqué',
          icon: Icons.flag_outlined,
          children: [
            Text(
              'Publication d’annonces nécessitant une vérification '
              'complémentaire de votre identité ou de votre mandat.',
              style: AppTypography.bodyMd.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Décision enregistrée le 10 déc. 2026 · Réf. #SUS-2026-118',
              style: AppTypography.labelSm.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ],
      primaryLabel: 'Contacter le support',
      primaryKey: const ValueKey('suspended_support'),
      onPrimary: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const SupportScreen()));
      },
      secondaryLabel: 'Consulter les règles de la plateforme',
      secondaryKey: const ValueKey('suspended_rules'),
      onSecondary: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const LegalInfoScreen(initialTab: 1),
          ),
        );
      },
      tertiaryLabel: 'Se déconnecter',
      tertiaryKey: const ValueKey('suspended_logout'),
      onTertiary: onLogout,
      footnote: 'Réponse du support sous 24 h ouvrées.',
      footnoteIcon: Icons.support_agent,
    );
  }
}
