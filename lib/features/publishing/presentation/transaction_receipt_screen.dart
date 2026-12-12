import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/models/listing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../profile/presentation/profile_widgets.dart';
import '../domain/boost_plan.dart';
import 'invoice_download_screen.dart';
import 'payment_screen.dart';

const _monthShort = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

/// Reçu de transaction (maquette Stitch : « Reçu de transaction »).
class TransactionReceiptScreen extends StatelessWidget {
  const TransactionReceiptScreen({
    super.key,
    required this.listing,
    required this.plan,
    required this.operator,
    required this.phoneFull,
  });

  final Listing listing;
  final BoostPlan plan;
  final MobileOperator operator;
  final String phoneFull;

  String get _dateLabel {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '${now.day} ${_monthShort[now.month - 1]} ${now.year} · $hh:$mm';
  }

  Future<void> _share(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await SharePlus.instance.share(
        ShareParams(
          text:
              'Reçu MI CASA — ${plan.title} · ${listing.sellerLine} · '
              '${plan.priceLabel}',
          subject: 'Reçu de transaction MI CASA',
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Partage du reçu bientôt disponible')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Reçu de transaction',
            backKey: ValueKey('receipt_back'),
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
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.primary),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle,
                                size: 16,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                'Réussi',
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          plan.priceLabel,
                          key: const ValueKey('receipt_amount'),
                          style: AppTypography.displayLgMobile.copyWith(
                            color: scheme.primary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Paiement confirmé via Mobile Money',
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Détails de l’achat',
                          style: AppTypography.titleMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _detailRow(
                          context,
                          'Produit',
                          'Boost ${plan.days} jours · À la une',
                          valueStyle: AppTypography.labelMd,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _detailRow(
                          context,
                          'Annonce',
                          listing.sellerLine,
                          valueStyle: AppTypography.bodyMd,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Divider(height: 1, color: scheme.outlineVariant),
                        const SizedBox(height: AppSpacing.md),
                        _detailRow(
                          context,
                          'Date',
                          _dateLabel,
                          valueStyle: AppTypography.bodyMd,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _detailRow(
                          context,
                          'Opérateur',
                          operator.label,
                          valueStyle: AppTypography.bodyMd,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _detailRow(
                          context,
                          'Téléphone',
                          phoneFull,
                          valueStyle: AppTypography.bodyMd,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _detailRow(
                          context,
                          'Référence',
                          'MC-2026-8492',
                          valueStyle: AppTypography.labelMd.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ],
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
                  OutlinedButton.icon(
                    key: const ValueKey('receipt_invoice'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => InvoiceDownloadScreen(
                            listing: listing,
                            plan: plan,
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                    label: const Text('Télécharger la facture'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton.icon(
                    key: const ValueKey('receipt_share'),
                    onPressed: () => _share(context),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Partager le reçu'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        size: 16,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Reçu officiel · MI CASA',
                        style: AppTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    BuildContext context,
    String label,
    String value, {
    required TextStyle valueStyle,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelMd.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: valueStyle.copyWith(
              color: valueStyle.color ?? scheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
