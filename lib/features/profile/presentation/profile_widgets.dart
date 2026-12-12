import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';

/// En-tête des écrans secondaires du profil (retour + titre, bordure basse).
class ProfileSubHeader extends StatelessWidget {
  const ProfileSubHeader({super.key, required this.title, this.backKey});

  final String title;
  final Key? backKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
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
            key: backKey,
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
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

/// Champ de mot de passe avec bascule afficher/masquer, du design system.
class PasswordVisibilityField extends StatefulWidget {
  const PasswordVisibilityField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.fieldKey,
    this.toggleKey,
    this.focusedBorderColor,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final Key? fieldKey;
  final Key? toggleKey;
  final Color? focusedBorderColor;

  @override
  State<PasswordVisibilityField> createState() =>
      _PasswordVisibilityFieldState();
}

class _PasswordVisibilityFieldState extends State<PasswordVisibilityField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTypography.labelMd.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          key: widget.fieldKey,
          controller: widget.controller,
          obscureText: _obscured,
          style: AppTypography.bodyMd.copyWith(color: scheme.onSurface),
          decoration: InputDecoration(
            hintText: widget.hintText,
            suffixIcon: IconButton(
              key: widget.toggleKey,
              tooltip: _obscured
                  ? 'Afficher le mot de passe'
                  : 'Masquer le mot de passe',
              icon: Icon(
                _obscured
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
              onPressed: () => setState(() => _obscured = !_obscured),
            ),
          ),
        ),
      ],
    );
  }
}
