import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../data/demo_listings.dart';

class _CityOption {
  const _CityOption(this.name, this.count, {this.isAll = false});

  final String name;
  final int count;
  final bool isAll;
}

/// Compteurs réels calculés depuis les données démo.
List<_CityOption> get _cities {
  int countOf(String city) =>
      demoListings.where((listing) => listing.city == city).length;
  return [
    const _CityOption('Tout le Gabon', 0, isAll: true),
    _CityOption('Libreville', countOf('Libreville')),
    _CityOption('Akanda', countOf('Akanda')),
    _CityOption('Port-Gentil', countOf('Port-Gentil')),
    _CityOption('Owendo', countOf('Owendo')),
    _CityOption('Franceville', countOf('Franceville')),
    _CityOption('Lambaréné', countOf('Lambaréné')),
  ];
}

/// Où cherchez-vous ? (maquette Stitch : sélection de ville de démarrage).
///
/// Renvoie la ville choisie via « Continuer ».
class OuCherchezVousScreen extends StatefulWidget {
  const OuCherchezVousScreen({super.key, this.initialCity = 'Libreville'});

  final String initialCity;

  @override
  State<OuCherchezVousScreen> createState() => _OuCherchezVousScreenState();
}

class _OuCherchezVousScreenState extends State<OuCherchezVousScreen> {
  late String _selected = widget.initialCity;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surfaceContainerHighest,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.lg,
              AppSpacing.pageMargin,
              AppSpacing.lg,
            ),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.location_on_outlined,
                      size: 20,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          'Où cherchez-vous ?',
                          style: AppTypography.headlineMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('ou_close'),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, size: 20),
                        tooltip: 'Fermer',
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Sélectionnez votre ville pour personnaliser les '
                    'annonces affichées dès l’accueil.',
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Material(
                      color: AppColors.accentGoldSoft,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      child: InkWell(
                        key: const ValueKey('ou_my_location'),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        onTap: () => setState(() => _selected = 'Libreville'),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.my_location,
                                size: 16,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Flexible(
                                child: Text(
                                  'Utiliser ma position actuelle',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelMd.copyWith(
                                    color: AppColors.onAccentGold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < _cities.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.xs),
                    _cityRow(context, _cities[i]),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    key: const ValueKey('ou_continue'),
                    onPressed: () => Navigator.of(context).pop(_selected),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Continuer'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cityRow(BuildContext context, _CityOption city) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _selected == city.name;

    return Semantics(
      selected: selected,
      button: true,
      label: city.name,
      child: Material(
        color: selected ? scheme.primaryContainer : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          key: ValueKey('ou_city_${city.name}'),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () => setState(() => _selected = city.name),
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
                Icon(
                  city.isAll
                      ? Icons.public
                      : city.name == 'Libreville'
                      ? Icons.location_city_outlined
                      : Icons.location_on_outlined,
                  size: 20,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        city.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMd.copyWith(
                          color: selected
                              ? scheme.onPrimaryContainer
                              : scheme.onSurface,
                        ),
                      ),
                      Text(
                        city.isAll
                            ? 'Toutes les villes disponibles'
                            : '${city.count} biens',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm.copyWith(
                          color: selected
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected ? Icons.check_circle : Icons.radio_button_unchecked,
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
