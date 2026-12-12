import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../profile/presentation/profile_widgets.dart';

/// Nouveau mot de passe (maquette Stitch : « Nouveau mot de passe »).
class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _newController = TextEditingController(text: 'Gabon2026!');
  final _confirmController = TextEditingController(text: 'Gabon2026!');

  @override
  void initState() {
    super.initState();
    _newController.addListener(_refresh);
    _confirmController.addListener(_refresh);
  }

  @override
  void dispose() {
    _newController.removeListener(_refresh);
    _confirmController.removeListener(_refresh);
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  bool get _hasLength => _newController.text.length >= 8;
  bool get _hasCase =>
      _newController.text.contains(RegExp('[A-Z]')) &&
      _newController.text.contains(RegExp('[a-z]'));
  bool get _hasDigit => _newController.text.contains(RegExp('[0-9]'));
  bool get _matches =>
      _newController.text.isNotEmpty &&
      _newController.text == _confirmController.text;

  int get _score =>
      [_hasLength, _hasCase, _hasDigit, _matches].where((ok) => ok).length;

  String get _strengthLabel => switch (_score) {
    0 || 1 => 'Faible',
    2 => 'Moyen',
    3 => 'Fort',
    _ => 'Très fort',
  };

  bool get _valid => _hasLength && _hasCase && _hasDigit && _matches;

  void _save() {
    if (!_valid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vérifiez les critères du mot de passe')),
      );
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const PasswordChangedScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.md,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleIconButton(
                    key: const ValueKey('new_password_back'),
                    icon: Icons.arrow_back,
                    tooltip: 'Retour',
                    size: 40,
                    iconSize: 20,
                    backgroundColor: scheme.surfaceContainerHighest,
                    foregroundColor: scheme.onSurfaceVariant,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Text(
                    'MI CASA',
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.sm,
                  AppSpacing.pageMargin,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.accentGold,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Nouveau mot de passe',
                      style: AppTypography.headlineMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Choisissez un mot de passe sûr pour protéger votre '
                      'compte MI CASA.',
                      style: AppTypography.bodyMd.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PasswordVisibilityField(
                      label: 'Nouveau mot de passe',
                      controller: _newController,
                      hintText: 'Saisissez votre mot de passe',
                      fieldKey: const ValueKey('new_password_field'),
                      toggleKey: const ValueKey('new_password_toggle'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Force du mot de passe',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSm.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          _strengthLabel,
                          key: const ValueKey('new_password_strength'),
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        for (var i = 0; i < 4; i++) ...[
                          if (i > 0) const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: i < _score
                                    ? scheme.primary
                                    : scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PasswordVisibilityField(
                      label: 'Confirmer le mot de passe',
                      controller: _confirmController,
                      hintText: 'Confirmez votre mot de passe',
                      fieldKey: const ValueKey('new_password_confirm'),
                      toggleKey: const ValueKey('new_password_confirm_toggle'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          _requirement(
                            context,
                            'Au moins 8 caractères',
                            _hasLength,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _requirement(
                            context,
                            'Une majuscule et une minuscule',
                            _hasCase,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _requirement(
                            context,
                            'Au moins un chiffre',
                            _hasDigit,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _requirement(
                            context,
                            'Les deux mots de passe correspondent',
                            _matches,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.md,
                AppSpacing.pageMargin,
                AppSpacing.sm,
              ),
              child: SafeArea(
                top: false,
                child: FilledButton(
                  key: const ValueKey('new_password_save'),
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text('Enregistrer'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _requirement(BuildContext context, String label, bool met) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(
          met ? Icons.check_circle : Icons.circle_outlined,
          size: 20,
          color: met ? scheme.primary : scheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: met ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Confirmation de modification (maquette Stitch : « Mot de passe modifié »).
class PasswordChangedScreen extends StatelessWidget {
  const PasswordChangedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.deepGreen,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(
                      Icons.home,
                      size: 16,
                      color: AppColors.onDeepGreen,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'MI CASA',
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.lg,
                    AppSpacing.pageMargin,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 96,
                        height: 96,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer.withValues(
                                  alpha: 0.7,
                                ),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Container(
                              width: 64,
                              height: 64,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: AppColors.deepGreen,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                size: 34,
                                color: AppColors.onDeepGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Mot de passe modifié',
                        textAlign: TextAlign.center,
                        style: AppTypography.headlineMd.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Votre nouveau mot de passe est bien enregistré. '
                        'Par sécurité, toutes vos autres sessions actives '
                        'ont été déconnectées.',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMd.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceWhite,
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.xl,
                                ),
                              ),
                              child: Icon(
                                Icons.devices_outlined,
                                size: 20,
                                color: scheme.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Autres appareils déconnectés',
                                    style: AppTypography.labelLg.copyWith(
                                      color: scheme.onSurface,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Reconnectez-vous pour ouvrir une '
                                    'nouvelle session.',
                                    style: AppTypography.labelSm.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.sm,
                AppSpacing.pageMargin,
                AppSpacing.lg,
              ),
              child: SafeArea(
                top: false,
                child: FilledButton.icon(
                  key: const ValueKey('password_changed_login'),
                  onPressed: () => context.go(AppRoutes.login),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.deepGreen,
                    foregroundColor: AppColors.onDeepGreen,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                    ),
                  ),
                  icon: const Icon(Icons.arrow_forward, size: 19),
                  label: const Text('Se connecter'),
                  iconAlignment: IconAlignment.end,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
