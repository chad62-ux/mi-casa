import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Image de bien avec repli visuel si l'asset est absent.
class PropertyImage extends StatelessWidget {
  const PropertyImage({
    super.key,
    required this.asset,
    this.cacheWidth,
    this.fallbackIconSize = 40,
  });

  final String asset;
  final int? cacheWidth;
  final double fallbackIconSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      errorBuilder: (context, error, stack) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [scheme.primaryContainer, scheme.surfaceContainerHighest],
          ),
        ),
        child: Center(
          child: Icon(
            Icons.home_work_outlined,
            size: fallbackIconSize,
            color: scheme.primary,
          ),
        ),
      ),
    );
  }
}

/// Pastille « Premium » / « Vérifié » des cartes d'annonces.
class ListingBadgeChip extends StatelessWidget {
  const ListingBadgeChip({
    super.key,
    required this.label,
    required this.icon,
    this.background = AppColors.deepGreen,
    this.foreground = AppColors.onDeepGreen,
    this.iconColor = AppColors.accentGold,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall!.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
