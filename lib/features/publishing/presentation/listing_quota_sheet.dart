import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Feuille « Limite atteinte » (maquette Stitch), affichée quand le quota
/// d'annonces actives du forfait est atteint.
Future<void> showListingQuotaSheet(
  BuildContext context, {
  required int activeCount,
  required int limit,
  required VoidCallback onViewPremium,
  required VoidCallback onArchive,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _QuotaSheet(
      activeCount: activeCount,
      limit: limit,
      onViewPremium: () {
        Navigator.of(sheetContext).pop();
        onViewPremium();
      },
      onArchive: () {
        Navigator.of(sheetContext).pop();
        onArchive();
      },
    ),
  );
}

class _QuotaSheet extends StatelessWidget {
  const _QuotaSheet({
    required this.activeCount,
    required this.limit,
    required this.onViewPremium,
    required this.onArchive,
  });

  final int activeCount;
  final int limit;
  final VoidCallback onViewPremium;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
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
            Align(
              alignment: Alignment.centerRight,
              child: Material(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                shape: const CircleBorder(),
                child: InkWell(
                  key: const ValueKey('quota_close'),
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pop(),
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(Icons.close, size: 20),
                  ),
                ),
              ),
            ),
            Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accentGoldSoft,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accentGold),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_outlined,
                    size: 28,
                    color: AppColors.onAccentGold,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  key: const ValueKey('quota_pill'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentGoldSoft,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(
                      color: AppColors.accentGold.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    '$activeCount / $limit annonces actives',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onAccentGold,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Limite atteinte',
                  style: AppTypography.headlineMd.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Vous avez atteint le plafond de $limit annonces actives '
                  'sur votre forfait actuel. Archivez une annonce ou passez '
                  'à une offre premium pour publier sans limite.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMd.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              key: const ValueKey('quota_premium'),
              onPressed: onViewPremium,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.deepGreen,
                foregroundColor: AppColors.onDeepGreen,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
              ),
              icon: const Icon(
                Icons.workspace_premium_outlined,
                size: 20,
                color: AppColors.accentGold,
              ),
              label: const Text('Voir les offres premium'),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              key: const ValueKey('quota_archive'),
              onPressed: onArchive,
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
              icon: Icon(
                Icons.archive_outlined,
                size: 20,
                color: scheme.primary,
              ),
              label: const Text('Archiver une annonce'),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextButton(
              key: const ValueKey('quota_cancel'),
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: scheme.onSurfaceVariant,
                minimumSize: const Size.fromHeight(44),
                textStyle: AppTypography.labelMd,
              ),
              child: const Text('Annuler'),
            ),
          ],
        ),
      ),
    );
  }
}
