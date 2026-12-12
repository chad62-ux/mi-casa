import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/models/listing.dart';
import '../../../core/state/favorites_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../../core/widgets/property_image.dart';
import '../domain/filter_criteria.dart';
import '../data/demo_listings.dart';
import 'filters_screen.dart';
import 'map_listings_screen.dart';
import 'save_search_dialog.dart';
import 'search_entry_screen.dart';

/// Onglet Recherche — résultats de recherche (maquette Stitch).
class SearchTab extends StatefulWidget {
  const SearchTab({super.key, required this.favorites, this.onOpenListing});

  final FavoritesController favorites;

  /// Ouvre le détail de l'annonce touchée.
  final ValueChanged<Listing>? onOpenListing;

  @override
  State<SearchTab> createState() => _SearchTabState();
}

enum _SortOption {
  recent('Plus récentes'),
  priceAsc('Prix croissant'),
  priceDesc('Prix décroissant');

  const _SortOption(this.label);
  final String label;
}

class _SearchTabState extends State<SearchTab> {
  final _searchController = TextEditingController();
  _SortOption _sort = _SortOption.recent;
  String _query = '';

  /// Nombre de quartiers sélectionnés aux filtres (badge du bouton),
  /// harmonisé avec l'état par défaut des filtres (2 quartiers).
  int _filterCount = 2;
  FilterCriteria? _filters;
  bool _retrying = false;

  /// Chargement initial simulé (skeleton) le temps de la démo.
  bool _loading = true;
  Timer? _loadingTimer;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onQueryChanged);
    _loadingTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    _searchController.removeListener(_onQueryChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    final next = _searchController.text.trim();
    if (next == _query) return;
    setState(() => _query = next);
  }

  List<Listing> get _results {
    final needle = _query.toLowerCase();
    var matches = needle.isEmpty
        ? [...demoListings]
        : demoListings
              .where(
                (listing) =>
                    listing.title.toLowerCase().contains(needle) ||
                    listing.description.toLowerCase().contains(needle) ||
                    listing.neighborhood.toLowerCase().contains(needle) ||
                    listing.city.toLowerCase().contains(needle),
              )
              .toList();

    final filters = _filters;
    if (filters != null) {
      matches = matches
          .where((listing) => listingMatchesFilters(listing, filters))
          .toList();
    }

    switch (_sort) {
      case _SortOption.recent:
        break;
      case _SortOption.priceAsc:
        matches.sort((a, b) => a.price.compareTo(b.price));
      case _SortOption.priceDesc:
        matches.sort((a, b) => b.price.compareTo(a.price));
    }
    return matches;
  }

  Future<void> _openSortSheet() async {
    final selected = await showModalBottomSheet<_SortOption>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                0,
                AppSpacing.pageMargin,
                AppSpacing.sm,
              ),
              child: Text(
                'Trier par',
                style: AppTypography.headlineMd.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            for (final option in _SortOption.values)
              ListTile(
                key: ValueKey('search_sort_${option.name}'),
                title: Text(option.label),
                trailing: option == _sort
                    ? Icon(
                        Icons.check,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(option),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
    if (selected != null) setState(() => _sort = selected);
  }

  Future<void> _openFilters() async {
    final criteria = await Navigator.of(
      context,
    ).push<FilterCriteria>(
      MaterialPageRoute<FilterCriteria>(
        builder: (_) => const FiltersScreen(),
      ),
    );
    if (!mounted || criteria == null) return;
    setState(() {
      _filters = criteria;
      _filterCount = criteria.neighborhoods.length;
    });
  }

  Future<void> _retryPagination() async {
    setState(() => _retrying = true);
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => _retrying = false);
  }

  void _openMap() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MapListingsScreen(
          onOpenListing: widget.onOpenListing,
          initialCriteria: _filters,
        ),
      ),
    );
  }

  Future<void> _openSearchEntry() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => SearchEntryScreen(
          initialQuery: _query.isEmpty ? 'Libreville' : _query,
        ),
      ),
    );
    if (result != null && mounted) {
      _searchController.text = result;
    }
  }

  Future<void> _openSaveSearch() async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showSaveSearchDialog(
      context,
      criteria: [
        _query.isEmpty ? 'Libreville' : _query,
        'Location',
        'Villa · Appartement',
        'Max 1,5M FCFA',
      ],
      initialName: 'Villas & Appt. à Libreville',
    );
    if ((saved ?? false) && mounted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Recherche enregistrée')),
      );
    }
  }

  void _openListing(Listing listing) {
    final callback = widget.onOpenListing;
    if (callback != null) {
      callback(listing);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Annonce « ${listing.title} » bientôt disponible'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final results = _results;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.sm,
            AppSpacing.pageMargin,
            AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            size: 20,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: TextField(
                              key: const ValueKey('search_field'),
                              controller: _searchController,
                              readOnly: true,
                              onTap: _openSearchEntry,
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                hintText: 'Quartier, type de bien...',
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
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Material(
                        color: scheme.primary,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: InkWell(
                          key: const ValueKey('search_filter'),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          onTap: _openFilters,
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              Icons.tune,
                              size: 20,
                              color: scheme.onPrimary,
                            ),
                          ),
                        ),
                      ),
                      if (_filterCount > 0)
                        Positioned(
                          top: -4,
                          right: -4,
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: 20,
                              minHeight: 20,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.accentGold,
                              borderRadius: BorderRadius.circular(
                                AppRadius.full,
                              ),
                            ),
                            child: Text(
                              '$_filterCount',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.onAccentGold,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      results.length == 1
                          ? '1 bien trouvé'
                          : '${results.length} biens trouvés',
                      key: const ValueKey('search_count'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Material(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    child: InkWell(
                      key: const ValueKey('search_save'),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      onTap: _openSaveSearch,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.bookmark_add_outlined,
                              size: 16,
                              color: scheme.primary,
                              semanticLabel: 'Enregistrer la recherche',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Material(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    child: InkWell(
                      key: const ValueKey('search_map'),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      onTap: _openMap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.map_outlined,
                              size: 16,
                              color: scheme.primary,
                              semanticLabel: 'Carte des biens',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Material(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    child: InkWell(
                      key: const ValueKey('search_sort'),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      onTap: _openSortSheet,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.swap_vert,
                              size: 16,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: Text(
                                _sort.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const _ResultsSkeleton()
              : results.isEmpty
              ? _NoResults(query: _query)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.md,
                    AppSpacing.pageMargin,
                    AppSpacing.lg,
                  ),
                  itemCount: results.length + 1,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, i) {
                    if (i == results.length) {
                      return _PaginationErrorCard(
                        count: results.length,
                        retrying: _retrying,
                        onRetry: _retryPagination,
                      );
                    }
                    return _ListingCard(
                      key: ValueKey('search_card_${results[i].id}'),
                      listing: results[i],
                      favorites: widget.favorites,
                      onTap: () => _openListing(results[i]),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Erreur de pagination en pied de liste (maquette Stitch :
/// « Résultats — Erreur de pagination »).
class _PaginationErrorCard extends StatelessWidget {
  const _PaginationErrorCard({
    required this.count,
    required this.retrying,
    required this.onRetry,
  });

  final int count;
  final bool retrying;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      key: const ValueKey('search_pagination_error'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.error.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.error.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.error_outline, size: 20, color: scheme.error),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Impossible de charger plus de résultats',
            textAlign: TextAlign.center,
            style: AppTypography.labelLg.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Les $count annonces affichées restent disponibles. Vérifiez '
            'votre connexion puis réessayez.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton.icon(
            key: const ValueKey('search_retry'),
            onPressed: retrying ? null : onRetry,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 10,
              ),
              minimumSize: const Size(0, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: AppTypography.labelLg,
            ),
            icon: retrying
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.onDeepGreen,
                    ),
                  )
                : const Icon(Icons.refresh, size: 18),
            label: Text(retrying ? 'Nouvelle tentative…' : 'Réessayer'),
          ),
        ],
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({
    super.key,
    required this.listing,
    required this.favorites,
    required this.onTap,
  });

  final Listing listing;
  final FavoritesController favorites;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 192,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PropertyImage(asset: listing.imageAsset, cacheWidth: 780),
                    if (listing.badge != ListingBadge.none)
                      Positioned(
                        top: 12,
                        left: 12,
                        child: listing.badge == ListingBadge.premium
                            ? const ListingBadgeChip(
                                label: 'Premium',
                                icon: Icons.workspace_premium,
                                background: AppColors.accentGold,
                                foreground: AppColors.onAccentGold,
                                iconColor: AppColors.onAccentGold,
                              )
                            : const ListingBadgeChip(
                                label: 'Vérifié',
                                icon: Icons.verified,
                              ),
                      ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: AnimatedBuilder(
                        animation: favorites,
                        builder: (context, _) {
                          final isFavorite = favorites.contains(listing.id);
                          return CircleIconButton(
                            key: ValueKey('search_favorite_${listing.id}'),
                            icon: isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            tooltip: isFavorite
                                ? 'Retirer des favoris'
                                : 'Ajouter aux favoris',
                            size: 36,
                            iconSize: 20,
                            backgroundColor: AppColors.surfaceWhite,
                            foregroundColor: isFavorite
                                ? scheme.primary
                                : scheme.onSurface,
                            onPressed: () => favorites.toggle(listing.id),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.monthlyPriceLabel,
                      style: AppTypography.labelLg.copyWith(
                        color: scheme.primary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      listing.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelLg.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      listing.fullLocation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMd.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        if (listing.bedrooms != null)
                          _Spec(
                            icon: Icons.bed_outlined,
                            label: '${listing.bedrooms} ch.',
                          ),
                        if (listing.bathrooms != null) ...[
                          const SizedBox(width: AppSpacing.md),
                          _Spec(
                            icon: Icons.bathtub_outlined,
                            label: '${listing.bathrooms} sdb',
                          ),
                        ],
                        if (listing.area != null) ...[
                          const SizedBox(width: AppSpacing.md),
                          _Spec(
                            icon: Icons.square_foot,
                            label: '${listing.area} m²',
                          ),
                        ],
                      ],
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
}

class _Spec extends StatelessWidget {
  const _Spec({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: scheme.primary),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: scheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// Squelette de chargement des résultats (maquette « Liste des biens —
/// Chargement ») : blocs neutres le temps de la première frame de données.
class _ResultsSkeleton extends StatelessWidget {
  const _ResultsSkeleton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    );

    return ListView(
      key: const ValueKey('search_skeleton'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.md,
        AppSpacing.pageMargin,
        AppSpacing.lg,
      ),
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                bar(120, 14),
                const SizedBox(height: AppSpacing.xs),
                bar(200, 16),
                const SizedBox(height: AppSpacing.xs),
                bar(150, 12),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 48, color: scheme.primary),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Aucun bien pour « $query »',
              textAlign: TextAlign.center,
              style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Essayez un quartier, une ville ou un autre type de bien.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
