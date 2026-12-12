import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';

/// Type d'autorisation refusée présentée par l'écran de démonstration.
enum PhotoPermissionKind { gallery, camera }

/// Autorisation photos/caméra refusée (maquettes Stitch
/// « Autorisation photos refusée » et « Photos — Autorisation caméra »).
///
/// Démonstration : atteignable depuis les paramètres (aperçu démo) ;
/// le flux réel de permission viendra avec le branchement caméra (Lot B).
class PhotoPermissionScreen extends StatelessWidget {
  const PhotoPermissionScreen({super.key, required this.kind});

  final PhotoPermissionKind kind;

  bool get _isGallery => kind == PhotoPermissionKind.gallery;

  String get _title =>
      _isGallery ? 'Accès aux photos refusé' : 'Accès à la caméra refusé';

  String get _message => _isGallery
      ? 'Autorisez l’accès à votre photothèque dans les réglages du '
            'téléphone pour importer les photos de votre bien.'
      : 'Autorisez l’accès à votre appareil photo dans les réglages '
            'pour photographier votre bien directement.';

  String get _tip => _isGallery
      ? 'Astuce : vous pouvez toujours prendre des photos directement '
            'avec l’appareil photo ci-dessous.'
      : 'Vous pouvez aussi importer des photos depuis la galerie.';

  IconData get _tipIcon =>
      _isGallery ? Icons.photo_camera_outlined : Icons.photo_library_outlined;

  String get _addLabel =>
      _isGallery ? 'Prendre une photo' : 'Choisir dans la galerie';

  IconData get _addIcon =>
      _isGallery ? Icons.photo_camera_outlined : Icons.photo_library_outlined;

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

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
                  key: const ValueKey('photo_perm_back'),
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
                    'Photos',
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Text(
                  '4 / 5',
                  style: AppTypography.labelMd.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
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
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 76,
                      height: 76,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.no_photography_outlined,
                        size: 34,
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    _title,
                    textAlign: TextAlign.center,
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _message,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    key: const ValueKey('photo_perm_settings'),
                    onPressed: () => _showMessage(
                      context,
                      'Ouverture des réglages (simulation)',
                    ),
                    icon: const Icon(Icons.settings_outlined, size: 18),
                    label: const Text('Ouvrir les réglages'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(_tipIcon, size: 18, color: scheme.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            _tip,
                            style: AppTypography.labelSm.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Photos du bien',
                          style: AppTypography.labelLg.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        '0 / 20',
                        style: AppTypography.labelMd.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  InkWell(
                    key: const ValueKey('photo_perm_add'),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    onTap: () => _showMessage(
                      context,
                      'Ajout de photo bientôt disponible',
                    ),
                    child: Container(
                      height: 110,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          color: scheme.outlineVariant,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _addIcon,
                            size: 28,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            _addLabel,
                            style: AppTypography.labelMd.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Ajoutez au moins 3 photos nettes de l’intérieur et '
                    'de la façade.',
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    key: const ValueKey('photo_perm_continue'),
                    onPressed: () => _showMessage(
                      context,
                      'Ajoutez d’abord au moins 3 photos',
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: const Text('Continuer'),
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
