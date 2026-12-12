import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'delete_account_screen.dart';
import 'profile_widgets.dart';

/// Écran « Centre de confidentialité » (maquette Stitch).
class PrivacyCenterScreen extends StatefulWidget {
  const PrivacyCenterScreen({super.key, this.onDeleted});

  final VoidCallback? onDeleted;

  @override
  State<PrivacyCenterScreen> createState() => _PrivacyCenterScreenState();
}

class _PrivacyCenterScreenState extends State<PrivacyCenterScreen> {
  bool _analytics = false;

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _openDelete() {
    final onDeleted = widget.onDeleted;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DeleteAccountScreen(
          onDeleted: onDeleted ?? () => Navigator.of(context).pop(),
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
            title: 'Confidentialité',
            backKey: ValueKey('privacy_back'),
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
                    'Résumé de vos données',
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
                        _dataRow(
                          icon: Icons.person_outline,
                          title: 'Profil & identité',
                          description:
                              'Nom, numéro de téléphone, ville et pièces KYC '
                              'vérifiées.',
                        ),
                        Divider(height: 1, color: scheme.outlineVariant),
                        _dataRow(
                          icon: Icons.home_work_outlined,
                          title: 'Annonces & recherches',
                          description:
                              'Biens publiés, favoris et alertes immobilières '
                              'enregistrées.',
                        ),
                        Divider(height: 1, color: scheme.outlineVariant),
                        _dataRow(
                          icon: Icons.receipt_long_outlined,
                          title: 'Échanges & paiements',
                          description:
                              'Historique des discussions et reçus Mobile '
                              'Money.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Mesure d’audience',
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Désactiver les statistiques',
                                style: AppTypography.labelMd.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _analytics
                                    ? 'Collecte analytique désactivée sur cet '
                                          'appareil.'
                                    : 'Statistiques d’usage anonymes activées.',
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          key: const ValueKey('privacy_analytics'),
                          value: !_analytics,
                          onChanged: (v) => setState(() => _analytics = !v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Vos droits',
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
                        _rightRow(
                          key: const ValueKey('privacy_export'),
                          icon: Icons.download_outlined,
                          label: 'Exporter mes données',
                          onTap: () => _message(
                            'Export en préparation — vous recevrez un e-mail '
                            'sous 48 h',
                          ),
                        ),
                        Divider(height: 1, color: scheme.outlineVariant),
                        _rightRow(
                          key: const ValueKey('privacy_delete'),
                          icon: Icons.delete_forever_outlined,
                          label: 'Supprimer mon compte',
                          destructive: true,
                          onTap: _openDelete,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          size: 22,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Protection des données (DPO)',
                                style: AppTypography.labelMd.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                              GestureDetector(
                                key: const ValueKey('privacy_dpo_email'),
                                onTap: () {
                                  launchUrl(
                                    Uri.parse(
                                      'mailto:privacy@micasa.ga'
                                      '?subject=MI%20CASA%20—%20Confidentialité',
                                    ),
                                  );
                                },
                                child: Text(
                                  'privacy@micasa.ga · Réponse sous 48 h',
                                  style: AppTypography.labelSm.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    decoration: TextDecoration.underline,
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _dataRow({
    required IconData icon,
    required String title,
    required String description,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: scheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.labelMd.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: AppTypography.labelSm.copyWith(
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

  Widget _rightRow({
    required Key key,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool destructive = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final color = destructive ? scheme.error : scheme.onSurface;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: key,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: destructive ? scheme.error : scheme.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.labelMd.copyWith(color: color),
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: destructive ? scheme.error : scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
