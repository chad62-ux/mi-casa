import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/status_scaffold.dart';

/// Écran « Activer les notifications » (maquette Stitch).
class NotificationsPromptScreen extends StatelessWidget {
  const NotificationsPromptScreen({super.key, this.onEnabled});

  final VoidCallback? onEnabled;

  Future<void> _requestPermission(BuildContext context) async {
    final allowed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Autoriser les notifications ?'),
        content: const Text(
          'MI CASA souhaite vous envoyer des notifications pour vos messages, '
          'alertes de recherche et le statut de vos annonces.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Refuser'),
          ),
          FilledButton(
            key: const ValueKey('notifications_prompt_allow'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Autoriser'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (allowed ?? false) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Notifications activées')));
      onEnabled?.call();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StatusScaffold(
      icon: Icons.notifications_active_outlined,
      title: 'Restez informé',
      message:
          'Activez les notifications pour suivre vos échanges et vos recherches '
          'immobilières en temps réel.',
      details: [
        StatusInfoCard(
          children: [
            _benefit(
              context,
              icon: Icons.chat_bubble_outline,
              title: 'Messages directs',
              description:
                  'Répondez instantanément aux propriétaires, agences et '
                  'acheteurs.',
            ),
            _benefit(
              context,
              icon: Icons.notifications_active_outlined,
              title: 'Alertes de recherche',
              description:
                  'Soyez prévenu dès qu’un bien correspond à vos critères '
                  'enregistrés.',
            ),
            _benefit(
              context,
              icon: Icons.fact_check_outlined,
              title: 'Statut de vos annonces',
              description:
                  'Suivez la validation, les boosts et le renouvellement de '
                  'vos publications.',
              last: true,
            ),
          ],
        ),
      ],
      primaryLabel: 'Activer les notifications',
      primaryKey: const ValueKey('notifications_prompt_enable'),
      onPrimary: () => _requestPermission(context),
      tertiaryLabel: 'Plus tard',
      tertiaryKey: const ValueKey('notifications_prompt_later'),
      onTertiary: () => Navigator.of(context).pop(),
      footnote:
          'Zéro spam : uniquement l’essentiel. Modifiable à tout moment dans '
          'vos paramètres.',
    );
  }

  Widget _benefit(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    bool last = false,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, size: 18, color: scheme.primary),
          ),
          const SizedBox(width: AppSpacing.sm),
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
                  description,
                  style: AppTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
