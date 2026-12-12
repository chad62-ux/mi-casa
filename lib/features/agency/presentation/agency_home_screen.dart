import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../profile/presentation/agency_profile_screen.dart';
import '../../publishing/presentation/subscription_screen.dart';
import '../data/agency_demo.dart';
import 'agency_members_screen.dart';
import 'agency_verification_screen.dart';
import 'edit_agency_screen.dart';

/// Écran « Mon agence » (maquette Stitch).
class AgencyHomeScreen extends StatefulWidget {
  const AgencyHomeScreen({super.key});

  @override
  State<AgencyHomeScreen> createState() => _AgencyHomeScreenState();
}

class _AgencyHomeScreenState extends State<AgencyHomeScreen> {
  void _push(BuildContext context, Widget screen) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen)).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                CircleIconButton(
                  key: const ValueKey('agency_back'),
                  icon: Icons.arrow_back,
                  tooltip: 'Retour',
                  size: 40,
                  iconSize: 20,
                  backgroundColor: scheme.surfaceContainerHighest,
                  foregroundColor: scheme.onSurfaceVariant,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Mon agence',
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                TextButton(
                  key: const ValueKey('agency_edit'),
                  onPressed: () => _push(context, const EditAgencyScreen()),
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.primary,
                    textStyle: AppTypography.labelMd,
                  ),
                  child: const Text('Éditer'),
                ),
              ],
            ),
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
                        Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.deepGreen,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.lg,
                                ),
                              ),
                              child: Text(
                                demoAgencyInitials,
                                style: AppTypography.titleMd.copyWith(
                                  color: AppColors.accentGold,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    demoAgencyName,
                                    key: const ValueKey('agency_name'),
                                    style: AppTypography.titleMd.copyWith(
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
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
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.hourglass_top,
                                          size: 14,
                                          color: AppColors.onAccentGold,
                                        ),
                                        const SizedBox(width: 2),
                                        Flexible(
                                          child: Text(
                                            'En cours',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.labelSm
                                                .copyWith(
                                                  color: AppColors.onAccentGold,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          demoAgencyDescription,
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _InfoLine(
                          icon: Icons.location_on_outlined,
                          label: demoAgencyCity,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        _InfoLine(
                          icon: Icons.call_outlined,
                          label: demoAgencyPhone,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        _InfoLine(
                          icon: Icons.mail_outline,
                          label: demoAgencyEmail,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.accentGoldSoft,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: AppColors.accentGold.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.hourglass_top,
                          size: 20,
                          color: AppColors.onAccentGold,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Vérification en cours',
                                style: AppTypography.labelLg.copyWith(
                                  color: AppColors.onAccentGold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Vos pièces justificatives sont en cours '
                                'd’examen (délai estimé 24–48 h).',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.onAccentGold,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              TextButton(
                                key: const ValueKey('agency_follow_kyc'),
                                onPressed: () => _push(
                                  context,
                                  const AgencyVerificationScreen(),
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.onAccentGold,
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 32),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  textStyle: AppTypography.labelSm.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                child: const Text('Suivre le dossier →'),
                              ),
                            ],
                          ),
                        ),
                      ],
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
                        _MenuRow(
                          key: const ValueKey('agency_members'),
                          icon: Icons.group_outlined,
                          label: 'Membres',
                          trailing:
                              '${demoAgencyMembers.where((m) => m.status == 'Actif').length} agents actifs',
                          onTap: () =>
                              _push(context, const AgencyMembersScreen()),
                        ),
                        Divider(height: 1, color: scheme.outlineVariant),
                        _MenuRow(
                          key: const ValueKey('agency_verification'),
                          icon: Icons.verified_user_outlined,
                          label: 'Vérification',
                          trailing: 'En cours',
                          onTap: () =>
                              _push(context, const AgencyVerificationScreen()),
                        ),
                        Divider(height: 1, color: scheme.outlineVariant),
                        _MenuRow(
                          key: const ValueKey('agency_subscription'),
                          icon: Icons.workspace_premium_outlined,
                          label: 'Abonnement',
                          trailing: 'Pack Pro · Actif',
                          onTap: () =>
                              _push(context, const SubscriptionScreen()),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  OutlinedButton.icon(
                    key: const ValueKey('agency_edit_outline'),
                    onPressed: () => _push(context, const EditAgencyScreen()),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      foregroundColor: scheme.onSurface,
                      side: BorderSide(color: scheme.outlineVariant),
                      textStyle: AppTypography.labelLg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    label: const Text('Modifier l’agence'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    key: const ValueKey('agency_public_profile'),
                    onPressed: () =>
                        _push(context, const AgencyProfileScreen()),
                    style: TextButton.styleFrom(
                      foregroundColor: scheme.primary,
                      textStyle: AppTypography.labelMd,
                    ),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: const Text('Voir mon profil public'),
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

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            label,
            style: AppTypography.labelMd.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.labelMd.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Text(
                trailing,
                style: AppTypography.labelSm.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
