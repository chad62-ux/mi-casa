import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_scaffold.dart';
import '../../profile/presentation/profile_widgets.dart';

/// Échec du renouvellement de l'abonnement agence (maquette Stitch :
/// « Abonnement — Échec du renouvellement »).
///
/// Démonstration : atteignable depuis le groupe « Paiements » du hub
/// d'états. Le paiement Mobile Money réel viendra avec le Lot B.
class SubscriptionRenewalFailedScreen extends StatelessWidget {
  const SubscriptionRenewalFailedScreen({super.key});

  void _retry(BuildContext context) {
    Navigator.of(context).pop();
  }

  void _changeOperator(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Le choix de l’opérateur sera disponible avec le paiement réel',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Abonnement agence',
            backKey: ValueKey('renewal_back'),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.error_outline,
                        size: 34,
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Échec du renouvellement',
                    textAlign: TextAlign.center,
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Le paiement Airtel Money de 45 000 FCFA n’a pas pu être '
                    'validé (solde insuffisant ou délai de confirmation '
                    'expiré).',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    key: const ValueKey('renewal_failed_card'),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Formule concernée',
                                style: AppTypography.bodyMd.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                'Pack Agence Pro',
                                textAlign: TextAlign.end,
                                style: AppTypography.labelMd.copyWith(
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
                                color: scheme.errorContainer,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                              ),
                              child: Text(
                                'En souffrance',
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.onErrorContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const StatusInfoRow(
                          label: 'Montant dû',
                          value: '45 000 FCFA',
                        ),
                        const StatusInfoRow(
                          label: 'Date d’expiration',
                          value: '15 déc. 2026',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Impact sur votre agence',
                          style: AppTypography.labelLg.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _impactRow(
                          context,
                          Icons.remove_circle_outline,
                          scheme.error,
                          'Sans régularisation avant le 15 déc., vos '
                          'annonces au-delà du quota gratuit seront '
                          'archivées.',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _impactRow(
                          context,
                          Icons.remove_circle_outline,
                          scheme.error,
                          'Le badge Agence vérifiée et la visibilité '
                          'prioritaire seront temporairement suspendus.',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _impactRow(
                          context,
                          Icons.check_circle,
                          scheme.primary,
                          'Vos messages et brouillons restent conservés.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    key: const ValueKey('renewal_retry'),
                    onPressed: () => _retry(context),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Réessayer le paiement'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    key: const ValueKey('renewal_change_operator'),
                    onPressed: () => _changeOperator(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    icon: const Icon(Icons.phone_android, size: 18),
                    label: const Text('Changer d’opérateur Mobile Money'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _impactRow(
    BuildContext context,
    IconData icon,
    Color color,
    String text,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodyMd.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
