import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../profile/presentation/profile_widgets.dart';
import 'plan_detail_screen.dart';
import 'purchase_history_screen.dart';

class _SubscriptionPlan {
  const _SubscriptionPlan({
    required this.name,
    required this.priceLabel,
    required this.features,
    this.popular = false,
  });

  final String name;
  final String priceLabel;
  final List<String> features;
  final bool popular;
}

const _plans = [
  _SubscriptionPlan(
    name: 'Essential',
    priceLabel: '20 000 FCFA',
    features: [
      'Jusqu’à 15 annonces actives',
      'Badge Agence vérifiée',
      'Statistiques mensuelles',
    ],
  ),
  _SubscriptionPlan(
    name: 'Pro',
    priceLabel: '45 000 FCFA',
    popular: true,
    features: [
      'Annonces illimitées',
      '3 boosts gratuits par mois',
      'Visibilité prioritaire & badge Or',
      'Support dédié 7j/7',
    ],
  ),
];

/// Abonnement agence (maquette Stitch : « Abonnement agence »).
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  String _selected = 'Pro';

  void _renew() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Renouvellement Mobile Money bientôt disponible'),
      ),
    );
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PurchaseHistoryScreen()),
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
            backKey: ValueKey('subscription_back'),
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
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Formule actuelle',
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.deepGreenMuted,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    'Pack Agence Pro',
                                    style: AppTypography.titleMd.copyWith(
                                      color: AppColors.onDeepGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.deepGreenSoft,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                              ),
                              child: Text(
                                'Actif',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.lightOnPrimaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: AppColors.deepGreenTrack),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  '45 000 FCFA / mois',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelLg.copyWith(
                                    color: AppColors.onDeepGreen,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                'Expire le 15 janv. 2027',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.deepGreenMuted,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Changer ou renouveler',
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (var i = 0; i < _plans.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.sm),
                    _PlanCard(
                      key: ValueKey('subscription_plan_${_plans[i].name}'),
                      plan: _plans[i],
                      selected: _selected == _plans[i].name,
                      onTap: () => setState(() => _selected = _plans[i].name),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const ValueKey('subscription_plan_details'),
                      onPressed: () {
                        final plan = _plans.firstWhere(
                          (p) => p.name == _selected,
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PlanDetailScreen(
                              planName: plan.name,
                              priceLabel: plan.priceLabel,
                              features: plan.features,
                              isCurrent: plan.name == 'Pro',
                              onChoose: () {
                                setState(() => _selected = plan.name);
                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.workspace_premium_outlined,
                        size: 16,
                      ),
                      label: const Text('Voir le détail de la formule'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    key: const ValueKey('subscription_renew'),
                    onPressed: _renew,
                    child: const Text('Renouveler'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    key: const ValueKey('subscription_history'),
                    onPressed: _openHistory,
                    style: TextButton.styleFrom(
                      foregroundColor: scheme.primary,
                      textStyle: AppTypography.labelMd,
                    ),
                    icon: const Icon(Icons.receipt_long_outlined, size: 16),
                    label: const Text('Historique de facturation'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    super.key,
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  final _SubscriptionPlan plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      selected: selected,
      button: true,
      label: plan.name,
      child: Material(
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.25)
            : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  plan.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelLg.copyWith(
                                    color: scheme.onSurface,
                                  ),
                                ),
                              ),
                              if (plan.popular) ...[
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
                                    'Recommandé',
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.onAccentGold,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: plan.priceLabel,
                                  style: AppTypography.titleMd.copyWith(
                                    color: selected
                                        ? scheme.primary
                                        : scheme.onSurface,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                TextSpan(
                                  text: ' / mois',
                                  style: AppTypography.labelSm.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      Icon(Icons.check_circle, size: 20, color: scheme.primary)
                    else
                      const SizedBox(width: 20, height: 20),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Divider(height: 1, color: scheme.outlineVariant),
                const SizedBox(height: AppSpacing.sm),
                for (final feature in plan.features) ...[
                  Row(
                    children: [
                      Icon(Icons.check, size: 16, color: scheme.primary),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          feature,
                          style: AppTypography.bodyMd.copyWith(
                            color: selected
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
