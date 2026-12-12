import 'package:flutter/material.dart';

import '../../../core/persistence/demo_persistence.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_switch.dart';
import 'notifications_prompt_screen.dart';
import 'profile_widgets.dart';

/// Préférences de notifications (maquette Stitch :
/// « Préférences de notifications »).
class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  bool _systemEnabled = false;
  final Map<String, bool> _prefs = {
    'Messages': true,
    'Alertes de recherche': true,
    'Statut des annonces': true,
    'Offres Premium': false,
    'Nouveautés produit': false,
  };

  @override
  void initState() {
    super.initState();
    DemoPersistence.loadNotifPrefs().then((state) {
      if (state == null || !mounted) return;
      setState(() {
        if (state['systemEnabled'] is bool) {
          _systemEnabled = state['systemEnabled'] as bool;
        }
        final toggles = state['toggles'];
        if (toggles is Map) {
          for (final key in _prefs.keys) {
            if (toggles[key] is bool) {
              _prefs[key] = toggles[key] as bool;
            }
          }
        }
      });
    });
  }

  void _savePrefs() {
    DemoPersistence.saveNotifPrefs({
      'systemEnabled': _systemEnabled,
      'toggles': Map<String, bool>.of(_prefs),
    });
  }

  static const _descriptions = {
    'Messages': 'Nouveaux messages des acheteurs et agences',
    'Alertes de recherche': 'Nouveaux biens correspondant à vos critères',
    'Statut des annonces': 'Validation, expiration ou rejet d’une annonce',
    'Offres Premium': 'Promotions de boost et abonnements agence',
    'Nouveautés produit': 'Nouvelles fonctionnalités et conseils MI CASA',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = _systemEnabled;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Notifications',
            backKey: ValueKey('notifications_back'),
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
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: enabled
                          ? scheme.primaryContainer
                          : AppColors.accentGoldSoft,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: enabled ? scheme.primary : AppColors.accentGold,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          enabled
                              ? Icons.notifications_active_outlined
                              : Icons.notifications_off_outlined,
                          size: 20,
                          color: enabled
                              ? scheme.primary
                              : AppColors.onAccentGold,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                enabled
                                    ? 'Notifications activées'
                                    : 'Notifications désactivées',
                                style: AppTypography.labelLg.copyWith(
                                  color: enabled
                                      ? scheme.onPrimaryContainer
                                      : AppColors.onAccentGold,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                enabled
                                    ? 'Vous recevrez les alertes de vos '
                                          'catégories ci-dessous.'
                                    : 'Activez les notifications dans les '
                                          'réglages de votre téléphone.',
                                style: AppTypography.bodyMd.copyWith(
                                  color: enabled
                                      ? scheme.onPrimaryContainer
                                      : AppColors.onAccentGold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Material(
                          color: AppColors.deepGreen,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: InkWell(
                            key: const ValueKey('notifications_activate'),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            onTap: enabled
                                ? null
                                : () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            NotificationsPromptScreen(
                                              onEnabled: () {
                                                if (mounted) {
                                                  setState(
                                                    () => _systemEnabled = true,
                                                  );
                                                  _savePrefs();
                                                }
                                              },
                                            ),
                                      ),
                                    );
                                  },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              child: Text(
                                enabled ? 'Activé' : 'Activer',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.onDeepGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (final entry in _prefs.entries) ...[
                          if (entry.key != _prefs.keys.first)
                            Divider(height: 1, color: scheme.outlineVariant),
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.key,
                                        style: AppTypography.labelLg.copyWith(
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        _descriptions[entry.key]!,
                                        style: AppTypography.labelSm.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                AppSwitch(
                                  key: ValueKey(
                                    'notifications_toggle_${entry.key}',
                                  ),
                                  value: entry.value,
                                  enabled: _systemEnabled,
                                  width: 44,
                                  height: 24,
                                  onChanged: (value) {
                                    setState(() => _prefs[entry.key] = value);
                                    _savePrefs();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, size: 16, color: scheme.primary),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          'Vous pouvez ajuster ces préférences à tout '
                          'moment. Les alertes de sécurité liées à votre '
                          'compte restent actives.',
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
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
}
