import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Interrupteur du design system MI CASA (vert profond quand actif).
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.width = 48,
    this.height = 28,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final double width;
  final double height;

  /// Désactive le contrôle (grisé, sans action) — ex. permission
  /// système notifications encore refusée.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final knob = (height - 8).clamp(12.0, 20.0);

    return Semantics(
      toggled: value,
      enabled: enabled,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.full),
        onTap: enabled ? () => onChanged(!value) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: width,
          height: height,
          padding: const EdgeInsets.all(4),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: value && enabled
                ? AppColors.deepGreen
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Container(
            width: knob,
            height: knob,
            decoration: const BoxDecoration(
              color: AppColors.surfaceWhite,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
