import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../profile/presentation/profile_widgets.dart';
import '../../publishing/domain/boost_plan.dart';
import '../../publishing/presentation/payment_screen.dart';
import '../../publishing/presentation/payment_status_screen.dart';
import '../../publishing/presentation/subscription_renewal_failed_screen.dart';
import '../../search/data/demo_listings.dart';
import 'account_suspended_screen.dart';
import 'listing_not_found_screen.dart';
import 'maintenance_screen.dart';
import 'offline_screen.dart';
import 'server_error_screen.dart';
import 'update_available_screen.dart';

/// Point d'entrée de démonstration vers les écrans d'état de l'application.
///
/// Ces écrans sont normalement déclenchés par le réseau, les versions de
/// l'application ou la modération ; ce hub permet de les vérifier en recette.
class DemoStatesScreen extends StatelessWidget {
  const DemoStatesScreen({super.key});

  static const _states = [
    (
      title: 'Hors connexion',
      subtitle: 'Réseau indisponible, cache consultable',
      icon: Icons.wifi_off_rounded,
      builder: _buildOffline,
    ),
    (
      title: 'Maintenance',
      subtitle: 'Mise à jour planifiée, retour estimé',
      icon: Icons.engineering_outlined,
      builder: _buildMaintenance,
    ),
    (
      title: 'Mise à jour disponible',
      subtitle: 'Nouvelle version 1.2.0',
      icon: Icons.system_update_alt,
      builder: _buildUpdate,
    ),
    (
      title: 'Erreur serveur',
      subtitle: 'Erreur 500 avec référence de suivi',
      icon: Icons.cloud_off_outlined,
      builder: _buildServer,
    ),
    (
      title: 'Annonce introuvable',
      subtitle: 'Bien retiré ou déjà loué',
      icon: Icons.home_work_outlined,
      builder: _buildNotFound,
    ),
    (
      title: 'Compte suspendu',
      subtitle: 'Accès restreint pendant vérification',
      icon: Icons.shield_outlined,
      builder: _buildSuspended,
    ),
  ];

  static Widget _buildOffline() => const OfflineScreen();
  static Widget _buildMaintenance() => const MaintenanceScreen();
  static Widget _buildUpdate() => const UpdateAvailableScreen();
  static Widget _buildServer() => const ServerErrorScreen();
  static Widget _buildNotFound() => const ListingNotFoundScreen();
  static Widget _buildSuspended() => const AccountSuspendedScreen();

  /// Variantes d'échec du paiement (démonstration), mêmes données que le
  /// parcours de boost « Villa La Sablière » des maquettes Stitch.
  static const _paymentStates = [
    (
      title: 'Échec du paiement',
      subtitle: 'Solde Airtel Money insuffisant',
      icon: Icons.error_outline,
      outcome: PaymentOutcome.insufficientBalance,
      renewalFailure: false,
    ),
    (
      title: 'Paiement non confirmé',
      subtitle: 'Demande expirée ou annulée, aucun débit',
      icon: Icons.schedule,
      outcome: PaymentOutcome.unconfirmed,
      renewalFailure: false,
    ),
    (
      title: 'Paiement en cours de vérification',
      subtitle: 'Délai dépassé, actualisation du statut',
      icon: Icons.hourglass_top,
      outcome: PaymentOutcome.verifyingTimeout,
      renewalFailure: false,
    ),
    (
      title: 'Échec du renouvellement d’abonnement',
      subtitle: 'Pack Agence Pro en souffrance',
      icon: Icons.event_busy_outlined,
      outcome: PaymentOutcome.success,
      renewalFailure: true,
    ),
  ];

  static Widget _buildPayment(PaymentOutcome outcome) {
    return PaymentStatusScreen(
      listing: demoListings.first,
      plan: BoostPlan.plans.first,
      operator: MobileOperator.airtel,
      phoneFull: '+241 077 45 12 89',
      outcome: outcome,
    );
  }

  static Widget _buildPaymentState(
    ({
      String title,
      String subtitle,
      IconData icon,
      PaymentOutcome outcome,
      bool renewalFailure,
    })
    entry,
  ) {
    if (entry.renewalFailure) {
      return const SubscriptionRenewalFailedScreen();
    }
    return _buildPayment(entry.outcome);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'États de l’application',
            backKey: ValueKey('demo_states_back'),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Aperçu des écrans système (démo).',
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < _states.length; i++) ...[
                          if (i > 0)
                            Divider(height: 1, color: scheme.outlineVariant),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              key: ValueKey('demo_state_$i'),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => Stack(
                                      children: [
                                        _states[i].builder(),
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: SafeArea(
                                            child: Material(
                                              color: scheme
                                                  .surfaceContainerHighest,
                                              shape: const CircleBorder(),
                                              child: IconButton(
                                                key: ValueKey(
                                                  'demo_state_close_$i',
                                                ),
                                                tooltip: 'Fermer',
                                                onPressed: () =>
                                                    Navigator.of(context).pop(),
                                                icon: Icon(
                                                  Icons.close,
                                                  size: 20,
                                                  color: scheme.onSurface,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.md,
                                        ),
                                      ),
                                      child: Icon(
                                        _states[i].icon,
                                        size: 20,
                                        color: scheme.primary,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _states[i].title,
                                            style: AppTypography.labelMd
                                                .copyWith(
                                                  color: scheme.onSurface,
                                                ),
                                          ),
                                          Text(
                                            _states[i].subtitle,
                                            style: AppTypography.labelSm
                                                .copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right,
                                      size: 18,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Paiements',
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < _paymentStates.length; i++) ...[
                          if (i > 0)
                            Divider(height: 1, color: scheme.outlineVariant),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              key: ValueKey('demo_payment_$i'),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        _buildPaymentState(_paymentStates[i]),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.md,
                                        ),
                                      ),
                                      child: Icon(
                                        _paymentStates[i].icon,
                                        size: 20,
                                        color: scheme.primary,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _paymentStates[i].title,
                                            style: AppTypography.labelMd
                                                .copyWith(
                                                  color: scheme.onSurface,
                                                ),
                                          ),
                                          Text(
                                            _paymentStates[i].subtitle,
                                            style: AppTypography.labelSm
                                                .copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right,
                                      size: 18,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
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
}
