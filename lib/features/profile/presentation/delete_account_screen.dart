import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'profile_widgets.dart';

/// Suppression de compte (maquette Stitch : « Supprimer mon compte »).
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key, required this.onDeleted});

  /// Appelé après confirmation définitive (retour à l'écran Bienvenue).
  final VoidCallback onDeleted;

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _confirmController = TextEditingController();

  static const _consequences = [
    'Suppression définitive de votre profil, favoris et conversations.',
    'Retrait immédiat de toutes vos annonces en ligne.',
    'Perte des boosts et abonnements actifs sans remboursement.',
  ];

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _confirmDeletion() async {
    if (_confirmController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saisissez votre mot de passe ou code')),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer définitivement ?'),
        content: const Text(
          'Votre compte et vos données seront définitivement supprimés. '
          'Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const ValueKey('delete_final_confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) widget.onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Supprimer mon compte',
            backKey: ValueKey('delete_back'),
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
                      color: scheme.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.error),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.warning_amber,
                              size: 20,
                              color: scheme.error,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Action définitive et irréversible',
                                style: AppTypography.labelLg.copyWith(
                                  color: scheme.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (final text in _consequences) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.close, size: 16, color: scheme.error),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  text,
                                  style: AppTypography.bodyMd.copyWith(
                                    color: scheme.onSurface,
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
                  const SizedBox(height: AppSpacing.lg),
                  PasswordVisibilityField(
                    label: 'Mot de passe ou code OTP',
                    controller: _confirmController,
                    hintText: 'Saisissez votre mot de passe ou code',
                    fieldKey: const ValueKey('delete_password'),
                    toggleKey: const ValueKey('delete_password_toggle'),
                    focusedBorderColor: scheme.error,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Confirmez votre identité avant de finaliser la '
                    'suppression.',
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
                    key: const ValueKey('delete_submit'),
                    onPressed: _confirmDeletion,
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.error,
                      foregroundColor: scheme.onError,
                    ),
                    child: const Text('Supprimer définitivement'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton(
                    key: const ValueKey('delete_cancel'),
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: scheme.onSurface,
                      backgroundColor: AppColors.surfaceWhite,
                      side: BorderSide(color: scheme.outlineVariant),
                      minimumSize: const Size.fromHeight(52),
                      textStyle: AppTypography.labelLg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: const Text('Annuler'),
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
