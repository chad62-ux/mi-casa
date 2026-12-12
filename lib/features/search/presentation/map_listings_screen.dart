import 'package:flutter/material.dart';

import '../../../core/models/listing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/property_image.dart';
import '../data/demo_listings.dart';
import '../domain/filter_criteria.dart';
import 'filters_screen.dart';

/// Carte des biens (maquette Stitch : « Carte des biens »).
///
/// Fond cartographique plein écran, pastilles de prix synchronisées avec le
/// carrousel bas et bouton de recentrage.
class MapListingsScreen extends StatefulWidget {
  const MapListingsScreen({
    super.key,
    this.onOpenListing,
    this.initialCriteria,
  });

  final ValueChanged<Listing>? onOpenListing;

  /// Critères déjà appliqués depuis la recherche (même liste filtrée).
  final FilterCriteria? initialCriteria;

  @override
  State<MapListingsScreen> createState() => _MapListingsScreenState();
}

class _MapListingsScreenState extends State<MapListingsScreen> {
  final _carouselController = ScrollController();
  int _selected = 0;
  int _filterCount = 0;
  FilterCriteria? _criteria;

  @override
  void initState() {
    super.initState();
    _criteria = widget.initialCriteria;
    if (_criteria != null) {
      _filterCount = activeFilterCount(_criteria!);
    }
  }

  /// Libellé compact dérivé du prix réel du bien (plus de plafond à 4 pins).
  static String _pinLabel(Listing listing) {
    final price = listing.price;
    if (price >= 1000000) {
      final millions = price / 1000000;
      final text = millions == millions.roundToDouble()
          ? millions.toInt().toString()
          : millions.toStringAsFixed(2).replaceAll('.', ',');
      return '${text}M FCFA';
    }
    return '${(price / 1000).round()}k FCFA';
  }

  static const List<({double? left, double? right, double top})> _pinPositions =
      [
        (left: 48.0, right: null, top: 150.0),
        (left: 32.0, right: null, top: 242.0),
        (left: null, right: 48.0, top: 294.0),
        (left: null, right: 96.0, top: 354.0),
      ];

  List<Listing> get _listings {
    final criteria = _criteria;
    if (criteria == null) return demoListings;
    return demoListings
        .where((listing) => listingMatchesFilters(listing, criteria))
        .toList();
  }

  void _selectPin(int index) {
    setState(() => _selected = index);
    if (!_carouselController.hasClients) return;
    _carouselController.animateTo(
      index * 336.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _openFilters() async {
    final criteria = await Navigator.of(context).push<FilterCriteria>(
      MaterialPageRoute<FilterCriteria>(
        builder: (_) => FiltersScreen(initialCriteria: _criteria),
      ),
    );
    if (!mounted || criteria == null) return;
    setState(() {
      _criteria = criteria;
      _filterCount = activeFilterCount(criteria);
      _selected = 0;
    });
  }

  @override
  void dispose() {
    _carouselController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PropertyImage(
            asset: 'assets/images/map_libreville.webp',
            cacheWidth: 780,
            fallbackIconSize: 56,
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.lg,
                  AppSpacing.pageMargin,
                  0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _PillButton(
                      key: const ValueKey('map_list_button'),
                      icon: Icons.arrow_back,
                      label: 'Liste',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    _PillButton(
                      key: const ValueKey('map_filters_button'),
                      icon: Icons.tune,
                      label: 'Filtres',
                      badge: _filterCount > 0 ? '$_filterCount' : null,
                      onTap: _openFilters,
                    ),
                  ],
                ),
              ),
            ),
          ),
          for (var i = 0; i < _listings.length; i++)
            Positioned(
              left: _pinPositions[i % _pinPositions.length].left == null
                  ? null
                  : _pinPositions[i % _pinPositions.length].left! +
                        (i ~/ _pinPositions.length) * 26.0,
              right: _pinPositions[i % _pinPositions.length].right == null
                  ? null
                  : _pinPositions[i % _pinPositions.length].right! +
                        (i ~/ _pinPositions.length) * 26.0,
              top:
                  _pinPositions[i % _pinPositions.length].top +
                  (i ~/ _pinPositions.length) * 64.0,
              child: _PricePin(
                key: ValueKey('map_pin_${_listings[i].id}'),
                label: _pinLabel(_listings[i]),
                active: i == _selected,
                onTap: () => _selectPin(i),
              ),
            ),
          Positioned(
            right: 16,
            bottom: 264,
            child: Material(
              color: AppColors.surfaceWhite,
              shape: const CircleBorder(),
              child: InkWell(
                key: const ValueKey('map_recenter'),
                customBorder: const CircleBorder(),
                onTap: () => _selectPin(0),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Icon(
                    Icons.my_location,
                    size: 24,
                    color: scheme.primary,
                    semanticLabel: 'Recentrer la carte sur ma position',
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomSheet(
              listings: _listings,
              selected: _selected,
              controller: _carouselController,
              onSelect: _selectPin,
              onOpenListing: widget.onOpenListing,
            ),
          ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.full),
        onTap: onTap,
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
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: AppTypography.labelMd.copyWith(color: scheme.onSurface),
              ),
              if (badge != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Container(
                  constraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accentGold,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    badge!,
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onAccentGold,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PricePin extends StatelessWidget {
  const _PricePin({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: active ? AppColors.deepGreen : AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.full),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(
              color: active ? AppColors.accentGold : scheme.primary,
              width: active ? 2 : 1,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: active ? AppColors.onDeepGreen : scheme.primary,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomSheet extends StatelessWidget {
  const _BottomSheet({
    required this.listings,
    required this.selected,
    required this.controller,
    required this.onSelect,
    required this.onOpenListing,
  });

  final List<Listing> listings;
  final int selected;
  final ScrollController controller;
  final ValueChanged<int> onSelect;
  final ValueChanged<Listing>? onOpenListing;

  String _titleFor(Listing listing) {
    switch (listing.id) {
      case 'villa-sabliere':
        return 'Villa contemporaine 4 ch.';
      case 'appartement-batterie-iv':
        return 'Appartement vue mer';
      case 'duplex-angondje':
        return 'Duplex familial sécurisé';
      default:
        return listing.title;
    }
  }

  String _subtitleFor(Listing listing) {
    switch (listing.id) {
      case 'villa-sabliere':
        return 'Sablière, Libreville · 320 m²';
      case 'appartement-batterie-iv':
        return 'Batterie IV, Libreville · 145 m²';
      case 'duplex-angondje':
        return 'Angondjé, Akanda · 3 ch.';
      default:
        return listing.fullLocation;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppRadius.xl),
          topRight: Radius.circular(AppRadius.xl),
        ),
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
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
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${listings.length} biens dans cette zone',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    listings.isEmpty ? 'Libreville' : listings.first.city,
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 118,
              child: ListView.separated(
                key: const ValueKey('map_carousel'),
                controller: controller,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                ),
                itemCount: listings.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.md),
                itemBuilder: (context, i) {
                  final listing = listings[i];
                  final isSelected = i == selected;
                  return SizedBox(
                    width: 320,
                    child: Material(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: InkWell(
                        key: ValueKey('map_card_${listing.id}'),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        onTap: () {
                          onSelect(i);
                          onOpenListing?.call(listing);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(
                              color: isSelected
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                child: SizedBox(
                                  width: 96,
                                  height: 96,
                                  child: PropertyImage(
                                    asset: listing.imageAsset,
                                    cacheWidth: 288,
                                    fallbackIconSize: 32,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      listing.displayPriceLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.labelLg.copyWith(
                                        color: scheme.primary,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      _titleFor(listing),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.labelMd.copyWith(
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _subtitleFor(listing),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.labelSm.copyWith(
                                        color: scheme.onSurfaceVariant,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
