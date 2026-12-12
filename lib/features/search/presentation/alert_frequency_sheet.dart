import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

const _options = <(String, String)>[
  ('Immédiat', 'Dès qu’un nouveau bien correspondant est publié'),
  ('Quotidien', 'Un résumé chaque matin à 09h00'),
  ('Hebdomadaire', 'Un récapitulatif chaque lundi matin'),
];

/// Feuille « Fréquence des alertes » (maquette Stitch), ouverte depuis
/// l'enregistrement d'une recherche. Renvoie la fréquence choisie.
Future<String?> showAlertFrequencySheet(
  BuildContext context, {
  String initialFrequency = 'Immédiat',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    builder: (_) => _AlertFrequencySheet(initial: initialFrequency),
  );
}

class _AlertFrequencySheet extends StatefulWidget {
  const _AlertFrequencySheet({required this.initial});

  final String initial;

  @override
  State<_AlertFrequencySheet> createState() => _AlertFrequencySheetState();
}

class _AlertFrequencySheetState extends State<_AlertFrequencySheet> {
  late String _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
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
              children: [
                Expanded(
                  child: Text(
                    'Fréquence des alertes',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Material(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  shape: const CircleBorder(),
                  child: InkWell(
                    key: const ValueKey('alert_frequency_close'),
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
            for (var i = 0; i < _options.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.xs),
              _optionRow(context, _options[i]),
            ],
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 16, color: scheme.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Maximum une notification push par jour et par '
                      'recherche enregistrée pour éviter toute surcharge.',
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
              key: const ValueKey('alert_frequency_save'),
              onPressed: () => Navigator.of(context).pop(_selected),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _optionRow(BuildContext context, (String, String) option) {
    final scheme = Theme.of(context).colorScheme;
    final (label, description) = option;
    final selected = _selected == label;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: Material(
        color: selected ? scheme.primaryContainer : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          key: ValueKey('alert_frequency_$label'),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () => setState(() => _selected = label),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTypography.labelLg.copyWith(
                          color: selected
                              ? scheme.onPrimaryContainer
                              : scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        description,
                        style: AppTypography.labelSm.copyWith(
                          color: selected
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 20,
                  color: selected ? scheme.primary : scheme.outlineVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
