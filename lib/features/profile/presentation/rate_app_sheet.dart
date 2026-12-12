import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_toast.dart';

/// Feuille « Noter MI CASA » (maquette Stitch : « Noter MI CASA »).
///
/// Démonstration : l'avis est simulé (aucun lien Play Store pour le moment).
Future<void> showRateAppSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => const _RateAppSheet(),
  );
}

class _RateAppSheet extends StatefulWidget {
  const _RateAppSheet();

  @override
  State<_RateAppSheet> createState() => _RateAppSheetState();
}

class _RateAppSheetState extends State<_RateAppSheet> {
  int _rating = 0;

  static const _labels = [
    'Touchez une étoile pour noter',
    'Moyen · 1 / 5',
    'Passable · 2 / 5',
    'Bien · 3 / 5',
    'Très bien · 4 / 5',
    'Excellent · 5 / 5',
  ];

  void _submit() {
    showAppToast(
      context,
      'Merci pour votre avis !',
      type: AppToastType.success,
    );
    Navigator.of(context).pop();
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
        AppSpacing.lg,
        AppSpacing.pageMargin,
        AppSpacing.lg,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accentGoldSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.star,
                    size: 30,
                    color: AppColors.onAccentGold,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'MI CASA vous plaît ?',
                textAlign: TextAlign.center,
                style: AppTypography.headlineMd.copyWith(
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Votre avis aide les acheteurs et propriétaires au Gabon à '
                'découvrir l’application.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      key: ValueKey('rate_star_$i'),
                      onPressed: () => setState(() => _rating = i),
                      icon: Icon(
                        i <= _rating ? Icons.star : Icons.star_border,
                        size: 36,
                        color: i <= _rating
                            ? AppColors.accentGold
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              Text(
                _labels[_rating],
                textAlign: TextAlign.center,
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.onAccentGold,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                key: const ValueKey('rate_submit'),
                onPressed: _rating > 0 ? _submit : null,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: const Text('Donner mon avis'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                key: const ValueKey('rate_later'),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Pas maintenant'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
