import 'package:flutter/material.dart';

import '../../../core/persistence/demo_persistence.dart';
import '../../../core/state/favorites_controller.dart';
import '../../../core/state/theme_sheet.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../agency/presentation/create_agency_screen.dart';
import '../../listing/presentation/listing_detail_screen.dart';
import '../../publishing/presentation/photo_permission_screen.dart';
import '../../search/data/demo_listings.dart';
import '../../states/presentation/demo_states_screen.dart';
import '../../states/presentation/unsupported_version_screen.dart';
import 'about_screen.dart';
import 'agency_invitation_screen.dart';
import 'blocked_users_screen.dart';
import 'cache_sheet.dart';
import 'delete_account_screen.dart';
import 'help_screen.dart';
import 'legal_info_screen.dart';
import 'location_prompt_screen.dart';
import 'notifications_prompt_screen.dart';
import 'notification_preferences_screen.dart';
import 'privacy_center_screen.dart';
import 'profile_widgets.dart';
import 'security_screen.dart';
import 'service_status_screen.dart';

/// Écran Paramètres (maquette Stitch : « Paramètres »).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.onLogout,
    required this.onDeleted,
  });

  /// Déconnexion (retour à l'écran Bienvenue).
  final VoidCallback onLogout;

  /// Suppression de compte confirmée (même effet que la déconnexion ici).
  final VoidCallback onDeleted;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _locationEnabled = false;

  @override
  void initState() {
    super.initState();
    DemoPersistence.loadLocationEnabled().then((enabled) {
      if (enabled != null && mounted) {
        setState(() => _locationEnabled = enabled);
      }
    });
  }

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
            key: const ValueKey('settings_logout_confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) widget.onLogout();
  }

  void _showLanguageSheet(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget chip(String label, Color bg, Color fg) => Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.sm,
              ),
              child: Text(
                'Langue',
                style: AppTypography.headlineMd.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.check_circle, color: scheme.primary),
              title: const Text('Français'),
              subtitle: const Text('Langue de l’interface'),
              trailing: chip(
                'Actuelle',
                scheme.primaryContainer,
                scheme.onPrimaryContainer,
              ),
              onTap: () => Navigator.of(sheetContext).pop(),
            ),
            ListTile(
              enabled: false,
              leading: Icon(Icons.language, color: scheme.onSurfaceVariant),
              title: const Text('English'),
              subtitle: const Text('Prochainement'),
              trailing: chip(
                'Bientôt',
                scheme.surfaceContainerHighest,
                scheme.onSurfaceVariant,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.sm,
                AppSpacing.pageMargin,
                AppSpacing.lg,
              ),
              child: Text(
                'D’autres langues arrivent bientôt.',
                style: AppTypography.labelSm.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Paramètres',
            backKey: ValueKey('settings_back'),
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
                children: [
                  _SettingsGroup(
                    rows: [
                      _SettingsRow(
                        key: const ValueKey('settings_notifications'),
                        icon: Icons.notifications_outlined,
                        label: 'Notifications',
                        onTap: () => _push(
                          context,
                          const NotificationPreferencesScreen(),
                        ),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_theme'),
                        icon: Icons.palette_outlined,
                        label: 'Thème',
                        trailingText: 'Clair',
                        onTap: () => showThemeSheet(context),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_language'),
                        icon: Icons.language,
                        label: 'Langue',
                        trailingText: 'Français',
                        onTap: () => _showLanguageSheet(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _SettingsGroup(
                    rows: [
                      _SettingsRow(
                        key: const ValueKey('settings_security'),
                        icon: Icons.shield_outlined,
                        label: 'Sécurité',
                        onTap: () => _push(
                          context,
                          SecurityScreen(onDeleted: widget.onDeleted),
                        ),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_location'),
                        icon: Icons.location_on_outlined,
                        label: 'Localisation',
                        trailingText: _locationEnabled
                            ? 'Activée'
                            : 'Non activée',
                        onTap: () => _push(
                          context,
                          LocationPromptScreen(
                            onEnabled: () {
                              setState(() => _locationEnabled = true);
                              DemoPersistence.saveLocationEnabled(
                                _locationEnabled,
                              );
                            },
                          ),
                        ),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_blocked'),
                        icon: Icons.block,
                        label: 'Utilisateurs bloqués',
                        onTap: () => _push(context, const BlockedUsersScreen()),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_privacy'),
                        icon: Icons.privacy_tip_outlined,
                        label: 'Centre de confidentialité',
                        onTap: () => _push(
                          context,
                          PrivacyCenterScreen(onDeleted: widget.onDeleted),
                        ),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_storage'),
                        icon: Icons.storage_outlined,
                        label: 'Stockage et cache',
                        trailingText: '142 Mo',
                        onTap: () => showCacheSheet(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _SettingsGroup(
                    rows: [
                      _SettingsRow(
                        key: const ValueKey('settings_legal'),
                        icon: Icons.gavel,
                        label: 'Légal',
                        onTap: () => _push(context, const LegalInfoScreen()),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_help'),
                        icon: Icons.help_outline,
                        label: 'Aide',
                        onTap: () => _push(context, const HelpScreen()),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_service_status'),
                        icon: Icons.monitor_heart_outlined,
                        label: 'État du service',
                        trailingText: 'Opérationnel',
                        onTap: () =>
                            _push(context, const ServiceStatusScreen()),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_about'),
                        icon: Icons.info_outline,
                        label: 'À propos',
                        onTap: () => _push(context, const AboutScreen()),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _SettingsGroup(
                    rows: [
                      _SettingsRow(
                        key: const ValueKey('settings_logout'),
                        icon: Icons.logout,
                        label: 'Déconnexion',
                        destructive: true,
                        onTap: () => _confirmLogout(context),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_delete_account'),
                        icon: Icons.delete_forever_outlined,
                        label: 'Supprimer mon compte',
                        destructive: true,
                        onTap: () => _push(
                          context,
                          DeleteAccountScreen(onDeleted: widget.onDeleted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'APERÇU (DÉMO)',
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _SettingsGroup(
                    rows: [
                      _SettingsRow(
                        key: const ValueKey('settings_demo_states'),
                        icon: Icons.monitor_heart_outlined,
                        label: 'États de l’application',
                        onTap: () => _push(context, const DemoStatesScreen()),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_create_agency'),
                        icon: Icons.add_business_outlined,
                        label: 'Créer mon agence',
                        onTap: () => _push(context, const CreateAgencyScreen()),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_notifications_prompt'),
                        icon: Icons.notifications_active_outlined,
                        label: 'Activer les notifications',
                        onTap: () =>
                            _push(context, const NotificationsPromptScreen()),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_agency_invitation'),
                        icon: Icons.mail,
                        label: 'Invitation d’agence',
                        onTap: () =>
                            _push(context, const AgencyInvitationScreen()),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_rented_demo'),
                        icon: Icons.key_outlined,
                        label: 'Bien loué',
                        onTap: () => _push(
                          context,
                          ListingDetailScreen(
                            listing: demoListings.first.copyWith(rented: true),
                            favorites: FavoritesController(),
                          ),
                        ),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_sold_demo'),
                        icon: Icons.sell_outlined,
                        label: 'Bien vendu',
                        onTap: () => _push(
                          context,
                          ListingDetailScreen(
                            listing: demoListings.first.copyWith(sold: true),
                            favorites: FavoritesController(),
                          ),
                        ),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_location_prompt'),
                        icon: Icons.location_on_outlined,
                        label: 'Autoriser la localisation',
                        onTap: () =>
                            _push(context, const LocationPromptScreen()),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_photo_permission'),
                        icon: Icons.photo_library_outlined,
                        label: 'Autorisation photos refusée',
                        onTap: () => _push(
                          context,
                          const PhotoPermissionScreen(
                            kind: PhotoPermissionKind.gallery,
                          ),
                        ),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_camera_permission'),
                        icon: Icons.photo_camera_outlined,
                        label: 'Autorisation caméra refusée',
                        onTap: () => _push(
                          context,
                          const PhotoPermissionScreen(
                            kind: PhotoPermissionKind.camera,
                          ),
                        ),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings_unsupported_version'),
                        icon: Icons.phone_android_outlined,
                        label: 'Version Android non supportée',
                        onTap: () =>
                            _push(context, const UnsupportedVersionScreen()),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'MI CASA · v1.0.0',
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.rows});

  final List<Widget> rows;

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
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailingText,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailingText;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = destructive ? scheme.error : scheme.onSurface;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: destructive ? scheme.error : scheme.primary,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelLg.copyWith(color: color),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: AppTypography.labelMd.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Icon(
              Icons.chevron_right,
              size: 20,
              color: destructive ? scheme.error : scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
