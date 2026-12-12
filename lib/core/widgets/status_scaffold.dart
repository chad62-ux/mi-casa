import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_logo.dart';

/// Gabarit commun des écrans d'état (hors ligne, maintenance, erreur, etc.).
///
/// Reprend la composition Stitch : marque centrée, pastille d'icône, titre,
/// message, blocs d'informations puis actions en pied de page.
class StatusScaffold extends StatelessWidget {
  const StatusScaffold({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.badge,
    this.badgeColor,
    this.details = const [],
    this.primaryLabel,
    this.onPrimary,
    this.primaryKey,
    this.secondaryLabel,
    this.onSecondary,
    this.secondaryKey,
    this.tertiaryLabel,
    this.onTertiary,
    this.tertiaryKey,
    this.footnote,
    this.footnoteIcon = Icons.cloud_done_outlined,
    this.showBrand = true,
  });

  final IconData icon;
  final String title;
  final String message;

  /// Petite étiquette d'état au-dessus du titre (ex. « Hors ligne »).
  final String? badge;
  final Color? badgeColor;

  /// Blocs libres insérés entre le message et les actions.
  final List<Widget> details;

  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final Key? primaryKey;

  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final Key? secondaryKey;

  final String? tertiaryLabel;
  final VoidCallback? onTertiary;
  final Key? tertiaryKey;

  final String? footnote;
  final IconData footnoteIcon;
  final bool showBrand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.lg,
              AppSpacing.pageMargin,
              AppSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (showBrand) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.deepGreen,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: const AppLogo(
                            size: 16,
                            color: AppColors.accentGold,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'MI CASA',
                          style: AppTypography.labelLg.copyWith(
                            color: scheme.primary,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                  Center(
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 36, color: scheme.primary),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (badge != null) ...[
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: (badgeColor ?? AppColors.accentGold)
                              .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          border: Border.all(
                            color: badgeColor ?? AppColors.accentGold,
                          ),
                        ),
                        child: Text(
                          badge!,
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (details.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    ...details,
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  if (primaryLabel != null)
                    FilledButton(
                      key: primaryKey,
                      onPressed: onPrimary,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        textStyle: AppTypography.labelLg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: Text(primaryLabel!),
                    ),
                  if (secondaryLabel != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton(
                      key: secondaryKey,
                      onPressed: onSecondary,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: scheme.onSurface,
                        side: BorderSide(color: scheme.outlineVariant),
                        textStyle: AppTypography.labelLg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: Text(secondaryLabel!),
                    ),
                  ],
                  if (tertiaryLabel != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    TextButton(
                      key: tertiaryKey,
                      onPressed: onTertiary,
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.onSurfaceVariant,
                        textStyle: AppTypography.labelMd,
                      ),
                      child: Text(tertiaryLabel!),
                    ),
                  ],
                  if (footnote != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          footnoteIcon,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            footnote!,
                            textAlign: TextAlign.center,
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
          ),
        ),
      ),
    );
  }
}

/// Carte d'information utilisée par les écrans d'état.
class StatusInfoCard extends StatelessWidget {
  const StatusInfoCard({
    super.key,
    this.title,
    required this.children,
    this.icon,
  });

  final String? title;
  final IconData? icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: scheme.primary),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(
                  child: Text(
                    title!,
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          ...children,
        ],
      ),
    );
  }
}

/// Ligne libellé / valeur des cartes d'état.
class StatusInfoRow extends StatelessWidget {
  const StatusInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.trailing,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: scheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMd.copyWith(color: scheme.onSurface),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (trailing != null)
            trailing!
          else
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: AppTypography.labelMd.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
