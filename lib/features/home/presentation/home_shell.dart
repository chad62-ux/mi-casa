import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/analytics/analytics_service.dart';
import '../../../core/models/listing.dart';
import '../../../core/models/user_profile.dart';
import '../../../core/router/app_router.dart';
import '../../../core/state/favorites_controller.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../search/presentation/ou_cherchez_vous_screen.dart';
import '../../favorites/presentation/favorites_tab.dart';
import '../../listing/presentation/listing_detail_screen.dart';
import '../../messages/data/conversations.dart';
import '../../messages/presentation/messages_tab.dart';
import '../../profile/presentation/profile_tab.dart';
import '../../search/data/demo_listings.dart';
import '../../search/presentation/search_tab.dart';
import 'home_tab.dart';

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.keyName,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String keyName;
}

const _navItems = [
  _NavItem(
    label: 'Accueil',
    icon: Icons.home_outlined,
    activeIcon: Icons.home,
    keyName: 'home',
  ),
  _NavItem(
    label: 'Recherche',
    icon: Icons.search_outlined,
    activeIcon: Icons.search,
    keyName: 'search',
  ),
  _NavItem(
    label: 'Favoris',
    icon: Icons.favorite_border,
    activeIcon: Icons.favorite,
    keyName: 'favorites',
  ),
  _NavItem(
    label: 'Messages',
    icon: Icons.chat_bubble_outline,
    activeIcon: Icons.chat_bubble,
    keyName: 'messages',
  ),
  _NavItem(
    label: 'Profil',
    icon: Icons.person_outline,
    activeIcon: Icons.person,
    keyName: 'profile',
  ),
];

/// Coquille principale avec navigation basse à 5 onglets.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.profile});

  final UserProfile? profile;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  /// Total des conversations non lues de démonstration (badge d'onglet).
  /// Getter plutôt que champ : correct aussi après hot reload.
  int get _unreadTotal =>
      conversations.fold<int>(0, (total, c) => total + c.unread);
  String? _selectedCity;
  UserProfile? _profileOverride;
  bool _sellerMode = false;

  /// Détection hors-ligne réelle (bandeau) via connectivity_plus.
  bool _offline = false;
  StreamSubscription<List<ConnectivityResult>>? _connSub;

  late final FavoritesController _favorites = FavoritesController(
    initialIds: demoListings.map((listing) => listing.id),
  );

  @override
  void initState() {
    super.initState();
    analytics.track('app_open', {'source': 'home_shell'});
    _initConnectivity();
  }

  Future<void> _initConnectivity() async {
    try {
      final initial = await Connectivity().checkConnectivity();
      if (mounted) {
        setState(() => _offline = initial.contains(ConnectivityResult.none));
      }
      _connSub = Connectivity().onConnectivityChanged.listen((results) {
        if (!mounted) return;
        setState(() => _offline = results.contains(ConnectivityResult.none));
      });
    } catch (_) {
      // Plugin indisponible (tests) : en ligne par défaut.
    }
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _favorites.dispose();
    super.dispose();
  }

  void _selectTab(int index) => setState(() => _index = index);

  void _openDetail(Listing listing) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListingDetailScreen(
          listing: listing,
          favorites: _favorites,
          onOpenListing: _openDetail,
        ),
      ),
    );
  }

  void _openProperty(PropertyPreview property) {
    final listing = demoListings.firstWhere(
      (entry) => entry.id == property.id,
      orElse: () => demoListings.first,
    );
    _openDetail(listing);
  }

  Future<void> _openCityPicker(String currentCity) async {
    final city = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => OuCherchezVousScreen(initialCity: currentCity),
      ),
    );
    if (city == null || !mounted) return;
    setState(() => _selectedCity = city);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final baseProfile =
        _profileOverride ?? widget.profile ?? UserProfile.demo;
    final profile = _selectedCity == null
        ? baseProfile
        : baseProfile.copyWith(city: _selectedCity);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (_offline)
              Container(
                key: const ValueKey('offline_banner'),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                  vertical: AppSpacing.sm,
                ),
                color: scheme.errorContainer,
                child: Row(
                  children: [
                    Icon(
                      Icons.wifi_off_outlined,
                      size: 16,
                      color: scheme.onErrorContainer,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        'Hors ligne — certaines informations peuvent être anciennes',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm.copyWith(
                          color: scheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: IndexedStack(
                index: _index,
                children: [
                  HomeTab(
                    profile: profile,
                    favorites: _favorites,
                    onSeeAll: () => _selectTab(1),
                    onOpenProperty: _openProperty,
                    onCityTap: () => _openCityPicker(profile.city),
                  ),
                  SearchTab(favorites: _favorites, onOpenListing: _openDetail),
                  FavoritesTab(
                    favorites: _favorites,
                    onExplore: () => _selectTab(1),
                    onOpenListing: _openDetail,
                  ),
                  MessagesTab(),
                  ProfileTab(
                    profile: profile,
                    favorites: _favorites,
                    onOpenFavorites: () => _selectTab(2),
                    onOpenListing: _openDetail,
                    onLogout: () => context.go(AppRoutes.welcome),
                    sellerMode: _sellerMode,
                    onSellerModeChanged: (value) =>
                        setState(() => _sellerMode = value),
                    onProfileChanged: (updated) =>
                        setState(() => _profileOverride = updated),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              for (var i = 0; i < _navItems.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == _index,
                    button: true,
                    child: InkWell(
                      key: ValueKey('nav_${_navItems[i].keyName}'),
                      onTap: () => _selectTab(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Icon(
                                  i == _index
                                      ? _navItems[i].activeIcon
                                      : _navItems[i].icon,
                                  size: 22,
                                  color: i == _index
                                      ? scheme.primary
                                      : scheme.onSurfaceVariant,
                                ),
                                if (_navItems[i].keyName == 'messages' &&
                                    _unreadTotal > 0)
                                  Positioned(
                                    right: -12,
                                    top: -6,
                                    child: Container(
                                      key: const ValueKey('nav_messages_badge'),
                                      constraints: const BoxConstraints(
                                        minWidth: 17,
                                        minHeight: 17,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: scheme.error,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.full,
                                        ),
                                      ),
                                      child: Text(
                                        unreadBadgeLabel(_unreadTotal),
                                        style: AppTypography.labelSm.copyWith(
                                          color: scheme.onError,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 10,
                                          height: 1,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _navItems[i].label,
                              style: AppTypography.labelSm.copyWith(
                                color: i == _index
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
