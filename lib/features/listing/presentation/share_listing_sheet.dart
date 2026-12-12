import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/listing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/property_image.dart';

/// Feuille « Partager l'annonce » (maquette Stitch).
///
/// WhatsApp et le partage système utilisent les APIs natives
/// (url_launcher / share_plus) avec repli SnackBar si indisponibles ;
/// la copie du lien utilise le presse-papiers réel.
Future<void> showShareListingSheet(BuildContext context, Listing listing) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => _ShareListingSheet(listing: listing),
  );
}

class _ShareListingSheet extends StatelessWidget {
  const _ShareListingSheet({required this.listing});

  final Listing listing;

  String get _link => 'https://micasa.ga/annonces/${listing.id}';

  void _closeWithMessage(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _copyLink(BuildContext context) {
    Clipboard.setData(ClipboardData(text: _link));
    _closeWithMessage(context, 'Lien copié dans le presse-papiers');
  }

  Future<void> _openWhatsApp(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    final text = Uri.encodeComponent(
      '${listing.title} — ${listing.displayPriceLabel} : $_link',
    );
    try {
      final ok = await launchUrl(
        Uri.parse('https://wa.me/?text=$text'),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('WhatsApp non disponible sur cet appareil'),
          ),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('WhatsApp non disponible sur cet appareil'),
        ),
      );
    }
  }

  Future<void> _openSystemShare(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    // Web (headless démo) : navigator.share via share_plus peut rester
    // en attente sans jamais se refermer — aucun lancement externe,
    // même SnackBar qu'en cas d'échec.
    if (kIsWeb) {
      // Sur web, le partage système fiable est la copie du lien.
      Clipboard.setData(ClipboardData(text: _link));
      messenger.showSnackBar(
        const SnackBar(content: Text('Lien copié dans le presse-papiers')),
      );
      return;
    }
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: '${listing.title} — ${listing.displayPriceLabel} : $_link',
          subject: listing.title,
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Partage impossible pour le moment')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xxl),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.lg,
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
                    'Partager l’annonce',
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('share_close'),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 22),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: PropertyImage(
                        asset: listing.imageAsset,
                        cacheWidth: 160,
                        fallbackIconSize: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          listing.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 14,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 2),
                            Flexible(
                              child: Text(
                                listing.fullLocation,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          listing.displayPriceLabel,
                          style: AppTypography.labelMd.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _shareOption(
              context,
              key: const ValueKey('share_whatsapp'),
              icon: Icons.chat_bubble,
              iconColor: scheme.primary,
              title: 'WhatsApp',
              subtitle: 'Envoyer à un contact ou un groupe',
              onTap: () => _openWhatsApp(context),
            ),
            const SizedBox(height: AppSpacing.sm),
            _shareOption(
              context,
              key: const ValueKey('share_copy'),
              icon: Icons.link,
              iconColor: scheme.primary,
              title: 'Copier le lien',
              subtitle: _link,
              trailing: Icon(
                Icons.content_copy,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              onTap: () => _copyLink(context),
            ),
            const SizedBox(height: AppSpacing.sm),
            _shareOption(
              context,
              key: const ValueKey('share_more'),
              icon: Icons.share_outlined,
              iconColor: scheme.primary,
              title: 'Autres',
              subtitle: 'SMS, e-mail et autres applications',
              onTap: () => _openSystemShare(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shareOption(
    BuildContext context, {
    required Key key,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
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
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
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
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              trailing ??
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
