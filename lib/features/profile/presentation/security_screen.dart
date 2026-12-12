import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'change_phone_screen.dart';
import 'delete_account_screen.dart';
import 'email_verification_screen.dart';
import 'profile_widgets.dart';

/// Sécurité du compte (maquette Stitch : « Sécurité du compte »).
class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key, required this.onDeleted});

  final VoidCallback onDeleted;

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _otherSessionActive = true;
  String _phoneLabel = '+241 077 45 12 89';

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _updatePassword() {
    if (_currentController.text.isEmpty) {
      _showMessage('Saisissez votre mot de passe actuel');
      return;
    }
    final newPassword = _newController.text;
    if (newPassword.length < 8) {
      _showMessage(
        'Le nouveau mot de passe doit contenir au moins 8 caractères',
      );
      return;
    }
    if (newPassword != _confirmController.text) {
      _showMessage('Les mots de passe ne correspondent pas');
      return;
    }
    _currentController.clear();
    _newController.clear();
    _confirmController.clear();
    _showMessage('Mot de passe mis à jour');
  }

  void _disconnectOtherSession() {
    setState(() => _otherSessionActive = false);
    _showMessage('Session déconnectée');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Sécurité',
            backKey: ValueKey('security_back'),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Coordonnées',
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _contactRow(
                          rowKey: const ValueKey('security_email'),
                          icon: Icons.mail_outline,
                          title: 'Adresse e-mail',
                          subtitle: 'nadia.obiang@estuaire.ga · Vérifié',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const EmailVerificationScreen(),
                              ),
                            );
                          },
                        ),
                        Divider(height: 1, color: scheme.outlineVariant),
                        _contactRow(
                          rowKey: const ValueKey('security_phone'),
                          icon: Icons.smartphone,
                          title: 'Numéro de téléphone',
                          subtitle: '$_phoneLabel · Vérifié',
                          onTap: () async {
                            final updated = await Navigator.of(context)
                                .push<String>(
                                  MaterialPageRoute<String>(
                                    builder: (_) => ChangePhoneScreen(
                                      currentPhone: _phoneLabel,
                                    ),
                                  ),
                                );
                            if (updated != null && mounted) {
                              setState(() => _phoneLabel = updated);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Changer le mot de passe',
                          style: AppTypography.titleMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        PasswordVisibilityField(
                          label: 'Mot de passe actuel',
                          controller: _currentController,
                          fieldKey: const ValueKey('security_current'),
                          toggleKey: const ValueKey('security_current_toggle'),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        PasswordVisibilityField(
                          label: 'Nouveau mot de passe',
                          controller: _newController,
                          hintText: '8 caractères minimum',
                          fieldKey: const ValueKey('security_new'),
                          toggleKey: const ValueKey('security_new_toggle'),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        PasswordVisibilityField(
                          label: 'Confirmer le mot de passe',
                          controller: _confirmController,
                          hintText: 'Répétez le mot de passe',
                          fieldKey: const ValueKey('security_confirm'),
                          toggleKey: const ValueKey('security_confirm_toggle'),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        FilledButton(
                          key: const ValueKey('security_update'),
                          onPressed: _updatePassword,
                          child: const Text('Mettre à jour'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Sessions actives',
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _sessionRow(
                          icon: Icons.smartphone,
                          iconColor: scheme.primary,
                          title: 'iPhone 15 · Libreville',
                          subtitle: 'Aujourd’hui, 10:42',
                          current: true,
                        ),
                        if (_otherSessionActive) ...[
                          Divider(height: 1, color: scheme.outlineVariant),
                          _sessionRow(
                            icon: Icons.laptop_mac,
                            iconColor: scheme.onSurfaceVariant,
                            title: 'Chrome · MacBook Air',
                            subtitle: '04 janv. 2027 · Port-Gentil',
                            trailing: TextButton(
                              key: const ValueKey('security_disconnect'),
                              onPressed: _disconnectOtherSession,
                              style: TextButton.styleFrom(
                                foregroundColor: scheme.error,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                minimumSize: const Size(0, 44),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Déconnecter',
                                style: AppTypography.labelMd.copyWith(
                                  color: scheme.error,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Material(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: InkWell(
                      key: const ValueKey('security_delete_account'),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DeleteAccountScreen(
                              onDeleted: widget.onDeleted,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_forever_outlined,
                              size: 20,
                              color: scheme.error,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                'Supprimer mon compte',
                                style: AppTypography.labelLg.copyWith(
                                  color: scheme.error,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              size: 20,
                              color: scheme.error,
                            ),
                          ],
                        ),
                      ),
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

  Widget _contactRow({
    required Key rowKey,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      key: rowKey,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, size: 20, color: scheme.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 20, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  Widget _sessionRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    bool current = false,
    Widget? trailing,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: AppSpacing.sm),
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
                      title,
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    if (current)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          'Actuelle',
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: AppTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }
}
