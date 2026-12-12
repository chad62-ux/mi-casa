import 'package:flutter/material.dart';

import '../../../core/models/listing.dart';
import '../../../core/state/favorites_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../../core/widgets/property_image.dart';
import '../../listing/presentation/listing_detail_screen.dart';
import '../../search/data/demo_listings.dart';
import '../domain/my_listing_status.dart';
import 'boost_screen.dart';
import 'listing_quota_sheet.dart';
import 'my_listing_detail_screen.dart';
import 'publish_listing_screen.dart';
import 'subscription_screen.dart';

class _MyListing {
  _MyListing({
    required this.listing,
    required this.title,
    required this.status,
    this.views,
    this.contacts,
  });

  final Listing listing;
  final String title;
  MyListingStatus status;
  final int? views;
  final int? contacts;
}

final _myListings = [
  _MyListing(
    listing: demoListings[0],
    title: 'Villa contemporaine · La Sablière',
    status: MyListingStatus.published,
    views: 342,
    contacts: 14,
  ),
  _MyListing(
    listing: demoListings[1],
    title: 'Appartement vue mer · Batterie IV',
    status: MyListingStatus.pending,
    views: 0,
    contacts: 0,
  ),
  _MyListing(
    listing: demoListings[2],
    title: 'Duplex familial · Angondjé',
    status: MyListingStatus.draft,
  ),
  _MyListing(
    listing: demoListings[3],
    title: 'Plateau de bureau · Centre-ville',
    status: MyListingStatus.archived,
    views: 518,
    contacts: 23,
  ),
  _MyListing(
    listing: Listing(
      id: 'studio-louis',
      title: 'Studio Louis',
      neighborhood: 'Louis',
      city: 'Libreville',
      price: 350000,
      imageAsset: 'assets/images/property_apartment.webp',
      bedrooms: 1,
      bathrooms: 1,
      area: 38,
    ),
    title: 'Studio Louis · Louis',
    status: MyListingStatus.refused,
  ),
];

const _statusFilters = <(String, MyListingStatus?)>[
  ('Toutes', null),
  ('Publiées', MyListingStatus.published),
  ('En attente', MyListingStatus.pending),
  ('Brouillons', MyListingStatus.draft),
  ('Archivées', MyListingStatus.archived),
  ('Refusées', MyListingStatus.refused),
  ('Vendues', MyListingStatus.sold),
];

/// Liste des annonces de l'utilisateur (maquette Stitch : « Mes annonces »).
class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({
    super.key,
    this.onOpenListing,
    this.favorites,
    this.quotaLimit = 3,
  });

  final ValueChanged<Listing>? onOpenListing;

  /// Favoris partagés, requis pour ouvrir l'aperçu d'un brouillon.
  final FavoritesController? favorites;

  /// Quota d'annonces actives selon le rôle (client 3, agent 30,
  /// agence selon l'abonnement — 999 = illimité).
  final int quotaLimit;

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen> {
  MyListingStatus? _filter;

  /// Copie mutable de la démo : les changements de statut/suppressions
  /// faits depuis la fiche se propagent ici (quota, liste).
  final List<_MyListing> _entries = [..._myListings];

  List<_MyListing> get _visible => _filter == null
      ? _entries
      : _entries.where((entry) => entry.status == _filter).toList();

  void _openWizardOrQuota() {
    final activeCount = _entries
        .where(
          (entry) =>
              entry.status == MyListingStatus.published ||
              entry.status == MyListingStatus.pending ||
              entry.status == MyListingStatus.draft,
        )
        .length;
    final limit = widget.quotaLimit;
    if (activeCount < limit) {
      _openWizard();
      return;
    }
    showListingQuotaSheet(
      context,
      activeCount: activeCount,
      limit: limit,
      onViewPremium: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const SubscriptionScreen()),
        );
      },
      onArchive: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Archivez une annonce depuis sa fiche pour libérer un '
              'emplacement',
            ),
          ),
        );
      },
    );
  }

  void _openWizard() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PublishListingScreen()),
    );
  }

  void _showOptions(_MyListing entry) {
    final scheme = Theme.of(context).colorScheme;
    final isDraft = entry.status == MyListingStatus.draft;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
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
              Text(
                entry.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelLg.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: AppSpacing.md),
              if (!isDraft)
                _optionRow(
                  sheetContext,
                  key: const ValueKey('listing_options_boost'),
                  icon: Icons.star_outline,
                  label: 'Booster mon annonce',
                  onTap: () => _pushFromSheet(
                    sheetContext,
                    BoostScreen(listing: entry.listing),
                  ),
                ),
              if (!isDraft) const SizedBox(height: AppSpacing.sm),
              _optionRow(
                sheetContext,
                key: const ValueKey('listing_options_preview'),
                icon: Icons.visibility_outlined,
                label: 'Voir l’aperçu',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _openPreview(entry.listing);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              _optionRow(
                sheetContext,
                key: const ValueKey('listing_options_edit'),
                icon: Icons.edit_outlined,
                label: 'Modifier',
                onTap: () =>
                    _pushFromSheet(sheetContext, const PublishListingScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _pushFromSheet(BuildContext sheetContext, Widget screen) {
    Navigator.of(sheetContext).pop();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Widget _optionRow(
    BuildContext context, {
    Key? key,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, size: 20, color: scheme.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelLg.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPreview(Listing listing) {
    final favorites = widget.favorites;
    if (favorites == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListingDetailScreen(
          listing: listing,
          favorites: favorites,
          preview: true,
          onEdit: _openWizard,
        ),
      ),
    );
  }

  void _openMyDetail(_MyListing entry) {
    final favorites = widget.favorites;
    if (favorites == null) {
      widget.onOpenListing?.call(entry.listing);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MyListingDetailScreen(
          listing: entry.listing,
          status: entry.status,
          favorites: favorites,
          onStatusChanged: (status) => setState(() => entry.status = status),
          onDeleted: () => setState(() => _entries.remove(entry)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  border: Border(
                    bottom: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.md,
                  AppSpacing.pageMargin,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleIconButton(
                          key: const ValueKey('my_listings_back'),
                          icon: Icons.arrow_back,
                          tooltip: 'Retour',
                          size: 40,
                          iconSize: 20,
                          backgroundColor: scheme.surfaceContainerHighest,
                          foregroundColor: scheme.onSurfaceVariant,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Text(
                          'Mes annonces',
                          style: AppTypography.headlineMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final (label, status) in _statusFilters) ...[
                            if (label != 'Toutes')
                              const SizedBox(width: AppSpacing.xs),
                            _FilterChip(
                              key: ValueKey('my_listings_filter_$label'),
                              label: label,
                              selected: _filter == status,
                              onTap: () => setState(() => _filter = status),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  key: const ValueKey('my_listings_list'),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.lg,
                    AppSpacing.pageMargin,
                    96,
                  ),
                  children: [
                    if (_filter == null) ...[
                      _RejectedBanner(onFix: _openWizard),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    for (var i = 0; i < _visible.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
                      _MyListingCard(
                        key: ValueKey('my_listing_${_visible[i].listing.id}'),
                        entry: _visible[i],
                        onOptions: () => _showOptions(_visible[i]),
                        onTap:
                            _visible[i].status == MyListingStatus.draft &&
                                widget.favorites != null
                            ? () => _openPreview(_visible[i].listing)
                            : () => _openMyDetail(_visible[i]),
                      ),
                    ],
                    if (_visible.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.lg,
                        ),
                        child: Text(
                          'Aucune annonce dans cette catégorie',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            right: 24,
            bottom: 24,
            child: SafeArea(
              child: Material(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(AppRadius.full),
                child: InkWell(
                  key: const ValueKey('my_listings_new'),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  onTap: _openWizardOrQuota,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 20, color: scheme.onPrimary),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Nouvelle annonce',
                          style: AppTypography.labelLg.copyWith(
                            color: scheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: Material(
        color: selected ? scheme.primary : AppColors.surfaceWhite,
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
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
              ),
            ),
            child: Text(
              label,
              style: AppTypography.labelMd.copyWith(
                color: selected ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RejectedBanner extends StatelessWidget {
  const _RejectedBanner({required this.onFix});

  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error, size: 20, color: scheme.error),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Annonce refusée · Studio Louis',
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.error,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Motif : photos floues ou incomplètes. Ajoutez au '
                      'moins 3 photos nettes de l’intérieur.',
                      style: AppTypography.bodyMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton(
              key: const ValueKey('my_listings_fix'),
              onPressed: onFix,
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.error,
                side: BorderSide(color: scheme.error),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: AppTypography.labelMd,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: const Text('Corriger'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MyListingCard extends StatelessWidget {
  const _MyListingCard({
    super.key,
    required this.entry,
    required this.onOptions,
    required this.onTap,
  });

  final _MyListing entry;
  final VoidCallback onOptions;
  final VoidCallback? onTap;

  (Color, Color) get _chipColors {
    return switch (entry.status) {
      MyListingStatus.published => (
        AppColors.lightPrimaryContainer,
        AppColors.lightOnPrimaryContainer,
      ),
      MyListingStatus.pending => (
        AppColors.accentGoldSoft,
        AppColors.onAccentGold,
      ),
      MyListingStatus.draft || MyListingStatus.archived => (
        AppColors.lightSurfaceVariant,
        AppColors.lightOnSurfaceVariant,
      ),
      MyListingStatus.refused => (
        AppColors.lightErrorContainer,
        AppColors.lightOnErrorContainer,
      ),
      MyListingStatus.sold => (
        AppColors.accentGoldSoft,
        AppColors.onAccentGold,
      ),
    };
  }

  String _viewsLabel(int views) => views <= 1 ? '$views vue' : '$views vues';
  String _contactsLabel(int contacts) => contacts == 0 || contacts == 1
      ? '$contacts contact'
      : '$contacts contacts';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (chipBg, chipFg) = _chipColors;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: SizedBox(
                      width: 80,
                      height: 80,
                      child: PropertyImage(
                        asset: entry.listing.imageAsset,
                        cacheWidth: 240,
                        fallbackIconSize: 32,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: chipBg,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                              ),
                              child: Text(
                                entry.status.label,
                                style: AppTypography.labelSm.copyWith(
                                  color: chipFg,
                                ),
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              key: ValueKey(
                                'my_listing_options_${entry.listing.id}',
                              ),
                              tooltip: 'Options pour ${entry.title}',
                              icon: Icon(
                                Icons.more_vert,
                                size: 20,
                                color: scheme.onSurfaceVariant,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              padding: EdgeInsets.zero,
                              onPressed: onOptions,
                            ),
                          ],
                        ),
                        Text(
                          entry.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          entry.listing.monthlyPriceLabel,
                          style: AppTypography.labelMd.copyWith(
                            color: scheme.primary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: scheme.outlineVariant)),
                ),
                child: entry.status == MyListingStatus.draft
                    ? Row(
                        children: [
                          Icon(
                            Icons.edit_note,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            'Non publiée',
                            style: AppTypography.labelSm.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      )
                    : entry.status == MyListingStatus.refused
                    ? Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 16,
                            color: scheme.error,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              'Motif : photos floues ou incomplètes',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelSm.copyWith(
                                color: scheme.error,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Icon(
                            Icons.visibility_outlined,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            _viewsLabel(entry.views ?? 0),
                            style: AppTypography.labelSm.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            _contactsLabel(entry.contacts ?? 0),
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
    );
  }
}
