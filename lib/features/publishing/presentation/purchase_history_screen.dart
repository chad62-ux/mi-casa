import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../profile/presentation/profile_widgets.dart';
import '../../search/data/demo_listings.dart';
import 'boost_screen.dart';
import 'subscription_screen.dart';

enum PurchaseTxStatus {
  success('Réussi'),
  pending('En attente'),
  failed('Échoué');

  const PurchaseTxStatus(this.label);

  final String label;
}

class PurchaseTransaction {
  const PurchaseTransaction({
    required this.title,
    required this.dateLabel,
    required this.reference,
    required this.operator,
    required this.amountLabel,
    required this.status,
  });

  final String title;
  final String dateLabel;
  final String reference;
  final String operator;
  final String amountLabel;
  final PurchaseTxStatus status;
}

final List<PurchaseTransaction> demoTransactions = [
  PurchaseTransaction(
    title: 'Boost 7 jours — Villa La Sablière',
    dateLabel: '08 déc. 2026',
    reference: 'MC-8492',
    operator: 'Airtel Money',
    amountLabel: '15 000 FCFA',
    status: PurchaseTxStatus.success,
  ),
  PurchaseTransaction(
    title: 'Boost 14 jours — Duplex Angondjé',
    dateLabel: '05 déc. 2026',
    reference: 'MC-8451',
    operator: 'Moov Money',
    amountLabel: '25 000 FCFA',
    status: PurchaseTxStatus.pending,
  ),
  PurchaseTransaction(
    title: 'Pack Agence Pro (Mensuel)',
    dateLabel: '15 déc. 2026',
    reference: 'MC-8310',
    operator: 'Airtel Money',
    amountLabel: '45 000 FCFA',
    status: PurchaseTxStatus.success,
  ),
  PurchaseTransaction(
    title: 'Boost 30 jours — Bureau Centre-Ville',
    dateLabel: '02 déc. 2026',
    reference: 'MC-7941',
    operator: 'Airtel Money',
    amountLabel: '45 000 FCFA',
    status: PurchaseTxStatus.failed,
  ),
];

/// Historique des achats (maquette Stitch : « Historique des achats »).
class PurchaseHistoryScreen extends StatefulWidget {
  const PurchaseHistoryScreen({super.key});

  @override
  State<PurchaseHistoryScreen> createState() => _PurchaseHistoryScreenState();
}

class _PurchaseHistoryScreenState extends State<PurchaseHistoryScreen> {
  String _filter = 'Toutes';

  static const _filters = ['Toutes', 'Réussi', 'En attente', 'Échoué'];

  bool get _showEmpty => demoTransactions.isEmpty;

  List<PurchaseTransaction> get _visible {
    final byLabel = {
      'Réussi': PurchaseTxStatus.success,
      'En attente': PurchaseTxStatus.pending,
      'Échoué': PurchaseTxStatus.failed,
    }[_filter];
    if (byLabel == null) return demoTransactions;
    return demoTransactions.where((tx) => tx.status == byLabel).toList();
  }

  void _openSubscription() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SubscriptionScreen()));
  }

  void _openBoost() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BoostScreen(listing: demoListings.first),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Historique des achats',
            backKey: ValueKey('history_back'),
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
                                    'Abonnement agence',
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
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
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
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      'Renouvellement le 15 janv. 2027',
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
                              const SizedBox(width: AppSpacing.sm),
                              FilledButton(
                                key: const ValueKey('history_manage'),
                                onPressed: _openSubscription,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.deepGreenTrack,
                                  foregroundColor: AppColors.onDeepGreen,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: AppSpacing.sm,
                                  ),
                                  minimumSize: const Size(0, 36),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  textStyle: AppTypography.labelMd,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                  ),
                                ),
                                child: const Text('Gérer'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final filter in _filters)
                        _FilterChip(
                          key: ValueKey('history_filter_$filter'),
                          label: filter,
                          selected: _filter == filter,
                          onTap: () => setState(() => _filter = filter),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (_showEmpty)
                    _emptyCard(context)
                  else
                    for (var i = 0; i < _visible.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
                      _transactionCard(context, _visible[i]),
                    ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _transactionCard(BuildContext context, PurchaseTransaction tx) {
    final scheme = Theme.of(context).colorScheme;
    final (chipBg, chipFg) = switch (tx.status) {
      PurchaseTxStatus.success => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      PurchaseTxStatus.pending => (
        AppColors.accentGoldSoft,
        AppColors.onAccentGold,
      ),
      PurchaseTxStatus.failed => (
        scheme.error.withValues(alpha: 0.1),
        scheme.error,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx.title,
                      style: AppTypography.labelLg.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${tx.dateLabel} · Réf. ${tx.reference}',
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  tx.status.label,
                  style: AppTypography.labelSm.copyWith(
                    color: chipFg,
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
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    tx.operator,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  tx.amountLabel,
                  style: AppTypography.labelLg.copyWith(
                    color: scheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      key: const ValueKey('history_empty'),
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: 24,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Aucun achat pour le moment',
            textAlign: TextAlign.center,
            style: AppTypography.titleMd.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Vos boosts d’annonces et abonnements agence apparaîtront ici.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            key: const ValueKey('history_empty_boost'),
            onPressed: _openBoost,
            child: const Text('Booster une annonce'),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: Material(
        color: selected ? scheme.primary : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.full),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
              ),
            ),
            child: Text(
              label,
              style: AppTypography.labelMd.copyWith(
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
