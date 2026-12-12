import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../../core/widgets/property_image.dart';

/// Galerie photos plein écran (maquette Stitch : « Galerie photos »).
///
/// Fond sombre, compteur, photo centrée au format 4:3 pivotable au doigt et
/// zoomable par pincement, points de pagination et aide « Pincez pour zoomer ».
class PhotoGalleryScreen extends StatefulWidget {
  const PhotoGalleryScreen({
    super.key,
    required this.photos,
    this.initialIndex = 0,
  });

  final List<String> photos;
  final int initialIndex;

  @override
  State<PhotoGalleryScreen> createState() => _PhotoGalleryScreenState();
}

class _PhotoGalleryScreenState extends State<PhotoGalleryScreen> {
  late int _index = widget.initialIndex.clamp(0, widget.photos.length - 1);
  late final PageController _controller = PageController(initialPage: _index);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkSurface,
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    key: const ValueKey('gallery_counter'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      '${_index + 1} / ${widget.photos.length}',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.darkOnSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  CircleIconButton(
                    key: const ValueKey('gallery_close'),
                    icon: Icons.close,
                    tooltip: 'Fermer la galerie',
                    size: 40,
                    iconSize: 20,
                    backgroundColor: AppColors.darkSurfaceVariant,
                    foregroundColor: AppColors.darkOnSurface,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: PageView.builder(
                    key: const ValueKey('gallery_pages'),
                    controller: _controller,
                    itemCount: widget.photos.length,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, i) => Semantics(
                      label: 'Photo ${i + 1} sur ${widget.photos.length}',
                      child: InteractiveViewer(
                        key: ValueKey('gallery_photo_$i'),
                        clipBehavior: Clip.none,
                        child: PropertyImage(
                          asset: widget.photos[i],
                          cacheWidth: 780,
                          fallbackIconSize: 56,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.md,
                AppSpacing.pageMargin,
                AppSpacing.lg,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < widget.photos.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.xs),
                        AnimatedContainer(
                          key: ValueKey('gallery_dot_$i'),
                          duration: const Duration(milliseconds: 150),
                          width: i == _index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index
                                ? AppColors.darkOnSurface
                                : AppColors.darkOutline,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.pinch_outlined,
                        size: 16,
                        color: AppColors.darkOnSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Pincez pour zoomer',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.darkOnSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
