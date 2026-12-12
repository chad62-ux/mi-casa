import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../data/demo_listings.dart';

class _Neighborhood {
  const _Neighborhood(this.name, this.count);

  final String name;
  final int count;
}

/// Quartiers réellement présents dans les données démo, compteurs calculés
/// depuis demoListings (aucun chiffre fictif affiché).
List<(String, List<_Neighborhood>)> get _groups {
  int countOf(String neighborhood) => demoListings
      .where((listing) => listing.neighborhood == neighborhood)
      .length;
  _Neighborhood n(String name) => _Neighborhood(name, countOf(name));

  return [
    ('Libreville', [n('Sablière'), n('Batterie IV'), n('Centre-ville')]),
    ('Akanda', [n('Angondjé')]),
    ('Port-Gentil', [n('Balise'), n('Mandji')]),
    ('Owendo', [n('Alénakiri'), n('Port d’Owendo')]),
    ('Franceville', [n('Mvengué')]),
    ('Lambaréné', [n('Centre-ville')]),
  ];
}

int _countOf(String name) {
  for (final (_, neighborhoods) in _groups) {
    for (final neighborhood in neighborhoods) {
      if (neighborhood.name == name) return neighborhood.count;
    }
  }
  return 0;
}

/// Feuille de sélection multiple de quartiers (maquette Stitch :
/// « Quartiers — Sélection multiple »). Renvoie la sélection ou null.
Future<Set<String>?> showNeighborhoodsSheet(
  BuildContext context, {
  required Set<String> initialSelected,
}) {
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    builder: (_) => _NeighborhoodsSheet(initialSelected: initialSelected),
  );
}

class _NeighborhoodsSheet extends StatefulWidget {
  const _NeighborhoodsSheet({required this.initialSelected});

  final Set<String> initialSelected;

  @override
  State<_NeighborhoodsSheet> createState() => _NeighborhoodsSheetState();
}

class _NeighborhoodsSheetState extends State<_NeighborhoodsSheet> {
  final _searchController = TextEditingController();
  late final Set<String> _selected = {...widget.initialSelected};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _totalCount =>
      _selected.fold(0, (total, name) => total + _countOf(name));

  void _toggle(String name) {
    setState(() {
      if (!_selected.remove(name)) _selected.add(name);
    });
  }

  List<_Neighborhood> _visibleIn(List<_Neighborhood> neighborhoods) {
    final needle = _searchController.text.trim().toLowerCase();
    if (needle.isEmpty) return neighborhoods;
    return neighborhoods
        .where((n) => n.name.toLowerCase().contains(needle))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppRadius.xl),
          topRight: Radius.circular(AppRadius.xl),
        ),
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.sm,
              AppSpacing.pageMargin,
              AppSpacing.sm,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Material(
                      color: scheme.surfaceContainerHighest,
                      shape: const CircleBorder(),
                      child: InkWell(
                        key: const ValueKey('neighborhoods_close'),
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.of(context).pop(),
                        child: const SizedBox(
                          width: 36,
                          height: 36,
                          child: Icon(Icons.close, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Quartiers',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineMd.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('neighborhoods_reset'),
                      onPressed: () => setState(_selected.clear),
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.primary,
                        textStyle: AppTypography.labelMd,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Réinitialiser'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  key: const ValueKey('neighborhoods_search'),
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Rechercher un quartier...',
                    prefixIcon: Icon(
                      Icons.search,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  style: AppTypography.bodyMd.copyWith(color: scheme.onSurface),
                ),
                if (_selected.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    alignment: WrapAlignment.start,
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final name in _selected)
                        Material(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          child: InkWell(
                            key: ValueKey('neighborhood_chip_$name'),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            onTap: () => _toggle(name),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    name,
                                    style: AppTypography.labelSm.copyWith(
                                      color: scheme.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Icon(
                                    Icons.close,
                                    size: 16,
                                    color: scheme.onPrimaryContainer,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.md,
                AppSpacing.pageMargin,
                AppSpacing.md,
              ),
              children: [
                for (final (city, neighborhoods) in _groups) ...[
                  if (_visibleIn(neighborhoods).isNotEmpty) ...[
                    Text(
                      city.toUpperCase(),
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (
                            var i = 0;
                            i < _visibleIn(neighborhoods).length;
                            i++
                          ) ...[
                            if (i > 0)
                              Divider(height: 1, color: scheme.outlineVariant),
                            _neighborhoodRow(
                              context,
                              _visibleIn(neighborhoods)[i],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_totalCount biens',
                          key: const ValueKey('neighborhoods_total'),
                          style: AppTypography.labelLg.copyWith(
                            color: scheme.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          '${_selected.length} quartier'
                          '${_selected.length > 1 ? 's' : ''} sélectionné'
                          '${_selected.length > 1 ? 's' : ''}',
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    key: const ValueKey('neighborhoods_apply'),
                    onPressed: () => Navigator.of(context).pop({..._selected}),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    child: const Text('Appliquer'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _neighborhoodRow(BuildContext context, _Neighborhood neighborhood) {
    final scheme = Theme.of(context).colorScheme;
    final checked = _selected.contains(neighborhood.name);

    return InkWell(
      key: ValueKey('neighborhood_row_${neighborhood.name}'),
      onTap: () => _toggle(neighborhood.name),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: checked ? scheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(
                  color: checked ? scheme.primary : scheme.outline,
                ),
              ),
              child: checked
                  ? const Icon(
                      Icons.check,
                      size: 14,
                      color: AppColors.surfaceWhite,
                    )
                  : null,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                neighborhood.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMd.copyWith(color: scheme.onSurface),
              ),
            ),
            Text(
              '${neighborhood.count} biens',
              style: AppTypography.labelSm.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
