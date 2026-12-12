import 'package:flutter/material.dart';

import '../../../core/state/favorites_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../data/conversations.dart';
import 'discussion_screen.dart';
import 'message_search_screen.dart';

/// Onglet Messages (maquette Stitch : liste des conversations).
class MessagesTab extends StatefulWidget {
  const MessagesTab({super.key, this.onOpenConversation, this.favorites});

  final ValueChanged<String>? onOpenConversation;

  /// Favoris du shell, transmis à la discussion ouverte.
  final FavoritesController? favorites;

  @override
  State<MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends State<MessagesTab> {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unreadCount = conversations.fold<int>(
      0,
      (total, c) => total + c.unread,
    );

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Messages',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.headlineMd.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        if (unreadCount > 0) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentGoldSoft,
                              borderRadius: BorderRadius.circular(
                                AppRadius.full,
                              ),
                            ),
                            child: Text(
                              '${unreadBadgeLabel(unreadCount)} non lus',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.onAccentGold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  CircleIconButton(
                    key: const ValueKey('messages_search_open'),
                    icon: Icons.search,
                    tooltip: 'Rechercher dans les messages',
                    size: 40,
                    iconSize: 20,
                    backgroundColor: scheme.surfaceContainerHighest,
                    foregroundColor: scheme.onSurfaceVariant,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MessageSearchScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.lg,
              AppSpacing.pageMargin,
              AppSpacing.lg,
            ),
            itemCount: conversations.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, i) => ConversationPreviewRow(
              key: ValueKey('messages_conversation_${conversations[i].id}'),
              conversation: conversations[i],
              onTap: () {
                final callback = widget.onOpenConversation;
                if (callback != null) {
                  callback(conversations[i].id);
                  return;
                }
                Navigator.of(context)
                    .push(
                      MaterialPageRoute<void>(
                        builder: (_) => DiscussionScreen(
                          contactId: conversations[i].id,
                          favorites: widget.favorites,
                        ),
                      ),
                    )
                    .then((_) {
                      // Rafraîchit aperçu/non-lus après retour du fil.
                      if (mounted) setState(() {});
                    });
              },
            ),
          ),
        ),
      ],
    );
  }
}

class ConversationPreviewRow extends StatelessWidget {
  const ConversationPreviewRow({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  final ConversationPreview conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unread = conversation.unread > 0;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: unread
                  ? scheme.primary.withValues(alpha: 0.4)
                  : scheme.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              _Avatar(conversation: conversation),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  conversation.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelLg.copyWith(
                                    color: scheme.onSurface,
                                  ),
                                ),
                              ),
                              if (conversation.verified) ...[
                                const SizedBox(width: AppSpacing.xs),
                                Icon(
                                  Icons.verified,
                                  size: 16,
                                  color: scheme.primary,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          conversation.time,
                          style: AppTypography.labelSm.copyWith(
                            color: unread
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            conversation.preview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodyMd.copyWith(
                              color: unread
                                  ? scheme.onSurface
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (unread) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            constraints: const BoxConstraints(
                              minWidth: 20,
                              minHeight: 20,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(
                                AppRadius.full,
                              ),
                            ),
                            child: Text(
                              unreadBadgeLabel(conversation.unread),
                              style: AppTypography.labelSm.copyWith(
                                color: scheme.onPrimary,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.conversation});

  final ConversationPreview conversation;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final asset = conversation.avatarAsset;

    if (asset != null) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.accentGold, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          asset,
          fit: BoxFit.cover,
          cacheWidth: 144,
          errorBuilder: (_, _, _) => ColoredBox(
            color: scheme.primaryContainer,
            child: Center(
              child: Text(
                conversation.initials,
                style: AppTypography.labelLg.copyWith(color: scheme.primary),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: conversation.avatarColor ?? scheme.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      child: Text(
        conversation.initials,
        style: AppTypography.labelLg.copyWith(
          color:
              conversation.avatarColor == AppColors.accentGoldSoft ||
                  conversation.avatarColor == AppColors.lightSurfaceVariant
              ? AppColors.onAccentGold
              : scheme.primary,
        ),
      ),
    );
  }
}
