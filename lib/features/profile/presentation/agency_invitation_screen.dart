import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'profile_widgets.dart';

/// Invitation à rejoindre une agence (maquette Stitch :
/// « Invitation d'agence »).
///
/// Démonstration : l'acceptation et le refus sont simulés.
class AgencyInvitationScreen extends StatelessWidget {
  const AgencyInvitationScreen({super.key});

  Future<void> _decline(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Refuser l’invitation ?'),
        content: const Text(
          'Vous pourrez rejoindre une agence plus tard depuis vos '
          'paramètres.',
        ),
        actions: [
          TextButton(
            key: const ValueKey('agency_invitation_decline_cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const ValueKey('agency_invitation_decline_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Refuser'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Invitation refusée')),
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
            title: 'Invitation d’agence',
            backKey: ValueKey('agency_invitation_back'),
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
                  Text(
                    'Rejoindre une agence',
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Une agence immobilière vous invite à collaborer sur son '
                    'espace professionnel MI CASA.',
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurfaceVariant,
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                              child: Text(
                                'EI',
                                style: AppTypography.titleMd.copyWith(
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'Estuaire Immo',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.titleMd.copyWith(
                                            color: scheme.onSurface,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Icon(
                                        Icons.verified,
                                        size: 16,
                                        color: scheme.primary,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Vérifiée · Libreville, Gabon',
                                    style: AppTypography.labelSm.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Divider(height: 1, color: scheme.outlineVariant),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Rôle proposé',
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Agent immobilier',
                          style: AppTypography.labelLg.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Vous pourrez publier des annonces au nom de '
                          'l’agence et répondre aux demandes des clients.',
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Invité par Nadia Koumba · 10 déc. 2026',
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              text: 'Adresse e-mail différente\n',
                              style: AppTypography.labelMd.copyWith(
                                color: scheme.onSurface,
                              ),
                              children: [
                                TextSpan(
                                  text:
                                      'Invitation envoyée à '
                                      'marc.pro@estuaire.ga, alors que votre '
                                      'compte utilise marc.nzamba@gmail.com.',
                                  style: AppTypography.bodyMd.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    key: const ValueKey('agency_invitation_accept'),
                    onPressed: null,
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Accepter'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton(
                    key: const ValueKey('agency_invitation_decline'),
                    onPressed: () => _decline(context),
                    child: const Text('Refuser'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Connectez-vous avec l’adresse invitée pour accepter.',
                    textAlign: TextAlign.center,
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurfaceVariant,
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
