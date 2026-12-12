import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Dialogue de confirmation de blocage (maquette Stitch :
/// « Bloquer cet utilisateur ? »), centré sur la discussion.
Future<void> showBlockUserDialog(
  BuildContext context, {
  required String userName,
  required VoidCallback onBlocked,
  required VoidCallback onReport,
}) {
  final scheme = Theme.of(context).colorScheme;

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xxl),
      ),
      contentPadding: const EdgeInsets.all(AppSpacing.lg),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.error.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.block, size: 28, color: scheme.error),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Bloquer cet utilisateur ?',
            textAlign: TextAlign.center,
            style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '$userName ne pourra plus vous envoyer de messages ni vous '
            'contacter depuis vos annonces. Vous pourrez lever le blocage '
            'à tout moment dans vos paramètres.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const ValueKey('block_confirm'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onBlocked();
              },
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
              ),
              child: const Text('Bloquer'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              key: const ValueKey('block_cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.onSurface,
                backgroundColor: AppColors.surfaceWhite,
                side: BorderSide(color: scheme.outlineVariant),
                minimumSize: const Size.fromHeight(48),
                textStyle: AppTypography.labelLg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
              ),
              child: const Text('Annuler'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            key: const ValueKey('block_report_too'),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              onReport();
            },
            style: TextButton.styleFrom(
              foregroundColor: scheme.error,
              textStyle: AppTypography.labelMd,
            ),
            icon: const Icon(Icons.flag_outlined, size: 16),
            label: const Text('Signaler aussi'),
          ),
        ],
      ),
    ),
  );
}
