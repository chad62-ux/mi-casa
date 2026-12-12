import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/models/user_profile.dart';
import '../../search/data/demo_listings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import 'edit_profile_screen.dart';

/// Écran « Aperçu du profil public » (maquette Stitch).
class PublicProfileScreen extends StatefulWidget {
  const PublicProfileScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  bool _hoursAdded = false;
  bool _areaAdded = false;
  UserProfile? _edited;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final profile = _edited ?? widget.profile;
    final complete = _hoursAdded && _areaAdded;

    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Row(
              children: [
                CircleIconButton(
                  key: const ValueKey('public_profile_back'),
                  icon: Icons.arrow_back,
                  tooltip: 'Retour',
                  size: 40,
                  iconSize: 20,
                  backgroundColor: scheme.surfaceContainerHighest,
                  foregroundColor: scheme.onSurfaceVariant,
                  onPressed: () {
                    if (_edited != null) {
                      Navigator.of(context).pop(_edited);
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Profil public',
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentGoldSoft,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    'Aperçu',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onAccentGold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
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
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: scheme.primaryContainer,
                        backgroundImage: profile.avatarBytes != null
                            ? MemoryImage(profile.avatarBytes!)
                            : (profile.avatarAsset != null
                                  ? AssetImage(profile.avatarAsset!)
                                  : null),
                        child:
                            (profile.avatarBytes == null &&
                                profile.avatarAsset == null)
                            ? Text(
                                profile.initials,
                                style: AppTypography.titleMd.copyWith(
                                  color: scheme.onPrimaryContainer,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: AppSpacing.xs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  profile.fullName,
                                  style: AppTypography.titleMd.copyWith(
                                    color: scheme.onSurface,
                                  ),
                                ),
                                Icon(
                                  Icons.verified,
                                  size: 18,
                                  color: scheme.primary,
                                ),
                              ],
                            ),
                            Text(
                              switch (profile.role) {
                                'agent' => 'Agent immobilier',
                                'agency' => 'Agence immobilière',
                                _ => 'Particulier',
                              },
                              style: AppTypography.labelMd.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  profile.city,
                                  style: AppTypography.labelSm.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const ValueKey('public_profile_edit'),
                          onPressed: () async {
                            final updated = await Navigator.of(context).push(
                              MaterialPageRoute<UserProfile>(
                                builder: (_) =>
                                    EditProfileScreen(profile: profile),
                              ),
                            );
                            if (updated != null && mounted) {
                              setState(() => _edited = updated);
                            }
                          },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            textStyle: AppTypography.labelMd,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Modifier'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('public_profile_share'),
                          onPressed: () {
                            final slug = profile.fullName
                                .toLowerCase()
                                .replaceAll(RegExp(r'[^a-z0-9]'), '');
                            Clipboard.setData(
                              ClipboardData(text: 'https://micasa.ga/@$slug'),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Lien du profil copié : micasa.ga/@$slug',
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            foregroundColor: scheme.onSurface,
                            side: BorderSide(color: scheme.outlineVariant),
                            textStyle: AppTypography.labelMd,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          icon: const Icon(Icons.share_outlined, size: 18),
                          label: const Text('Partager'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (!complete)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.accentGoldSoft,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          color: AppColors.accentGold.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.tips_and_updates_outlined,
                                size: 20,
                                color: AppColors.onAccentGold,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                'Profil incomplet',
                                style: AppTypography.labelLg.copyWith(
                                  color: AppColors.onAccentGold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Renseignez vos horaires de disponibilité et votre '
                            'quartier principal pour renforcer la confiance des '
                            'visiteurs.',
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.onAccentGold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              ActionChip(
                                key: const ValueKey('public_profile_hours'),
                                avatar: Icon(
                                  _hoursAdded ? Icons.check : Icons.add,
                                  size: 16,
                                  color: AppColors.onAccentGold,
                                ),
                                label: Text(
                                  _hoursAdded ? 'Lun–Sam · 8h–18h' : 'Horaires',
                                ),
                                onPressed: () =>
                                    setState(() => _hoursAdded = true),
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.5,
                                ),
                                side: BorderSide(
                                  color: AppColors.accentGold.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                                labelStyle: AppTypography.labelSm.copyWith(
                                  color: AppColors.onAccentGold,
                                ),
                              ),
                              ActionChip(
                                key: const ValueKey('public_profile_area'),
                                avatar: Icon(
                                  _areaAdded ? Icons.check : Icons.add,
                                  size: 16,
                                  color: AppColors.onAccentGold,
                                ),
                                label: Text(
                                  _areaAdded ? 'Glass, Libreville' : 'Quartier',
                                ),
                                onPressed: () =>
                                    setState(() => _areaAdded = true),
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.5,
                                ),
                                side: BorderSide(
                                  color: AppColors.accentGold.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                                labelStyle: AppTypography.labelSm.copyWith(
                                  color: AppColors.onAccentGold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      key: const ValueKey('public_profile_complete'),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 20,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Profil complet — vos visiteurs disposent de '
                              'toutes les informations utiles.',
                              style: AppTypography.bodyMd.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  _StatRow(
                    items: [
                      ('${demoListings.length}', 'Annonces'),
                      ('4.9', 'Note'),
                      ('2 ans', 'Ancienneté'),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'À propos',
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    profile.bio.isNotEmpty
                        ? profile.bio
                        : 'Agent immobilier basé à ${profile.city}, spécialisé dans '
                              'la location et la vente de villas et d’appartements de '
                              'standing. Réponse sous 2 heures en journée.',
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurfaceVariant,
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

class _StatRow extends StatelessWidget {
  const _StatRow({required this.items});

  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.md,
                horizontal: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                children: [
                  Text(
                    items[i].$1,
                    style: AppTypography.titleMd.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                  Text(
                    items[i].$2,
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
