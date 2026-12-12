import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/auth_page_header.dart';

enum AccountRole {
  client(
    title: 'Je cherche un bien',
    description: 'Louez ou achetez un logement vérifié au Gabon.',
    icon: Icons.search,
  ),
  agent(
    title: 'Je suis agent immobilier',
    description: 'Publiez vos mandats et planifiez vos visites.',
    icon: Icons.badge_outlined,
  ),
  agence(
    title: 'Je représente une agence',
    description: 'Gérez vos annonces, votre équipe et vos clients.',
    icon: Icons.apartment,
  );

  const AccountRole({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}

/// Choix du rôle (maquette Stitch : « Choix du profil »).
class ProfileChoiceScreen extends StatefulWidget {
  const ProfileChoiceScreen({super.key});

  @override
  State<ProfileChoiceScreen> createState() => _ProfileChoiceScreenState();
}

class _ProfileChoiceScreenState extends State<ProfileChoiceScreen> {
  AccountRole _selected = AccountRole.client;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthPageHeader(
                title: 'Quel est votre profil ?',
                onBack: () => popOrGo(context, AppRoutes.welcome),
                subtitle: Text(
                  'Sélectionnez votre rôle pour adapter votre expérience sur '
                  'MI CASA.',
                  style: AppTypography.bodyMd.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Type de compte',
                style: AppTypography.labelMd.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final role in AccountRole.values) ...[
                _RoleCard(
                  key: ValueKey('role_${role.name}'),
                  role: role,
                  selected: role == _selected,
                  onTap: () => setState(() => _selected = role),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                key: const ValueKey('profile_choice_continue'),
                label: 'Continuer',
                onPressed: () =>
                    context.push(AppRoutes.signup, extra: _selected.name),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    super.key,
    required this.role,
    required this.selected,
    required this.onTap,
  });

  final AccountRole role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final background = selected ? AppColors.deepGreen : AppColors.surfaceWhite;
    final borderColor = selected ? AppColors.accentGold : scheme.outlineVariant;
    final titleColor = selected ? AppColors.onDeepGreen : scheme.onSurface;
    final descColor = selected
        ? AppColors.deepGreenSoft
        : scheme.onSurfaceVariant;
    final iconBackground = selected
        ? AppColors.accentGold
        : AppColors.accentGoldSoft;
    final iconColor = selected ? AppColors.onAccentGold : AppColors.deepGreen;

    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: borderColor, width: selected ? 2 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(role.icon, color: iconColor),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      role.title,
                      style: AppTypography.labelLg.copyWith(color: titleColor),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      role.description,
                      style: AppTypography.bodyMd.copyWith(color: descColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.accentGold : scheme.outline,
                    width: 2,
                  ),
                  color: selected ? AppColors.accentGold : Colors.transparent,
                ),
                child: selected
                    ? const Icon(
                        Icons.circle,
                        size: 8,
                        color: AppColors.onAccentGold,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
