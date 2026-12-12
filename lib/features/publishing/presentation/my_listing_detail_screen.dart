import 'package:flutter/material.dart';

import '../../../core/models/listing.dart';
import '../../../core/state/favorites_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../../core/widgets/property_image.dart';
import '../../listing/presentation/listing_detail_screen.dart';
import '../domain/boost_plan.dart';
import '../domain/my_listing_status.dart';
import 'boost_screen.dart';
import 'my_listings_screen.dart' show demoMyListings, MyListingEntry;
import 'publish_listing_screen.dart';

typedef _Stats = ({int views, int contacts, int favorites});

/// Détail de mon annonce, vue propriétaire (maquette Stitch :
/// « Détail de mon annonce »).
class MyListingDetailScreen extends StatefulWidget {
  const MyListingDetailScreen({
    super.key,
    required this.listing,
    required this.status,
    this.favorites,
    this.onStatusChanged,
    this.onDeleted,
  });

  final Listing listing;
  final MyListingStatus status;
  final FavoritesController? favorites;

  /// Notifie la liste des changements de statut (quota, badges).
  final ValueChanged<MyListingStatus>? onStatusChanged;

  /// Notifie la suppression définitive de l'annonce.
  final VoidCallback? onDeleted;

  @override
  State<MyListingDetailScreen> createState() => _MyListingDetailScreenState();
}

class _MyListingDetailScreenState extends State<MyListingDetailScreen> {
  late MyListingStatus _status = widget.status;

  _Stats get _stats => switch (widget.listing.id) {
    'villa-sabliere' => (views: 342, contacts: 14, favorites: 29),
    'bureau-centre-ville' => (views: 518, contacts: 23, favorites: 0),
    _ => (views: 0, contacts: 0, favorites: 0),
  };

  /// Entrée partagée correspondante (état boost réel de la session).
  MyListingEntry? get _entry {
    for (final entry in demoMyListings) {
      if (entry.listing.id == widget.listing.id) return entry;
    }
    return null;
  }

  bool get _showBoostBanner => _entry?.boosted == true;

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _openPreview() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListingDetailScreen(
          listing: widget.listing,
          favorites: widget.favorites ?? FavoritesController(),
          preview: true,
          onEdit: _openWizard,
        ),
      ),
    );
  }

  void _openWizard() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PublishListingScreen(initialListing: widget.listing),
      ),
    );
  }

  void _openBoost() {
    final entry = _entry;
    if (entry?.boosted == true) {
      _showMessage(
        'Boost déjà actif jusqu’au ${entry?.boostExpiryLabel ?? 'au 18 déc. 2026'} (non-cumul)',
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BoostScreen(listing: widget.listing),
      ),
    );
  }

  Future<void> _confirm({
    required String title,
    required String content,
    required String confirmLabel,
    required VoidCallback onConfirm,
    bool destructive = false,
    Key? confirmKey,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: confirmKey,
            onPressed: () => Navigator.of(context).pop(true),
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  )
                : null,
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    if (confirmed ?? false) onConfirm();
  }

  void _markRented() {
    _confirm(
      title: 'Marquer comme loué ?',
      content: 'Votre annonce sera retirée des résultats et marquée louée.',
      confirmLabel: 'Marquer loué',
      onConfirm: () {
        setState(() => _status = MyListingStatus.rented);
        widget.onStatusChanged?.call(MyListingStatus.rented);
        _showMessage('Annonce marquée comme louée');
      },
    );
  }

  void _sell() {
    _confirm(
      title: 'Marquer comme vendu ?',
      content: 'Votre annonce sera retirée des résultats et marquée vendue.',
      confirmLabel: 'Marquer vendu',
      onConfirm: () {
        setState(() => _status = MyListingStatus.sold);
        widget.onStatusChanged?.call(MyListingStatus.sold);
        _showMessage('Annonce marquée comme vendue');
      },
    );
  }

  void _archive() {
    _confirm(
      title: 'Archiver l’annonce ?',
      content: 'Elle ne sera plus visible dans les résultats de recherche.',
      confirmLabel: 'Archiver',
      onConfirm: () {
        widget.onStatusChanged?.call(MyListingStatus.archived);
        Navigator.of(context).pop();
        _showMessage('Annonce archivée');
      },
    );
  }

  void _delete() {
    _confirm(
      title: 'Supprimer l’annonce ?',
      content:
          'Cette action est définitive. L’annonce '
          '« ${widget.listing.title} », ses photos et ses statistiques '
          'seront définitivement supprimées.',
      confirmLabel: 'Supprimer',
      destructive: true,
      confirmKey: const ValueKey('listing_delete_confirm'),
      onConfirm: () {
        widget.onDeleted?.call();
        Navigator.of(context).pop();
        _showMessage('Annonce supprimée');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final stats = _stats;

    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                CircleIconButton(
                  key: const ValueKey('my_detail_back'),
                  icon: Icons.arrow_back,
                  tooltip: 'Retour',
                  size: 40,
                  iconSize: 20,
                  backgroundColor: scheme.surfaceContainerHighest,
                  foregroundColor: scheme.onSurfaceVariant,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Mon annonce',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('my_detail_preview'),
                  onPressed: _openPreview,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: scheme.primary,
                    side: BorderSide(color: scheme.primary),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: AppTypography.labelMd,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('Aperçu'),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: SizedBox(
                            width: 80,
                            height: 80,
                            child: PropertyImage(
                              asset: widget.listing.imageAsset,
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
                              Container(
                                key: const ValueKey('my_detail_status_chip'),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: _status == MyListingStatus.published
                                      ? scheme.primaryContainer
                                      : scheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.full,
                                  ),
                                ),
                                child: Text(
                                  _status.label,
                                  style: AppTypography.labelSm.copyWith(
                                    color: _status == MyListingStatus.published
                                        ? scheme.onPrimaryContainer
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                widget.listing.sellerLine,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.labelLg.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                widget.listing.displayPriceLabel,
                                style: AppTypography.labelMd.copyWith(
                                  color: scheme.primary,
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
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Statut de l’annonce',
                          style: AppTypography.labelMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            _timelineStep(
                              context,
                              label: 'Brouillon',
                              date: '12 nov.',
                              done: true,
                            ),
                            _timelineStep(
                              context,
                              label: 'En attente',
                              date: '12 nov.',
                              done: _status != MyListingStatus.draft,
                              filled: _status == MyListingStatus.pending,
                            ),
                            _timelineStep(
                              context,
                              label: 'Publiée',
                              date: '13 nov.',
                              done:
                                  _status == MyListingStatus.published ||
                                  _status == MyListingStatus.archived ||
                                  _status == MyListingStatus.rented ||
                                  _status == MyListingStatus.sold,
                              verified: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (_showBoostBanner) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.accentGoldSoft,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: AppColors.accentGold),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.accentGold,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: const Icon(
                              Icons.bolt,
                              size: 20,
                              color: AppColors.onAccentGold,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Boost À la une actif',
                                  style: AppTypography.labelMd.copyWith(
                                    color: AppColors.onAccentGold,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Expire le ${_entry?.boostExpiryLabel ?? '18 déc. 2026'}',
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.onAccentGold,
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
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      _statCard(
                        context,
                        icon: Icons.visibility_outlined,
                        value: '${stats.views}',
                        label: 'Vues',
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _statCard(
                        context,
                        icon: Icons.chat_bubble_outline,
                        value: '${stats.contacts}',
                        label: 'Contacts',
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _statCard(
                        context,
                        icon: Icons.favorite,
                        value: '${stats.favorites}',
                        label: 'Favoris',
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    key: const ValueKey('my_detail_commission'),
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.5,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.payments_outlined,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Commission MI CASA : '
                            '${(kPlatformCommissionRate * 100).toStringAsFixed(0)} % '
                            'du prix de vente, incluse dans le prix affiché.',
                            style: AppTypography.labelSm.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const ValueKey('my_detail_boost'),
                          onPressed: _openBoost,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          icon: const Icon(Icons.bolt, size: 18),
                          label: const Text('Booster'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('my_detail_edit'),
                          onPressed: _openWizard,
                          style: _outlinedStyle(context, primaryBorder: true),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Modifier'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('my_detail_rent'),
                          onPressed: _markRented,
                          style: _outlinedStyle(context),
                          icon: const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                          ),
                          label: const Text('Marquer loué'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('my_detail_archive'),
                          onPressed: _archive,
                          style: _outlinedStyle(context),
                          icon: const Icon(Icons.archive_outlined, size: 18),
                          label: const Text('Archiver'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    key: const ValueKey('my_detail_sell'),
                    onPressed: _sell,
                    style: _outlinedStyle(context),
                    icon: const Icon(Icons.sell_outlined, size: 18),
                    label: const Text('Marquer vendu'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    key: const ValueKey('my_detail_delete'),
                    onPressed: _delete,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: scheme.error,
                      side: BorderSide(color: scheme.error),
                      minimumSize: const Size.fromHeight(48),
                      textStyle: AppTypography.labelMd,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Supprimer'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  ButtonStyle _outlinedStyle(
    BuildContext context, {
    bool primaryBorder = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return OutlinedButton.styleFrom(
      foregroundColor: primaryBorder ? scheme.primary : scheme.onSurface,
      backgroundColor: AppColors.surfaceWhite,
      side: BorderSide(
        color: primaryBorder ? scheme.primary : scheme.outlineVariant,
      ),
      minimumSize: const Size.fromHeight(48),
      textStyle: AppTypography.labelMd,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    );
  }

  Widget _timelineStep(
    BuildContext context, {
    required String label,
    required String date,
    required bool done,
    bool verified = false,
    bool filled = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final active = done || filled;

    return Expanded(
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active
                  ? AppColors.deepGreen
                  : scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              verified
                  ? Icons.verified
                  : done
                  ? Icons.check
                  : Icons.schedule,
              size: 16,
              color: active ? AppColors.onDeepGreen : scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSm.copyWith(
              color: active ? scheme.onSurface : scheme.onSurfaceVariant,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            date,
            style: AppTypography.labelSm.copyWith(
              color: scheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: scheme.primary),
            const SizedBox(height: AppSpacing.xs),
            Text(
              value,
              style: AppTypography.headlineMd.copyWith(
                color: scheme.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              label,
              style: AppTypography.labelSm.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
