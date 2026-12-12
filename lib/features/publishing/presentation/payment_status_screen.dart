import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/analytics/analytics_service.dart';
import '../../../core/models/listing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_scaffold.dart';
import '../../profile/presentation/change_phone_screen.dart';
import '../../profile/presentation/profile_widgets.dart';
import '../domain/boost_plan.dart';
import 'my_listings_screen.dart' show demoMyListings, persistDemoMyListings;
import 'payment_screen.dart';
import 'purchase_history_screen.dart';
import 'transaction_receipt_screen.dart';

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

String _shortDate(DateTime date) =>
    '${date.day} ${_monthShort[date.month - 1]}';

/// Issue simulée du paiement, pour les variantes de démonstration
/// (maquettes Stitch « Échec du paiement », « Paiement non confirmé »,
/// « Paiement en cours de vérification »).
enum PaymentOutcome {
  /// Confirmation après un court délai (comportement par défaut).
  success,

  /// Solde Mobile Money insuffisant : refus immédiat de l'opérateur.
  insufficientBalance,

  /// Demande expirée ou annulée avant validation.
  unconfirmed,

  /// Délai de confirmation dépassé : vérification toujours en cours.
  verifyingTimeout,
}

/// Statut du paiement (maquette Stitch : « Statut du paiement »).
///
/// Démonstration : par défaut, l'état passe d'« En attente » à « Confirmé »
/// après un court délai simulant la validation sur le téléphone. Les autres
/// issues ([PaymentOutcome]) sont atteignables depuis le hub de démo.
class PaymentStatusScreen extends StatefulWidget {
  const PaymentStatusScreen({
    super.key,
    required this.listing,
    required this.plan,
    required this.operator,
    required this.phoneFull,
    this.outcome = PaymentOutcome.success,
  });

  final Listing listing;
  final BoostPlan plan;
  final MobileOperator operator;
  final String phoneFull;
  final PaymentOutcome outcome;

  @override
  State<PaymentStatusScreen> createState() => _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends State<PaymentStatusScreen> {
  bool _confirmed = false;
  bool _refreshing = false;
  bool _purchaseTracked = false;
  bool _transactionAdded = false;
  Timer? _timer;

  String _generateReference() {
    var suffix = DateTime.now().millisecondsSinceEpoch % 9000 + 1000;
    while (demoTransactions.any(
      (tx) => tx.reference == 'MC-2026-${suffix.toString().padLeft(4, '0')}',
    )) {
      suffix = suffix >= 9999 ? 1000 : suffix + 1;
    }
    return 'MC-2026-${suffix.toString().padLeft(4, '0')}';
  }

  void _addTransactionOnce() {
    if (_transactionAdded) return;
    _transactionAdded = true;
    final now = DateTime.now();
    demoTransactions.insert(
      0,
      PurchaseTransaction(
        title: '${widget.plan.title} — ${widget.listing.sellerLine}',
        dateLabel: '${now.day} ${_monthShort[now.month - 1]} ${now.year}',
        reference: _generateReference(),
        operator: widget.operator.label,
        amountLabel: widget.plan.priceLabel,
        status: PurchaseTxStatus.success,
      ),
    );
  }

  void _trackPurchaseOnce() {
    if (_purchaseTracked) return;
    _purchaseTracked = true;
    analytics.track('boost_purchased', {
      'amount': widget.plan.price,
      'days': widget.plan.days,
    });
    _addTransactionOnce();
    // État boost réel sur l'entrée « Mes annonces » (bandeau + non-cumul).
    for (final entry in demoMyListings) {
      if (entry.listing.id == widget.listing.id) {
        entry.boosted = true;
        entry.boostExpiryLabel = _formatDate(
          DateTime.now().add(Duration(days: widget.plan.days)),
        );
      }
    }
    persistDemoMyListings();
  }

  static String _formatDate(DateTime date) {
    return '${date.day} ${_monthShort[date.month - 1]} ${date.year}';
  }

  @override
  void initState() {
    super.initState();
    if (widget.outcome == PaymentOutcome.insufficientBalance ||
        widget.outcome == PaymentOutcome.unconfirmed) {
      analytics.track('payment_failed', {
        'reason': widget.outcome.name,
        'amount': widget.plan.price,
      });
    }
    if (widget.outcome == PaymentOutcome.success) {
      _timer = Timer(const Duration(milliseconds: 2200), () {
        if (!mounted) return;
        setState(() => _confirmed = true);
        _trackPurchaseOnce();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _viewReceipt() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionReceiptScreen(
          listing: widget.listing,
          plan: widget.plan,
          operator: widget.operator,
          phoneFull: widget.phoneFull,
        ),
      ),
    );
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PurchaseHistoryScreen()),
    );
  }

  void _changeNumber() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const ChangePhoneScreen()));
  }

  /// Actualisation manuelle du statut (variante « vérification longue ») :
  /// l'opérateur confirme après un court délai simulé.
  void _refreshStatus() {
    setState(() => _refreshing = true);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() {
          _refreshing = false;
          _confirmed = true;
        });
        _trackPurchaseOnce();
      }
    });
  }

  String get _headerTitle =>
      widget.outcome == PaymentOutcome.insufficientBalance
      ? 'Échec du paiement'
      : 'Statut du paiement';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final endDate = DateTime.now().add(Duration(days: widget.plan.days));

    return Scaffold(
      body: Column(
        children: [
          ProfileSubHeader(
            title: _headerTitle,
            backKey: const ValueKey('status_back'),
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
                  if (_confirmed)
                    _successCard(endDate)
                  else if (_refreshing)
                    _verifyingCard()
                  else
                    switch (widget.outcome) {
                      PaymentOutcome.success => _pendingCard(context),
                      PaymentOutcome.insufficientBalance =>
                        _insufficientBalanceCard(context),
                      PaymentOutcome.unconfirmed => _unconfirmedCard(context),
                      PaymentOutcome.verifyingTimeout => _verifyingTimeoutCard(
                        context,
                      ),
                    },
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outlined, size: 16, color: scheme.primary),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      'Confirmation simulée · démo MI CASA',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pendingCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      key: const ValueKey('status_pending'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  'En attente',
                  style: AppTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                widget.plan.priceLabel,
                style: AppTypography.labelMd.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: scheme.primary,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Validez le paiement sur votre téléphone',
                      style: AppTypography.labelLg.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Confirmez la demande ${widget.operator.label} '
                      'envoyée au ${widget.phoneFull}.',
                      style: AppTypography.bodyMd.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badge(String label, Color background, Color foreground) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _statusCard({
    required Key key,
    required Widget badge,
    required IconData icon,
    required Color iconBackground,
    required Color iconForeground,
    required String title,
    required String message,
    required List<(String, String)> rows,
    String? footnote,
    required List<Widget> actions,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: key,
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
                children: [
                  Expanded(
                    child: Align(alignment: Alignment.centerLeft, child: badge),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    widget.plan.priceLabel,
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 28, color: iconForeground),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.headlineMd.copyWith(
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Divider(height: 1, color: scheme.outlineVariant),
              const SizedBox(height: AppSpacing.sm),
              for (final row in rows)
                StatusInfoRow(label: row.$1, value: row.$2),
              if (footnote != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      Icons.refresh,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        footnote,
                        style: AppTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          actions[i],
        ],
      ],
    );
  }

  /// Maquette Stitch : « Échec du paiement » (solde insuffisant).
  Widget _insufficientBalanceCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return _statusCard(
      key: const ValueKey('status_failed'),
      badge: _badge('Échoué', scheme.errorContainer, scheme.onErrorContainer),
      icon: Icons.error_outline,
      iconBackground: scheme.errorContainer,
      iconForeground: scheme.onErrorContainer,
      title: 'Paiement refusé',
      message:
          'Solde insuffisant\nLe solde de votre compte '
          '${widget.operator.label} (${widget.phoneFull}) est insuffisant '
          'pour valider cette opération.',
      rows: [
        (
          'Service',
          'Boost ${widget.plan.days} jours · ${widget.listing.compactTitle}',
        ),
        ('Numéro utilisé', widget.phoneFull),
        ('Montant', widget.plan.priceLabel),
        ('Statut', 'Échoué'),
      ],
      actions: [
        FilledButton.icon(
          key: const ValueKey('status_retry'),
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Réessayer'),
        ),
        OutlinedButton.icon(
          key: const ValueKey('status_change_number'),
          onPressed: _changeNumber,
          icon: const Icon(Icons.phone_android, size: 18),
          label: const Text('Changer de numéro'),
        ),
        TextButton.icon(
          key: const ValueKey('status_history'),
          onPressed: _openHistory,
          icon: const Icon(Icons.receipt_long, size: 18),
          label: const Text('Voir l’historique des paiements'),
        ),
      ],
    );
  }

  /// Maquette Stitch : « Paiement non confirmé » (demande annulée/expirée).
  Widget _unconfirmedCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return _statusCard(
      key: const ValueKey('status_unconfirmed'),
      badge: _badge(
        'Annulé',
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
      icon: Icons.schedule,
      iconBackground: AppColors.accentGoldSoft,
      iconForeground: AppColors.onAccentGold,
      title: 'Paiement non confirmé',
      message:
          'La demande Mobile Money a expiré ou a été annulée avant sa '
          'validation. Aucun montant n’a été débité de votre compte.',
      rows: [
        ('Offre', widget.plan.title),
        ('Opérateur', widget.operator.label),
        ('Numéro', widget.phoneFull),
        ('Statut', 'Annulé'),
      ],
      actions: [
        FilledButton.icon(
          key: const ValueKey('status_retry'),
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Réessayer le paiement'),
        ),
        OutlinedButton.icon(
          key: const ValueKey('status_history'),
          onPressed: _openHistory,
          icon: const Icon(Icons.receipt_long, size: 18),
          label: const Text('Vérifier mes achats'),
        ),
      ],
    );
  }

  /// Maquette Stitch : « Paiement en cours de vérification » (délai dépassé).
  Widget _verifyingTimeoutCard(BuildContext context) {
    return _statusCard(
      key: const ValueKey('status_verifying'),
      badge: _badge(
        'Délai dépassé · En attente',
        AppColors.accentGoldSoft,
        AppColors.onAccentGold,
      ),
      icon: Icons.schedule,
      iconBackground: AppColors.accentGoldSoft,
      iconForeground: AppColors.onAccentGold,
      title: 'Paiement en cours de vérification',
      message:
          'La confirmation de l’opérateur prend plus de temps que prévu. '
          'Ne relancez pas le paiement pour éviter un double débit.',
      rows: [
        ('Offre', 'Boost Premium · ${widget.plan.days} jours'),
        ('Opérateur', '${widget.operator.label} · ${widget.phoneFull}'),
        ('Référence', 'MC-2026-8419'),
      ],
      footnote: 'Dernière vérification il y a 1 min',
      actions: [
        FilledButton.icon(
          key: const ValueKey('status_refresh'),
          onPressed: _refreshStatus,
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Actualiser le statut'),
        ),
        OutlinedButton.icon(
          key: const ValueKey('status_history'),
          onPressed: _openHistory,
          icon: const Icon(Icons.receipt_long, size: 18),
          label: const Text('Voir l’historique des achats'),
        ),
      ],
    );
  }

  /// État transitoire pendant l'actualisation manuelle du statut.
  Widget _verifyingCard() {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      key: const ValueKey('status_refreshing'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: scheme.primary,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vérification en cours…',
                  style: AppTypography.labelLg.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Nous interrogeons ${widget.operator.label} au sujet de '
                  'la référence MC-2026-8419.',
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

  Widget _successCard(DateTime endDate) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      key: const ValueKey('status_success'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.primary, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                child: Text(
                  'Confirmé',
                  style: AppTypography.labelSm.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              Text(
                widget.plan.priceLabel,
                style: AppTypography.labelMd.copyWith(
                  color: scheme.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.deepGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 20,
                  color: AppColors.onDeepGreen,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Boost activé jusqu’au ${_shortDate(endDate)}',
                      style: AppTypography.labelLg.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${widget.listing.sellerLine} apparaît désormais en '
                      'tête des résultats.',
                      style: AppTypography.bodyMd.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            key: const ValueKey('status_view_listing'),
            onPressed: _viewReceipt,
            child: const Text('Voir le reçu'),
          ),
        ],
      ),
    );
  }
}
