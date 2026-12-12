import 'package:flutter/material.dart';

import '../../../core/persistence/demo_persistence.dart';
import '../../../core/state/favorites_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../listing/presentation/listing_detail_screen.dart';
import '../../messages/presentation/discussion_screen.dart';
import '../../publishing/presentation/my_listings_screen.dart';
import '../../search/data/demo_listings.dart';
import '../../search/domain/filter_criteria.dart';
import '../../search/presentation/search_tab.dart';
import 'profile_widgets.dart';

/// État de lecture partagé des notifications de démonstration
/// (source unique pour les badges de l'accueil et du profil).
final List<bool> demoNotifRead = [false, false, false, true];

/// Nombre de notifications de démonstration non lues.
int get demoNotifUnreadCount => demoNotifRead.where((read) => !read).length;

/// Centre de notifications (maquette Stitch : « Notifications »).
///
/// Démonstration : liste fixe, lecture marquée localement.
/// Le push réel viendra avec FCM (Lot B).
class NotificationsInboxScreen extends StatefulWidget {
  const NotificationsInboxScreen({super.key});

  @override
  State<NotificationsInboxScreen> createState() =>
      _NotificationsInboxScreenState();
}

class _NotificationsInboxScreenState extends State<NotificationsInboxScreen> {
  final List<bool> _read = [...demoNotifRead];

  static const _items = [
    (
      icon: Icons.chat_bubble_outline,
      gold: false,
      section: 'Aujourd’hui',
      title: 'Nouveau message',
      body:
          'Nadia Obiang : « La villa à La Sablière est disponible pour '
          'une visite demain matin. »',
      time: '10:42',
    ),
    (
      icon: Icons.notifications_active_outlined,
      gold: true,
      section: 'Aujourd’hui',
      title: 'Alerte recherche',
      body:
          '3 nouveaux appartements correspondent à votre recherche '
          '« Libreville ≤ 700 000 FCFA ».',
      time: '08:15',
    ),
    (
      icon: Icons.verified_user_outlined,
      gold: false,
      section: 'Hier',
      title: 'Annonce approuvée',
      body:
          'Votre annonce « Duplex familial à Angondjé » a été vérifiée '
          'et publiée.',
      time: '18:30',
    ),
    (
      icon: Icons.payments_outlined,
      gold: true,
      section: 'Hier',
      title: 'Mise en avant activée',
      body:
          'Paiement de 15 000 FCFA confirmé pour votre option À la une '
          '(7 jours).',
      time: '14:05',
    ),
  ];

  @override
  void initState() {
    super.initState();
    DemoPersistence.loadNotifRead().then((read) {
      if (read != null && read.length == _read.length && mounted) {
        setState(() {
          for (var i = 0; i < _read.length; i++) {
            _read[i] = read[i];
            demoNotifRead[i] = read[i];
          }
        });
      }
    });
  }

  void _markAllRead() {
    setState(() {
      for (var i = 0; i < _read.length; i++) {
        _read[i] = true;
        demoNotifRead[i] = true;
      }
    });
    DemoPersistence.saveNotifRead(_read);
  }

  /// Destination réelle de chaque notification de démonstration.
  void _openDestination(BuildContext context, int index) {
    final navigator = Navigator.of(context);
    switch (index) {
      case 0:
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const DiscussionScreen(contactId: 'nadia'),
          ),
        );
      case 1:
        final favorites = FavoritesController();
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('Résultats de l’alerte')),
              body: SearchTab(
                favorites: favorites,
                initialFilters: const FilterCriteria(
                  transaction: 'Location',
                  types: {'Appartement'},
                  city: 'Libreville',
                  neighborhoods: {},
                  maxPrice: 700000,
                ),
                onOpenListing: (listing) => navigator.push(
                  MaterialPageRoute<void>(
                    builder: (_) => ListingDetailScreen(
                      listing: listing,
                      favorites: favorites,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      case 2:
        final favorites = FavoritesController();
        final listing = demoListings.firstWhere(
          (entry) => entry.id == 'duplex-angondje',
        );
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) =>
                ListingDetailScreen(listing: listing, favorites: favorites),
          ),
        );
      case 3:
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => MyListingsScreen(favorites: FavoritesController()),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final children = <Widget>[
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          key: const ValueKey('notifications_mark_all'),
          onPressed: _markAllRead,
          child: const Text('Tout marquer comme lu'),
        ),
      ),
    ];
    String? currentSection;
    for (var i = 0; i < _items.length; i++) {
      if (_items[i].section != currentSection) {
        currentSection = _items[i].section;
        children.add(
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.md,
              bottom: AppSpacing.sm,
            ),
            child: Text(
              currentSection,
              style: AppTypography.labelLg.copyWith(color: scheme.onSurface),
            ),
          ),
        );
      }
      children.add(_notificationRow(context, i));
      if (i < _items.length - 1) {
        children.add(const SizedBox(height: AppSpacing.sm));
      }
    }

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Notifications',
            backKey: ValueKey('notifications_back'),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.md,
                AppSpacing.pageMargin,
                AppSpacing.lg,
              ),
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _notificationRow(BuildContext context, int index) {
    final scheme = Theme.of(context).colorScheme;
    final item = _items[index];
    final unread = !_read[index];

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () {
          setState(() {
            _read[index] = true;
            demoNotifRead[index] = true;
          });
          DemoPersistence.saveNotifRead(_read);
          _openDestination(context, index);
        },
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: item.gold
                      ? AppColors.accentGoldSoft
                      : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Icon(
                  item.icon,
                  size: 20,
                  color: item.gold
                      ? AppColors.onAccentGold
                      : scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: AppTypography.labelLg.copyWith(
                              color: scheme.onSurface,
                              fontWeight: unread
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                        Text(
                          item.time,
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.body,
                      style: AppTypography.bodyMd.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (unread) ...[
                const SizedBox(width: AppSpacing.sm),
                Container(
                  key: ValueKey('notifications_unread_dot_$index'),
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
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
