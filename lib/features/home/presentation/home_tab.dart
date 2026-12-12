import 'package:flutter/material.dart';

import '../../../core/models/listing.dart';
import '../../../core/models/user_profile.dart';
import '../../../core/state/favorites_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../profile/presentation/notifications_inbox_screen.dart';
import '../../search/data/demo_listings.dart';
import '../../search/domain/filter_criteria.dart';
import '../../search/presentation/search_tab.dart';

/// Données de démonstration en attendant le branchement Supabase.
class PropertyPreview {
  const PropertyPreview({
    required this.id,
    required this.title,
    required this.location,
    required this.detail,
    required this.price,
    required this.imageAsset,
    required this.verified,
  });

  final String id;
  final String title;
  final String location;
  final String detail;
  final String price;
  final String imageAsset;
  final bool verified;
}

const featuredProperties = [
  PropertyPreview(
    id: 'villa-sabliere',
    title: 'Villa contemporaine 4 ch.',
    location: 'Sablière, Libreville',
    detail: '320 m²',
    price: '1 450 000 FCFA / mois',
    imageAsset: 'assets/images/property_villa.webp',
    verified: true,
  ),
  PropertyPreview(
    id: 'appartement-batterie-iv',
    title: 'Appartement vue mer',
    location: 'Batterie IV, Libreville',
    detail: '145 m²',
    price: '680 000 FCFA / mois',
    imageAsset: 'assets/images/property_apartment.webp',
    verified: true,
  ),
];

const recentProperties = [
  PropertyPreview(
    id: 'duplex-angondje',
    title: 'Duplex familial sécurisé',
    location: 'Angondjé, Akanda',
    detail: '3 ch.',
    price: '520 000 FCFA / mois',
    imageAsset: 'assets/images/property_duplex.webp',
    verified: false,
  ),
  PropertyPreview(
    id: 'bureau-centre-ville',
    title: 'Plateau de bureau lumineux',
    location: 'Centre-ville, Libreville',
    detail: '180 m²',
    price: '950 000 FCFA / mois',
    imageAsset: 'assets/images/property_office.webp',
    verified: false,
  ),
];

/// Catégorie sélectionnée dans la barre de filtres de l'accueil.
enum _HomeCategory {
  location('Location'),
  vente('Vente'),
  terrain('Terrain'),
  bureau('Bureau'),
  commerce('Commerce');

  const _HomeCategory(this.label);

  final String label;
}

/// Vrai si [listing] appartient à la catégorie d'accueil [category] :
/// transaction pour Location/Vente (`forSale`), type de bien sinon.
bool _matchesHomeCategory(_HomeCategory category, Listing listing) {
  return switch (category) {
    _HomeCategory.location => !listing.forSale,
    _HomeCategory.vente => listing.forSale,
    _HomeCategory.terrain => listing.kind == ListingKind.land,
    _HomeCategory.bureau => listing.kind == ListingKind.office,
    _HomeCategory.commerce => listing.kind == ListingKind.commercial,
  };
}

/// Projette une annonce de démonstration sur l'aperçu affiché à l'accueil.
PropertyPreview _previewFromListing(Listing listing) {
  final detail = listing.area != null
      ? '${listing.area} m²'
      : listing.bedrooms != null
      ? '${listing.bedrooms} ch.'
      : '';
  return PropertyPreview(
    id: listing.id,
    title: listing.title,
    location: listing.fullLocation,
    detail: detail,
    price: listing.forSale ? listing.priceLabel : listing.monthlyPriceLabel,
    imageAsset: listing.imageAsset,
    verified: listing.badge != ListingBadge.none,
  );
}

/// Onglet Accueil (maquette Stitch : « Accueil »).
class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    this.profile = UserProfile.demo,
    this.onSeeAll,
    this.onOpenProperty,
    this.onCityTap,
    this.onAvatarTap,
    required this.favorites,
  });

  final UserProfile profile;

  /// Ouvre l'onglet Recherche depuis les liens « Voir tout ».
  final VoidCallback? onSeeAll;

  /// Ouvre le détail de l'annonce touchée.
  final ValueChanged<PropertyPreview>? onOpenProperty;

  /// Ouvre la sélection de ville depuis la pastille de la barre supérieure.
  final VoidCallback? onCityTap;

  /// Tap sur l'avatar : ouvre l'onglet Profil.
  final VoidCallback? onAvatarTap;

  final FavoritesController favorites;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  _HomeCategory _category = _HomeCategory.location;

  Future<void> _openNotifications() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NotificationsInboxScreen()),
    );
    // Rafraîchit le badge après lecture éventuelle dans le centre.
    if (mounted) setState(() {});
  }

  /// « Voir tout » : conserve la catégorie active (recherche pré-filtrée),
  /// sauf en Location par défaut où l'on bascule sur l'onglet Recherche.
  void _openSearchAll() {
    final filters = switch (_category) {
      _HomeCategory.location => null,
      _HomeCategory.vente => FilterCriteria(
        transaction: 'Vente',
        types: const {},
        city: '',
        neighborhoods: const {},
      ),
      _HomeCategory.terrain => FilterCriteria(
        transaction: 'Vente',
        types: const {'Terrain'},
        city: '',
        neighborhoods: const {},
      ),
      _HomeCategory.bureau => FilterCriteria(
        transaction: 'Location',
        types: const {'Bureau'},
        city: '',
        neighborhoods: const {},
      ),
      _HomeCategory.commerce => FilterCriteria(
        transaction: 'Location',
        types: const {'Commerce'},
        city: '',
        neighborhoods: const {},
      ),
    };
    if (filters == null) {
      widget.onSeeAll?.call();
      return;
    }
    final favorites = widget.favorites;
    final onOpen = widget.onOpenProperty;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: SearchTab(
            favorites: favorites,
            initialFilters: filters,
            onOpenListing: onOpen == null
                ? null
                : (listing) => onOpen(_previewFromListing(listing)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onSeeAll = widget.onSeeAll;
    final onOpenProperty = widget.onOpenProperty;
    final favorites = widget.favorites;
    final filteredListings = demoListings
        .where((listing) => _matchesHomeCategory(_category, listing))
        .toList();
    final featured = filteredListings
        .where((listing) => listing.badge == ListingBadge.premium)
        .map(_previewFromListing)
        .toList();
    final recent = filteredListings
        .where((listing) => listing.badge != ListingBadge.premium)
        .map(_previewFromListing)
        .toList();

    return Column(
      children: [
        _TopBar(
          profile: widget.profile,
          onCityTap: widget.onCityTap,
          onAvatarTap: widget.onAvatarTap,
          onNotifications: _openNotifications,
        ),
        Expanded(
          child: RefreshIndicator(
            key: const ValueKey('home_refresh'),
            color: scheme.primary,
            onRefresh: () async {
              // Actualisation simulée (les données viendront de Supabase).
              await Future<void>.delayed(const Duration(seconds: 1));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Accueil actualisé')),
              );
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.md),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageMargin,
                    ),
                    child: _SearchBar(
                      onSearchTap: onSeeAll,
                      onFilterTap: onSeeAll,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _CategoryChips(
                    selected: _category,
                    onSelected: (category) =>
                        setState(() => _category = category),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (featured.isNotEmpty) ...[
                    _SectionHeader(
                      title: 'À la une',
                      actionLabel: 'Voir tout',
                      onAction: _openSearchAll,
                      actionKey: const ValueKey('home_see_all_featured'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      height: 280,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.pageMargin,
                        ),
                        scrollDirection: Axis.horizontal,
                        itemCount: featured.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.md),
                        itemBuilder: (context, i) => _FeaturedCard(
                          key: ValueKey('home_featured_$i'),
                          property: featured[i],
                          favorites: favorites,
                          favoriteKey: ValueKey('home_favorite_$i'),
                          onTap: onOpenProperty == null
                              ? null
                              : () => onOpenProperty(featured[i]),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  if (recent.isNotEmpty) ...[
                    _SectionHeader(
                      title: 'Récentes',
                      actionLabel: 'Tout voir',
                      onAction: _openSearchAll,
                      actionKey: const ValueKey('home_see_all_recent'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageMargin,
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < recent.length; i++) ...[
                            _CompactPropertyCard(
                              key: ValueKey('home_recent_$i'),
                              property: recent[i],
                              favorites: favorites,
                              onTap: onOpenProperty == null
                                  ? null
                                  : () => onOpenProperty(recent[i]),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageMargin,
                    ),
                    child: Text(
                      'Villes populaires',
                      style: AppTypography.headlineMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageMargin,
                    ),
                    child: _PopularCitiesGrid(onCityTap: widget.onCityTap),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.profile,
    this.onCityTap,
    this.onAvatarTap,
    this.onNotifications,
  });

  final UserProfile profile;
  final VoidCallback? onCityTap;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onNotifications;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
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
      child: Row(
        children: [
          AppLogo(size: 32, color: scheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Material(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: InkWell(
              key: const ValueKey('home_city'),
              borderRadius: BorderRadius.circular(AppRadius.full),
              onTap: onCityTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.location_on, size: 16, color: scheme.primary),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      profile.city,
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    Icon(
                      Icons.expand_more,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Spacer(),
          _RoundIconButton(
            key: const ValueKey('home_notifications'),
            icon: Icons.notifications_outlined,
            tooltip: 'Notifications ($demoNotifUnreadCount non lues)',
            badge: demoNotifUnreadCount > 0
                ? demoNotifUnreadCount.toString()
                : null,
            onPressed: onNotifications ?? () {},
          ),
          const SizedBox(width: AppSpacing.sm),
          InkWell(
            onTap: onAvatarTap,
            customBorder: const CircleBorder(),
            child: Semantics(
              label: 'Profil de ${profile.fullName}',
              child: CircleAvatar(
                key: const ValueKey('home_avatar'),
                radius: 20,
                backgroundColor: scheme.primary,
                child: Text(
                  profile.initials,
                  style: AppTypography.labelMd.copyWith(
                    color: scheme.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.badge,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: scheme.surfaceContainerHighest,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(icon, size: 20, color: scheme.onSurface),
              ),
            ),
          ),
          if (badge != null)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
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
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({this.onSearchTap, this.onFilterTap});

  /// Tap sur le champ : ouvre l'onglet Recherche (saisie réelle là-bas).
  final VoidCallback? onSearchTap;

  /// Tap sur le bouton filtres : ouvre l'onglet Recherche (filtres réels).
  final VoidCallback? onFilterTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.only(left: AppSpacing.md, right: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              key: const ValueKey('home_search'),
              readOnly: true,
              onTap: onSearchTap,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Quartier, type de bien, budget...',
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.md,
                ),
                hintStyle: AppTypography.bodyMd.copyWith(color: scheme.outline),
              ),
              style: AppTypography.bodyMd,
            ),
          ),
          Material(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: InkWell(
              key: const ValueKey('home_filter'),
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: onFilterTap,
              child: SizedBox(
                width: 36,
                height: 36,
                child: Icon(Icons.tune, size: 20, color: scheme.onPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onSelected});

  final _HomeCategory selected;
  final ValueChanged<_HomeCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final categories = _HomeCategory.values;

    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, i) {
          final category = categories[i];
          final isSelected = category == selected;
          return Semantics(
            selected: isSelected,
            button: true,
            child: InkWell(
              key: ValueKey('home_category_${category.label}'),
              borderRadius: BorderRadius.circular(AppRadius.full),
              onTap: () => onSelected(category),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? scheme.primary : AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: isSelected ? scheme.primary : scheme.outlineVariant,
                  ),
                ),
                child: Text(
                  category.label,
                  style: AppTypography.labelMd.copyWith(
                    color: isSelected ? scheme.onPrimary : scheme.onSurface,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
    this.actionKey,
  });

  final String title;
  final String actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            title,
            style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
          ),
          TextButton(
            key: actionKey,
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel,
              style: AppTypography.labelMd.copyWith(color: scheme.primary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Image de bien avec repli visuel si l'asset est absent.
class _PropertyImage extends StatelessWidget {
  const _PropertyImage({
    required this.asset,
    this.cacheWidth,
    this.fallbackIconSize = 44,
  });

  final String asset;
  final int? cacheWidth;
  final double fallbackIconSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      errorBuilder: (context, error, stack) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [scheme.primaryContainer, scheme.surfaceContainerHighest],
          ),
        ),
        child: Center(
          child: Icon(
            Icons.home_work_outlined,
            size: fallbackIconSize,
            color: scheme.primary,
          ),
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
    super.key,
    required this.property,
    required this.favorites,
    required this.favoriteKey,
    this.onTap,
  });

  final PropertyPreview property;
  final FavoritesController favorites;
  final Key favoriteKey;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 288,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: GestureDetector(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 160,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _PropertyImage(asset: property.imageAsset, cacheWidth: 720),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.deepGreen,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.verified,
                              size: 14,
                              color: AppColors.accentGold,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              'Vérifié',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.onDeepGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: AnimatedBuilder(
                        animation: favorites,
                        builder: (context, _) {
                          final isFavorite = favorites.contains(property.id);
                          return CircleIconButton(
                            key: favoriteKey,
                            icon: isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            tooltip: isFavorite
                                ? 'Retirer des favoris'
                                : 'Ajouter aux favoris',
                            size: 32,
                            iconSize: 18,
                            backgroundColor: AppColors.surfaceWhite,
                            foregroundColor: isFavorite
                                ? scheme.primary
                                : scheme.onSurface,
                            onPressed: () => favorites.toggle(property.id),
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
                      property.price,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelLg.copyWith(
                        color: scheme.primary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      property.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelLg.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${property.location} · ${property.detail}',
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
    );
  }
}

class _CompactPropertyCard extends StatelessWidget {
  const _CompactPropertyCard({
    super.key,
    required this.property,
    required this.favorites,
    this.onTap,
  });

  final PropertyPreview property;
  final FavoritesController favorites;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                width: 96,
                height: 96,
                child: _PropertyImage(
                  asset: property.imageAsset,
                  cacheWidth: 288,
                  fallbackIconSize: 32,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.price,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.primary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    property.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${property.location} · ${property.detail}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AnimatedBuilder(
              animation: favorites,
              builder: (context, _) {
                final isFavorite = favorites.contains(property.id);
                return CircleIconButton(
                  key: ValueKey('home_recent_favorite_${property.id}'),
                  icon: isFavorite ? Icons.favorite : Icons.favorite_border,
                  tooltip: isFavorite
                      ? 'Retirer des favoris'
                      : 'Ajouter aux favoris',
                  size: 32,
                  iconSize: 18,
                  foregroundColor: isFavorite
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
                  onPressed: () => favorites.toggle(property.id),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Compteur réel d'annonces de démonstration pour une ville.
String _cityCountLabel(String city) {
  final count = demoListings.where((l) => l.city == city).length;
  return count <= 1 ? '$count bien' : '$count biens';
}

class _PopularCitiesGrid extends StatelessWidget {
  const _PopularCitiesGrid({this.onCityTap});

  /// Tap sur une tuile : ouvre le sélecteur de ville (même action que la
  /// pastille de la barre supérieure).
  final VoidCallback? onCityTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget cityTile({
      required String city,
      required String count,
      required String keyName,
      String? imageAsset,
      IconData icon = Icons.location_city,
      Color? background,
      Color? foreground,
    }) {
      final textColor = imageAsset != null
          ? AppColors.onDeepGreen
          : (foreground ?? scheme.onPrimaryContainer);

      return Container(
        key: ValueKey('home_city_tile_$keyName'),
        height: 112,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: imageAsset == null
              ? null
              : (background ?? AppColors.deepGreen),
          gradient: imageAsset == null
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    background ?? AppColors.deepGreen,
                    (background ?? AppColors.deepGreen).withValues(alpha: 0.55),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: InkWell(
          onTap: onCityTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (imageAsset != null) ...[
                _PropertyImage(
                  asset: imageAsset,
                  cacheWidth: 480,
                  fallbackIconSize: 32,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.deepGreen.withValues(alpha: 0.25),
                        AppColors.deepGreen.withValues(alpha: 0.92),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                Positioned(
                  right: -14,
                  bottom: -14,
                  child: Icon(
                    icon,
                    size: 88,
                    color: textColor.withValues(alpha: 0.16),
                  ),
                ),
                Positioned(
                  top: AppSpacing.md,
                  left: AppSpacing.md,
                  child: Icon(icon, size: 20, color: textColor),
                ),
              ],
              Positioned(
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: AppSpacing.md,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      city,
                      style: AppTypography.labelLg.copyWith(color: textColor),
                    ),
                    Text(
                      count,
                      style: AppTypography.labelSm.copyWith(
                        color: textColor.withValues(alpha: 0.9),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: cityTile(
                keyName: 'libreville',
                city: 'Libreville',
                count: _cityCountLabel('Libreville'),
                imageAsset: 'assets/images/city_libreville.webp',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: cityTile(
                keyName: 'port_gentil',
                city: 'Port-Gentil',
                count: _cityCountLabel('Port-Gentil'),
                imageAsset: 'assets/images/city_port_gentil.webp',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: cityTile(
                keyName: 'franceville',
                city: 'Franceville',
                count: _cityCountLabel('Franceville'),
                background: scheme.primaryContainer,
                foreground: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: cityTile(
                keyName: 'lambarene',
                city: 'Lambaréné',
                count: _cityCountLabel('Lambaréné'),
                icon: Icons.holiday_village,
                background: AppColors.accentGoldSoft,
                foreground: AppColors.onAccentGold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
