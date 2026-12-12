import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../profile/presentation/profile_widgets.dart';

/// Conditions du boost (maquette Stitch, push depuis l'écran Boost).
class BoostTermsScreen extends StatelessWidget {
  const BoostTermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Booster mon annonce',
            backKey: ValueKey('boost_terms_back'),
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
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.deepGreen,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.trending_up,
                          size: 28,
                          color: AppColors.accentGold,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Visibilité maximale',
                                style: AppTypography.titleMd.copyWith(
                                  color: AppColors.onDeepGreen,
                                ),
                              ),
                              Text(
                                'En tête des résultats de recherche',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.onDeepGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Conditions du boost',
                          style: AppTypography.labelLg.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        'Version du 10 déc. 2026',
                        style: AppTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _section(
                    context,
                    icon: Icons.schedule,
                    title: 'Durée et activation',
                    text:
                        'Le boost s’active dès la confirmation Mobile '
                        'Money pour 7, 14 ou 30 jours consécutifs sans '
                        'interruption.',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _section(
                    context,
                    icon: Icons.trending_up,
                    title: 'Règles de placement',
                    text:
                        'Votre bien apparaît dans la section « À la une » '
                        'et en priorité dans les résultats de sa ville.',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _section(
                    context,
                    icon: Icons.layers_clear_outlined,
                    title: 'Non-cumul des boosts',
                    text:
                        'Un seul boost actif est autorisé par annonce ; '
                        'les durées ne sont ni cumulables ni '
                        'transférables.',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _section(
                    context,
                    icon: Icons.payments_outlined,
                    title: 'Commission de la plateforme',
                    text:
                        'MI CASA prélève une commission de 5 % sur le '
                        'prix de vente final des biens vendus via la '
                        'plateforme. Elle est incluse dans les tarifs '
                        'affichés, sans frais supplémentaires pour '
                        'l’acheteur.',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _section(
                    context,
                    icon: Icons.receipt_long_outlined,
                    title: 'Conditions de remboursement',
                    text:
                        'Tout boost activé est ferme et non '
                        'remboursable, même si le bien est loué ou retiré '
                        'avant terme.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    key: const ValueKey('boost_terms_accept'),
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: const Text('Compris'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String text,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.labelLg.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: AppTypography.bodyMd.copyWith(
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
