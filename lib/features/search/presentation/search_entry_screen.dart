import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../data/demo_listings.dart';

class _RecentSearch {
  const _RecentSearch(this.title, this.subtitle, this.query);

  final String title;
  final String subtitle;

  /// Mot-clé réellement soumis à la recherche (le libellé ne matche rien).
  final String query;
}

const _initialRecents = [
  _RecentSearch('Villa 4 ch. · Sablière', 'Libreville · Location', 'Sablière'),
  _RecentSearch(
    'Appartement · Batterie IV',
    'Libreville · Max 750 000 FCFA',
    'Batterie IV',
  ),
  _RecentSearch(
    'Terrain constructible · Angondjé',
    'Akanda · Achat',
    'terrain',
  ),
];

const _cityNames = [
  'Libreville',
  'Akanda',
  'Port-Gentil',
  'Owendo',
  'Franceville',
  'Lambaréné',
];

/// Compteur réel d'annonces de démonstration pour une ville.
String _cityCountLabel(String city) {
  final count = demoListings.where((l) => l.city == city).length;
  return count <= 1 ? '$count bien' : '$count biens';
}

const _propertyTypes = <(String, IconData)>[
  ('Appartement', Icons.apartment),
  ('Villa', Icons.villa),
  ('Duplex', Icons.house_outlined),
  ('Maison', Icons.home_outlined),
  ('Terrain', Icons.landscape_outlined),
  ('Bureau', Icons.business_center_outlined),
  ('Commerce', Icons.storefront_outlined),
];

/// Saisie de recherche (maquette Stitch : « Recherche — Saisie »).
///
/// Renvoie la requête choisie via [Navigator.pop] : texte libre, recherche
/// récente, ville populaire ou type de bien.
class SearchEntryScreen extends StatefulWidget {
  const SearchEntryScreen({super.key, this.initialQuery = 'Libreville'});

  final String initialQuery;

  @override
  State<SearchEntryScreen> createState() => _SearchEntryScreenState();
}

class _SearchEntryScreenState extends State<SearchEntryScreen> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );
  final List<_RecentSearch> _recents = [..._initialRecents];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String query) {
    final value = query.trim();
    if (value.isEmpty) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.sm,
              AppSpacing.pageMargin,
              AppSpacing.sm,
            ),
            child: SafeArea(
              bottom: false,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: scheme.primary),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search, size: 20, color: scheme.primary),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: TextField(
                              key: const ValueKey('search_entry_field'),
                              controller: _controller,
                              autofocus: true,
                              textInputAction: TextInputAction.search,
                              onSubmitted: _submit,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: 'Quartier, ville ou type de bien...',
                                filled: false,
                                isDense: true,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                hintStyle: AppTypography.bodyMd.copyWith(
                                  color: scheme.outline,
                                ),
                              ),
                              style: AppTypography.bodyMd.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          if (_controller.text.isNotEmpty)
                            Material(
                              color: scheme.surfaceContainerHighest,
                              shape: const CircleBorder(),
                              child: InkWell(
                                key: const ValueKey('search_entry_clear'),
                                customBorder: const CircleBorder(),
                                onTap: () {
                                  _controller.clear();
                                  setState(() {});
                                },
                                child: const SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: Icon(
                                    Icons.close,
                                    size: 16,
                                    semanticLabel: 'Effacer la saisie',
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('search_entry_cancel'),
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: scheme.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      minimumSize: const Size(0, 44),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Annuler',
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.md,
                AppSpacing.pageMargin,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Recherches récentes',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelLg.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      if (_recents.isNotEmpty)
                        TextButton(
                          key: const ValueKey('search_entry_clear_all'),
                          onPressed: () => setState(_recents.clear),
                          style: TextButton.styleFrom(
                            foregroundColor: scheme.primary,
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Tout effacer',
                            style: AppTypography.labelSm.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (_recents.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      child: Text(
                        'Aucune recherche récente.',
                        key: const ValueKey('search_entry_empty'),
                        style: AppTypography.bodyMd.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (var i = 0; i < _recents.length; i++) ...[
                            if (i > 0)
                              Divider(height: 1, color: scheme.outlineVariant),
                            _recentRow(context, _recents[i]),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Villes populaires',
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppSpacing.sm,
                          mainAxisSpacing: AppSpacing.sm,
                          mainAxisExtent: 72,
                        ),
                    itemCount: _cityNames.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, i) => _cityCard(
                      context,
                      _cityNames[i],
                      _cityCountLabel(_cityNames[i]),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Types de biens',
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final (label, icon) in _propertyTypes)
                        _typeChip(context, label, icon),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentRow(BuildContext context, _RecentSearch recent) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              key: ValueKey('search_entry_recent_${recent.title}'),
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: () => _submit(recent.query),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.history,
                      size: 16,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recent.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          recent.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              key: ValueKey('search_entry_recent_remove_${recent.title}'),
              customBorder: const CircleBorder(),
              onTap: () => setState(() => _recents.remove(recent)),
              child: SizedBox(
                width: 32,
                height: 32,
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                  semanticLabel: 'Supprimer cette recherche récente',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cityCard(BuildContext context, String city, String count) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        key: ValueKey('search_entry_city_$city'),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () => _submit(city),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      city,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    Text(
                      count,
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeChip(BuildContext context, String label, IconData icon) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: InkWell(
        key: ValueKey('search_entry_type_$label'),
        borderRadius: BorderRadius.circular(AppRadius.full),
        // « Commerce » matche le titre « Local commercial… » de la démo.
        onTap: () => _submit(label == 'Commerce' ? 'commercial' : label),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: scheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: AppTypography.labelMd.copyWith(color: scheme.onSurface),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
