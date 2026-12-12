import 'package:flutter/material.dart';

import '../../../core/persistence/demo_persistence.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'profile_widgets.dart';

/// Noms des utilisateurs bloqués (seed démo, restaurés depuis la
/// persistance locale à l'ouverture de l'écran). Liste globale mutable
/// partagée avec le dialogue de blocage des discussions.
final List<String> demoBlockedUsers = [
  'Patrick Ondo',
  'Sylvie Nguema',
  'Agence Horizon',
];

class _BlockedUser {
  const _BlockedUser({
    required this.initials,
    required this.name,
    required this.dateLabel,
    required this.avatarColor,
    required this.avatarTextColor,
  });

  final String initials;
  final String name;
  final String dateLabel;
  final Color avatarColor;
  final Color avatarTextColor;
}

const _initialBlocked = [
  _BlockedUser(
    initials: 'PO',
    name: 'Patrick Ondo',
    dateLabel: 'Bloqué le 28 nov.',
    avatarColor: AppColors.lightSurfaceVariant,
    avatarTextColor: AppColors.lightOnSurface,
  ),
  _BlockedUser(
    initials: 'SN',
    name: 'Sylvie Nguema',
    dateLabel: 'Bloquée le 14 nov.',
    avatarColor: AppColors.lightPrimaryContainer,
    avatarTextColor: AppColors.deepGreen,
  ),
  _BlockedUser(
    initials: 'AH',
    name: 'Agence Horizon',
    dateLabel: 'Bloquée le 02 nov.',
    avatarColor: AppColors.accentGoldSoft,
    avatarTextColor: AppColors.onAccentGold,
  ),
];

/// Utilisateurs bloqués (maquette Stitch : « Utilisateurs bloqués »).
class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  /// Liste affichée dérivée de [demoBlockedUsers] (globale) : les noms
  /// seedés retrouvent leurs métadonnées d'origine, tout autre nom
  /// bloqué depuis une discussion reçoit des métadonnées génériques.
  List<_BlockedUser> get _blocked {
    return demoBlockedUsers.map((name) {
      for (final user in _initialBlocked) {
        if (user.name == name) return user;
      }
      final parts = name
          .trim()
          .split(RegExp(r'\s+'))
          .where((part) => part.isNotEmpty)
          .take(2)
          .toList();
      final initials = parts.isEmpty
          ? '?'
          : parts.map((part) => part[0].toUpperCase()).join();
      return _BlockedUser(
        initials: initials,
        name: name,
        dateLabel: 'Bloqué(e) récemment',
        avatarColor: AppColors.lightPrimaryContainer,
        avatarTextColor: AppColors.deepGreen,
      );
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    DemoPersistence.loadBlocked().then((saved) {
      if (saved != null && mounted) {
        setState(() {
          demoBlockedUsers
            ..clear()
            ..addAll(saved);
        });
      }
    });
  }

  void _unblock(_BlockedUser user) {
    setState(() => demoBlockedUsers.remove(user.name));
    DemoPersistence.saveBlocked(demoBlockedUsers);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${user.name} débloqué(e)')));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Utilisateurs bloqués',
            backKey: ValueKey('blocked_back'),
          ),
          Expanded(
            child: _blocked.isEmpty
                ? _emptyState()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMargin,
                      AppSpacing.lg,
                      AppSpacing.pageMargin,
                      AppSpacing.lg,
                    ),
                    children: [
                      Text(
                        'Les personnes bloquées ne peuvent plus vous '
                        'envoyer de messages ni consulter vos coordonnées '
                        'sur MI CASA.',
                        style: AppTypography.bodyMd.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      for (var i = 0; i < _blocked.length; i++) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.sm),
                        _blockedRow(_blocked[i]),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _blockedRow(_BlockedUser user) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: user.avatarColor,
              shape: BoxShape.circle,
            ),
            child: Text(
              user.initials,
              style: AppTypography.labelMd.copyWith(
                color: user.avatarTextColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelLg.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.dateLabel,
                  style: AppTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          OutlinedButton(
            key: ValueKey('blocked_unblock_${user.initials}'),
            onPressed: () => _unblock(user),
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.primary,
              side: BorderSide(color: scheme.primary),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: AppTypography.labelMd,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            child: const Text('Débloquer'),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.verified_user_outlined,
                size: 40,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Aucun utilisateur bloqué',
              key: const ValueKey('blocked_empty'),
              textAlign: TextAlign.center,
              style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Vous n’avez bloqué aucun compte pour le moment.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
