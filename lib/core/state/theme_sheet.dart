import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'theme_controller.dart';

/// Feuille « Thème de l'application » (maquette Stitch).
Future<void> showThemeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => const _ThemeSheet(),
  );
}

class _ThemeSheet extends StatefulWidget {
  const _ThemeSheet();

  @override
  State<_ThemeSheet> createState() => _ThemeSheetState();
}

class _ThemeSheetState extends State<_ThemeSheet> {
  ThemeMode _selected = ThemeController.instance.mode;

  void _apply() {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    if (_selected != ThemeMode.light) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Le thème sombre sera disponible dans une prochaine mise à jour',
          ),
        ),
      );
      return;
    }
    ThemeController.instance.setMode(_selected);
    messenger.showSnackBar(
      const SnackBar(content: Text('Thème clair appliqué')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xxl),
        ),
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
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Thème',
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('theme_close'),
                  tooltip: 'Fermer',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 22),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Choisissez l’apparence de MI CASA.',
              style: AppTypography.bodyMd.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _option(
              mode: ThemeMode.light,
              icon: Icons.light_mode_outlined,
              label: 'Clair',
            ),
            const SizedBox(height: AppSpacing.sm),
            _option(
              mode: ThemeMode.dark,
              icon: Icons.dark_mode_outlined,
              label: 'Sombre',
              comingSoon: true,
            ),
            const SizedBox(height: AppSpacing.sm),
            _option(
              mode: ThemeMode.system,
              icon: Icons.brightness_auto_outlined,
              label: 'Automatique',
              comingSoon: true,
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.contrast,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'L’option Automatique suit les réglages d’affichage de '
                      'votre appareil.',
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const ValueKey('theme_apply'),
              onPressed: _apply,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                textStyle: AppTypography.labelLg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: const Text('Appliquer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option({
    required ThemeMode mode,
    required IconData icon,
    required String label,
    bool comingSoon = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _selected == mode;

    return Material(
      color: selected ? scheme.primaryContainer : AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        key: ValueKey('theme_${mode.name}'),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        // Options « Bientôt » non sélectionnables : pas de faux choix en démo.
        onTap: comingSoon ? null : () => setState(() => _selected = mode),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 22,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.labelLg.copyWith(
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurface,
                  ),
                ),
              ),
              if (comingSoon)
                Container(
                  margin: const EdgeInsets.only(right: AppSpacing.sm),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    'Bientôt',
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 22,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
