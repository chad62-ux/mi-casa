import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_switch.dart';
import 'alert_frequency_sheet.dart';

/// Dialogue « Enregistrer la recherche » (maquette Stitch), centré sur les
/// résultats. Renvoie `true` si la recherche est enregistrée.
Future<bool?> showSaveSearchDialog(
  BuildContext context, {
  required List<String> criteria,
  required String initialName,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) =>
        _SaveSearchDialog(criteria: criteria, initialName: initialName),
  );
}

class _SaveSearchDialog extends StatefulWidget {
  const _SaveSearchDialog({required this.criteria, required this.initialName});

  final List<String> criteria;
  final String initialName;

  @override
  State<_SaveSearchDialog> createState() => _SaveSearchDialogState();
}

class _SaveSearchDialogState extends State<_SaveSearchDialog> {
  late final TextEditingController _nameController = TextEditingController(
    text: widget.initialName,
  );
  bool _alert = true;
  String _frequency = 'Immédiat';

  Future<void> _openFrequency() async {
    final result = await showAlertFrequencySheet(
      context,
      initialFrequency: _frequency,
    );
    if (result != null && mounted) {
      setState(() => _frequency = result);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageMargin,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.bookmark_add_outlined,
                    size: 20,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Enregistrer la recherche',
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Material(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  shape: const CircleBorder(),
                  child: InkWell(
                    key: const ValueKey('save_search_close'),
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(false),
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
            Text(
              'Critères inclus',
              style: AppTypography.labelSm.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final criterion in widget.criteria)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      criterion,
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Nom de la recherche',
              style: AppTypography.labelMd.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              key: const ValueKey('save_search_name'),
              controller: _nameController,
              style: AppTypography.bodyMd.copyWith(color: scheme.onSurface),
              decoration: const InputDecoration(
                hintText: 'Ex. : Villa Sablière 4 ch.',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Material(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: InkWell(
                key: const ValueKey('save_search_alert_card'),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                onTap: _openFrequency,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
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
                              'M’alerter',
                              style: AppTypography.labelMd.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              _frequency == 'Immédiat'
                                  ? 'Recevoir une alerte dès qu’un nouveau bien '
                                        'correspond'
                                  : 'Fréquence : $_frequency',
                              style: AppTypography.labelSm.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      AppSwitch(
                        key: const ValueKey('save_search_alert'),
                        value: _alert,
                        onChanged: (value) => setState(() => _alert = value),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const ValueKey('save_search_submit'),
              onPressed: () {
                if (_nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nommez votre recherche')),
                  );
                  return;
                }
                Navigator.of(context).pop(true);
              },
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Enregistrer'),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextButton(
              key: const ValueKey('save_search_cancel'),
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(
                foregroundColor: scheme.onSurfaceVariant,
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
