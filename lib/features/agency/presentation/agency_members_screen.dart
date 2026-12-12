import 'package:flutter/material.dart';

import '../../../core/models/user_profile.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../profile/presentation/public_profile_screen.dart';
import '../data/agency_demo.dart';
import 'invite_member_screen.dart';

/// Écran « Membres de l'agence » (maquette Stitch).
class AgencyMembersScreen extends StatefulWidget {
  const AgencyMembersScreen({super.key});

  @override
  State<AgencyMembersScreen> createState() => _AgencyMembersScreenState();
}

class _AgencyMembersScreenState extends State<AgencyMembersScreen> {
  void _openActions(AgencyMember member) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final scheme = Theme.of(sheetContext).colorScheme;
        return Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.xxl),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.md,
            AppSpacing.pageMargin,
            AppSpacing.lg,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${member.name} · ${member.role}',
                        style: AppTypography.labelLg.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close, size: 20),
                    ),
                  ],
                ),
                ListTile(
                  key: const ValueKey('member_view_profile'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.person_outline, color: scheme.primary),
                  title: const Text('Voir le profil'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PublicProfileScreen(
                          profile: UserProfile(
                            fullName: member.name,
                            city: member.city,
                            agencyName: demoAgencyName,
                            role: member.isAdmin ? 'admin' : 'agent',
                          ),
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  key: const ValueKey('member_remove'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.person_remove_outlined,
                    color: scheme.error,
                  ),
                  title: Text(
                    'Retirer ce membre',
                    style: TextStyle(color: scheme.error),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    if (member.isAdmin) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Un administrateur ne peut pas être retiré',
                          ),
                        ),
                      );
                    } else {
                      _confirmRemove(member);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmRemove(AgencyMember member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Icon(
            Icons.person_remove_outlined,
            size: 32,
            color: scheme.error,
          ),
          title: const Text('Retirer ce membre ?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${member.name} · ${member.role}',
                style: AppTypography.labelMd.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${member.name} perdra immédiatement l’accès à votre agence et '
                'ne pourra plus gérer ou publier d’annonces en son nom.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              key: const ValueKey('member_remove_cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              key: const ValueKey('member_remove_confirm'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              child: const Text('Retirer'),
            ),
          ],
        );
      },
    );
    if (confirmed ?? false) {
      setState(() => demoAgencyMembers.remove(member));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${member.name} a été retiré de l’agence')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = demoAgencyMembers.where((m) => !m.isPending).length;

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
                  key: const ValueKey('members_back'),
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
                    'Membres',
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('members_invite_icon'),
                  tooltip: 'Inviter un membre',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const InviteMemberScreen(),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.person_add_alt_1_outlined,
                    color: scheme.primary,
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
                  Text(
                    '$active agents actifs · ${demoAgencyMembers.length - active} '
                    'invitation en attente',
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < demoAgencyMembers.length; i++) ...[
                          if (i > 0)
                            Divider(height: 1, color: scheme.outlineVariant),
                          _MemberRow(
                            member: demoAgencyMembers[i],
                            onMore: () => _openActions(demoAgencyMembers[i]),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    key: const ValueKey('members_invite'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const InviteMemberScreen(),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      textStyle: AppTypography.labelLg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    icon: const Icon(Icons.person_add_alt_1, size: 20),
                    label: const Text('Inviter un membre'),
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

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member, required this.onMore});

  final AgencyMember member;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: member.isAdmin
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest,
            child: Text(
              member.initials,
              style: AppTypography.labelMd.copyWith(
                color: member.isAdmin
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        member.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMd.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: member.isAdmin
                            ? AppColors.accentGoldSoft
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        member.role,
                        style: AppTypography.labelSm.copyWith(
                          color: member.isAdmin
                              ? AppColors.onAccentGold
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  '${member.status} · ${member.city}',
                  style: AppTypography.labelSm.copyWith(
                    color: member.isPending
                        ? AppColors.accentGold
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: ValueKey('member_more_${member.initials.toLowerCase()}'),
            tooltip: 'Options',
            onPressed: onMore,
            icon: Icon(
              Icons.more_vert,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
