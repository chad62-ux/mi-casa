import 'package:flutter/material.dart';

import '../../../core/models/listing.dart';
import '../../../core/models/user_profile.dart';
import '../../../core/state/favorites_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_toast.dart';
import '../../agency/presentation/agency_home_screen.dart';
import '../../agency/presentation/agency_verification_screen.dart';
import '../../messages/data/conversations.dart';
import '../../publishing/presentation/my_listings_screen.dart';
import '../../publishing/presentation/subscription_screen.dart';
import 'edit_profile_screen.dart';
import 'help_screen.dart';
import 'my_reports_screen.dart';
import 'notifications_inbox_screen.dart';
import 'public_profile_screen.dart';
import 'settings_screen.dart';

/// Onglet Profil (maquette Stitch : « Profil »).
class ProfileTab extends StatelessWidget {
  const ProfileTab({
    super.key,
    required this.profile,
    required this.favorites,
    required this.onOpenFavorites,
    required this.onLogout,
    this.onOpenListing,
    this.sellerMode = false,
    this.onSellerModeChanged,
    this.onProfileChanged,
  });

  final UserProfile profile;
  final FavoritesController favorites;
  final VoidCallback onOpenFavorites;
  final VoidCallback onLogout;
  final ValueChanged<Listing>? onOpenListing;

  /// Mode vendeur actif (bascule en un tap, état porté par HomeShell).
  final bool sellerMode;
  final ValueChanged<bool>? onSellerModeChanged;

  /// Profil mis à jour depuis l'écran d'édition (nom, ville, bio, avatar).
  final ValueChanged<UserProfile>? onProfileChanged;

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text(
          'Vous devrez vous reconnecter pour accéder à vos favoris et vos '
          'messages.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const ValueKey('profile_logout_confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final agency = profile.agencyName;
    // Quota par rôle (plan §3.3/§4.2) : client 3 actives, agent 30,
    // agence selon l'abonnement (Pro = illimité, représenté par 999).
    final quotaLimit = !sellerMode
        ? 3
        : (profile.agencyName != null
              ? 999
              : profile.role == 'agent'
              ? 30
              : 3);

    return AnimatedBuilder(
      animation: favorites,
      builder: (context, _) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.lg,
              ),
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(
                  bottom: BorderSide(color: scheme.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  _ProfileAvatar(profile: profile),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              profile.fullName,
                              style: AppTypography.titleMd.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                            if (agency != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.full,
                                  ),
                                ),
                                child: Text(
                                  agency,
                                  style: AppTypography.labelSm.copyWith(
                                    color: scheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          profile.contactLine,
                          style: AppTypography.bodyMd.copyWith(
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
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.lg,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      _StatCard(
                        value: '${demoMyListings.length}',
                        label: 'Annonces',
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _StatCard(
                        key: const ValueKey('profile_favorites_count'),
                        value: '${favorites.count}',
                        label: 'Favoris',
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _StatCard(value: '4.9', label: 'Note'),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _ProfileModeSelector(
                    sellerMode: sellerMode,
                    onChanged: (value) {
                      onSellerModeChanged?.call(value);
                      showAppToast(
                        context,
                        value ? 'Mode vendeur activé' : 'Mode acheteur activé',
                        type: AppToastType.info,
                      );
                    },
                  ),
                  if (sellerMode) ...[
                    const SizedBox(height: AppSpacing.md),
                    Material(
                      color: AppColors.deepGreen,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: InkWell(
                        key: const ValueKey('profile_seller_banner'),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MyListingsScreen(
                                onOpenListing: onOpenListing,
                                favorites: favorites,
                                quotaLimit: quotaLimit,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.storefront_outlined,
                                size: 28,
                                color: AppColors.accentGold,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Mode vendeur actif',
                                      style: AppTypography.labelLg.copyWith(
                                        color: AppColors.onDeepGreen,
                                      ),
                                    ),
                                    Text(
                                      'Gérez vos annonces, vos boosts et vos revenus.',
                                      style: AppTypography.labelSm.copyWith(
                                        color: AppColors.onDeepGreen.withValues(
                                          alpha: 0.85,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward,
                                size: 20,
                                color: AppColors.accentGold,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  _MenuSection(
                    children: [
                      _MenuRow(
                        key: const ValueKey('profile_edit'),
                        icon: Icons.edit_outlined,
                        label: 'Éditer le profil',
                        onTap: () async {
                          final updated = await Navigator.of(context)
                              .push<UserProfile>(
                                MaterialPageRoute<UserProfile>(
                                  builder: (_) =>
                                      EditProfileScreen(profile: profile),
                                ),
                              );
                          if (updated != null) {
                            onProfileChanged?.call(updated);
                          }
                        },
                      ),
                      _MenuRow(
                        key: const ValueKey('profile_public'),
                        icon: Icons.visibility_outlined,
                        label: 'Aperçu du profil public',
                        onTap: () async {
                          final result = await Navigator.of(context)
                              .push<UserProfile>(
                                MaterialPageRoute<UserProfile>(
                                  builder: (_) =>
                                      PublicProfileScreen(profile: profile),
                                ),
                              );
                          if (result != null) {
                            onProfileChanged?.call(result);
                          }
                        },
                      ),
                      _MenuRow(
                        key: const ValueKey('profile_listings'),
                        icon: Icons.home_work_outlined,
                        label: 'Mes annonces',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MyListingsScreen(
                                onOpenListing: onOpenListing,
                                favorites: favorites,
                                quotaLimit: quotaLimit,
                              ),
                            ),
                          );
                        },
                      ),
                      _MenuRow(
                        key: const ValueKey('profile_favorites'),
                        icon: Icons.favorite_border,
                        label: 'Favoris',
                        onTap: onOpenFavorites,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _MenuSection(
                    children: [
                      _MenuRow(
                        key: const ValueKey('profile_agency'),
                        icon: Icons.apartment,
                        label: 'Mon agence',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AgencyHomeScreen(),
                            ),
                          );
                        },
                      ),
                      _MenuRow(
                        key: const ValueKey('profile_verification'),
                        icon: Icons.verified_user_outlined,
                        label: 'Vérification agence',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AgencyVerificationScreen(),
                            ),
                          );
                        },
                      ),
                      _MenuRow(
                        key: const ValueKey('profile_subscription'),
                        icon: Icons.workspace_premium_outlined,
                        label: 'Abonnement',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SubscriptionScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _MenuSection(
                    children: [
                      _MenuRow(
                        key: const ValueKey('profile_notifications'),
                        icon: Icons.notifications_outlined,
                        label: 'Notifications',
                        trailing: unreadBadgeLabel(demoNotifUnreadCount),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const NotificationsInboxScreen(),
                            ),
                          );
                        },
                      ),
                      _MenuRow(
                        key: const ValueKey('profile_settings'),
                        icon: Icons.settings_outlined,
                        label: 'Paramètres',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SettingsScreen(
                                onLogout: onLogout,
                                onDeleted: onLogout,
                              ),
                            ),
                          );
                        },
                      ),
                      _MenuRow(
                        key: const ValueKey('profile_help'),
                        icon: Icons.help_outline,
                        label: 'Aide',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const HelpScreen(),
                            ),
                          );
                        },
                      ),
                      _MenuRow(
                        key: const ValueKey('profile_reports'),
                        icon: Icons.flag_outlined,
                        label: 'Mes signalements',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const MyReportsScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Material(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: InkWell(
                      key: const ValueKey('profile_logout'),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      onTap: () => _confirmLogout(context),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.logout, size: 20, color: scheme.error),
                            const SizedBox(width: AppSpacing.md),
                            Text(
                              'Déconnexion',
                              style: AppTypography.labelLg.copyWith(
                                color: scheme.error,
                              ),
                            ),
                          ],
                        ),
                      ),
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
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final asset = profile.avatarAsset;

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: scheme.primary, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: profile.avatarBytes != null
          ? Image.memory(
              profile.avatarBytes!,
              fit: BoxFit.cover,
              width: 64,
              height: 64,
            )
          : asset != null
          ? Image.asset(
              asset,
              fit: BoxFit.cover,
              cacheWidth: 192,
              errorBuilder: (_, _, _) => ColoredBox(
                color: scheme.primary,
                child: Center(
                  child: Text(
                    profile.initials,
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onPrimary,
                    ),
                  ),
                ),
              ),
            )
          : ColoredBox(
              color: scheme.primary,
              child: Center(
                child: Text(
                  profile.initials,
                  style: AppTypography.labelLg.copyWith(
                    color: scheme.onPrimary,
                  ),
                ),
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTypography.headlineMd.copyWith(
                color: scheme.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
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

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Bascule rapide Acheteur / Vendeur en un tap (présentation nº1).
class _ProfileModeSelector extends StatelessWidget {
  const _ProfileModeSelector({
    required this.sellerMode,
    required this.onChanged,
  });

  final bool sellerMode;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget segment({
      required bool selected,
      required String label,
      required IconData icon,
      required Key key,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: FilledButton.icon(
          key: key,
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: selected ? scheme.primary : Colors.transparent,
            foregroundColor: selected
                ? scheme.onPrimary
                : scheme.onSurfaceVariant,
            elevation: 0,
            minimumSize: const Size.fromHeight(40),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          icon: Icon(icon, size: 16),
          label: Text(label),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        children: [
          segment(
            selected: !sellerMode,
            label: 'Acheteur',
            icon: Icons.shopping_bag_outlined,
            key: const ValueKey('profile_mode_buyer'),
            onTap: () => onChanged(false),
          ),
          const SizedBox(width: AppSpacing.xs),
          segment(
            selected: sellerMode,
            label: 'Vendeur',
            icon: Icons.storefront_outlined,
            key: const ValueKey('profile_mode_seller'),
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Pastille compteur optionnelle affichée avant le chevron.
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, size: 20, color: scheme.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: AppTypography.labelLg.copyWith(color: scheme.onSurface),
              ),
            ),
            if (trailing != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: scheme.error,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  trailing!,
                  style: AppTypography.labelSm.copyWith(
                    color: scheme.onError,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Icon(Icons.chevron_right, size: 20, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
