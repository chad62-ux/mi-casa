import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/listing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../profile/presentation/profile_widgets.dart';
import '../domain/boost_plan.dart';
import 'payment_status_screen.dart';

enum MobileOperator {
  airtel('Airtel Money'),
  moov('Moov Money');

  const MobileOperator(this.label);

  final String label;

  /// Code USSD de lancement du paiement (composition automatique via le
  /// dialer Android — confirmation serveur simulée tant que les API
  /// marchandes Airtel/Moov ne sont pas branchées).
  String get ussdCode => switch (this) {
    MobileOperator.airtel => '*126#',
    MobileOperator.moov => '*555#',
  };

  Uri get ussdUri => Uri.parse('tel:${Uri.encodeComponent(ussdCode)}');
}

/// Paiement Mobile Money (maquette Stitch : « Paiement Mobile Money »).
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.listing, required this.plan});

  final Listing listing;
  final BoostPlan plan;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  MobileOperator _operator = MobileOperator.airtel;
  final _phoneController = TextEditingController(text: '077 45 12 89');

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String get _phoneFull => '+241 ${_phoneController.text.trim()}';

  /// Ouvre le dialer sur le code USSD de l’opérateur (paiement réel) ;
  /// échec silencieux sur les plateformes sans dialer (repli simulé).
  /// En web, aucun launchUrl(tel:) : Chrome afficherait un dialogue de
  /// protocole qui bloque la page (headless démo) — retour immédiat, la
  /// confirmation simulée (PaymentStatusScreen) prend le relais.
  Future<void> _launchUssd() async {
    if (kIsWeb) return;
    try {
      await launchUrl(_operator.ussdUri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Confirmation simulée (voir PaymentStatusScreen).
    }
  }

  void _pay() {
    final digits = _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Numéro Mobile Money invalide')),
      );
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _ConfirmPaymentSheet(
        listing: widget.listing,
        plan: widget.plan,
        operator: _operator,
        phoneFull: _phoneFull,
        onConfirm: () {
          Navigator.of(sheetContext).pop();
          // Lancement USSD réel (dialer) en arrière-plan ; sur web/tests ou
          // si le système refuse, on retombe sur la confirmation simulée.
          _launchUssd();
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PaymentStatusScreen(
                listing: widget.listing,
                plan: widget.plan,
                operator: _operator,
                phoneFull: _phoneFull,
              ),
            ),
          );
        },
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
            title: 'Paiement',
            backKey: ValueKey('payment_back'),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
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
                                    widget.plan.title,
                                    style: AppTypography.labelLg.copyWith(
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    widget.listing.sellerLine,
                                    style: AppTypography.bodyMd.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              widget.plan.priceLabel,
                              style: AppTypography.labelLg.copyWith(
                                color: scheme.onSurface,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: scheme.outlineVariant),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Total à payer',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelMd.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                widget.plan.priceLabel,
                                style: AppTypography.headlineMd.copyWith(
                                  color: scheme.primary,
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
                    'Opérateur Mobile Money',
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(child: _operatorCard(MobileOperator.airtel)),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: _operatorCard(MobileOperator.moov)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Numéro de téléphone',
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            border: Border(
                              right: BorderSide(color: scheme.outlineVariant),
                            ),
                          ),
                          child: Text(
                            '+241',
                            style: AppTypography.labelMd.copyWith(
                              color: scheme.onSurface,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            key: const ValueKey('payment_phone'),
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            style: AppTypography.bodyMd.copyWith(
                              color: scheme.onSurface,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                            decoration: const InputDecoration(
                              hintText: '077 00 00 00',
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Vous recevrez une demande de confirmation sur votre '
                    'téléphone.',
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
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
                    key: const ValueKey('payment_pay'),
                    onPressed: _pay,
                    child: const Text('Payer'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lock_outlined,
                        size: 16,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          'Paiement Mobile Money · démo',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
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

  Widget _operatorCard(MobileOperator operator) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _operator == operator;
    final isAirtel = operator == MobileOperator.airtel;
    // Les deux opérateurs sont lancés via USSD (Airtel *126#, Moov *555#) ;
    // la confirmation serveur reste simulée sans API marchande.

    return Semantics(
      selected: selected,
      button: true,
      label: operator.label,
      child: Material(
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.35)
            : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          key: ValueKey('payment_operator_${operator.name}'),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () => setState(() => _operator = operator),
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isAirtel ? scheme.error : AppColors.accentGold,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Text(
                        isAirtel ? 'A' : 'M',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (selected)
                      Icon(Icons.check_circle, size: 20, color: scheme.primary)
                    else
                      const SizedBox(width: 20, height: 20),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  operator.label,
                  style: AppTypography.labelMd.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Disponible · Confirmation instantanée',
                  style: AppTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Feuille de confirmation (maquette Stitch : « Confirmer le paiement »).
class _ConfirmPaymentSheet extends StatelessWidget {
  const _ConfirmPaymentSheet({
    required this.listing,
    required this.plan,
    required this.operator,
    required this.phoneFull,
    required this.onConfirm,
  });

  final Listing listing;
  final BoostPlan plan;
  final MobileOperator operator;
  final String phoneFull;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isAirtel = operator == MobileOperator.airtel;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppRadius.xl),
          topRight: Radius.circular(AppRadius.xl),
        ),
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.sm,
        AppSpacing.pageMargin,
        AppSpacing.lg,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Confirmer le paiement',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Material(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  shape: const CircleBorder(),
                  child: InkWell(
                    key: const ValueKey('confirm_close'),
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: const SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(Icons.close, size: 20),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.accentGoldSoft,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Icon(
                          Icons.workspace_premium_outlined,
                          size: 20,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Boost Premium · ${plan.days} jours',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelLg.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                            Text(
                              listing.sellerLine,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelSm.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Divider(height: 1, color: scheme.outlineVariant),
                  const SizedBox(height: AppSpacing.sm),
                  _detailRow(
                    context,
                    'Montant',
                    plan.priceLabel,
                    valueStyle: AppTypography.titleMd.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Opérateur',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isAirtel
                                  ? scheme.error
                                  : AppColors.accentGold,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Text(
                              isAirtel ? 'A' : 'M',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            operator.label,
                            style: AppTypography.labelMd.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _detailRow(
                    context,
                    'Numéro',
                    phoneFull,
                    valueStyle: AppTypography.labelMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_outlined, size: 16, color: scheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Une invite de validation Mobile Money sera envoyée '
                    'sur ce numéro.',
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const ValueKey('confirm_pay'),
              onPressed: onConfirm,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Confirmer et payer'),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              key: const ValueKey('confirm_edit'),
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.onSurface,
                backgroundColor: AppColors.surfaceWhite,
                side: BorderSide(color: scheme.outlineVariant),
                minimumSize: const Size.fromHeight(44),
                textStyle: AppTypography.labelLg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: const Text('Modifier'),
            ),
          ],
        ),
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
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodyMd.copyWith(color: scheme.onSurfaceVariant),
        ),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: valueStyle.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
