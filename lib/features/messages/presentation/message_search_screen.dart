import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../search/domain/filter_criteria.dart';
import '../data/conversations.dart';
import 'discussion_screen.dart';

/// Recherche dans les messages (maquette Stitch :
/// « Recherche dans les messages »).
class MessageSearchScreen extends StatefulWidget {
  const MessageSearchScreen({super.key});

  @override
  State<MessageSearchScreen> createState() => _MessageSearchScreenState();
}

class _MessageSearchScreenState extends State<MessageSearchScreen> {
  final _controller = TextEditingController();
  bool _unreadOnly = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _query => _controller.text.trim();

  List<ConversationPreview> get _results {
    final needle = normalizeSearchText(_query);
    return conversations.where((conversation) {
      if (_unreadOnly && conversation.unread == 0) return false;
      if (needle.isEmpty) return true;
      final haystack = normalizeSearchText(
        '${conversation.name} ${conversation.listingTitle} '
        '${conversation.searchPreview}',
      );
      return haystack.contains(needle);
    }).toList();
  }

  void _reset() {
    setState(() {
      _controller.clear();
      _unreadOnly = false;
    });
  }

  void _openConversation(ConversationPreview conversation) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DiscussionScreen(contactId: conversation.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final results = _results;

    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.sm,
              AppSpacing.pageMargin,
              AppSpacing.sm,
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleIconButton(
                        key: const ValueKey('message_search_back'),
                        icon: Icons.arrow_back,
                        tooltip: 'Retour',
                        size: 40,
                        iconSize: 20,
                        backgroundColor: scheme.surfaceContainerHighest,
                        foregroundColor: scheme.onSurfaceVariant,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: scheme.surface,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            border: Border.all(color: scheme.primary),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 14),
                              Icon(
                                Icons.search,
                                size: 20,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: TextField(
                                  key: const ValueKey('message_search_field'),
                                  controller: _controller,
                                  onChanged: (_) => setState(() {}),
                                  decoration: InputDecoration(
                                    hintText:
                                        'Rechercher un contact, un bien...',
                                    filled: false,
                                    isDense: true,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    hintStyle: AppTypography.bodyMd.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  style: AppTypography.bodyMd.copyWith(
                                    color: scheme.onSurface,
                                  ),
                                ),
                              ),
                              if (_query.isNotEmpty)
                                IconButton(
                                  key: const ValueKey('message_search_clear'),
                                  tooltip: 'Effacer la recherche',
                                  icon: Icon(
                                    Icons.close,
                                    size: 16,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  padding: EdgeInsets.zero,
                                  onPressed: () {
                                    _controller.clear();
                                    setState(() {});
                                  },
                                ),
                              const SizedBox(width: 6),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Semantics(
                        selected: _unreadOnly,
                        button: true,
                        label: 'Non lus uniquement',
                        child: Material(
                          color: _unreadOnly ? scheme.primary : scheme.surface,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          child: InkWell(
                            key: const ValueKey('message_search_unread'),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            onTap: () =>
                                setState(() => _unreadOnly = !_unreadOnly),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                                border: Border.all(
                                  color: _unreadOnly
                                      ? scheme.primary
                                      : scheme.outlineVariant,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.mark_chat_unread_outlined,
                                    size: 16,
                                    color: _unreadOnly
                                        ? scheme.onPrimary
                                        : scheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Non lus',
                                    style: AppTypography.labelMd.copyWith(
                                      color: _unreadOnly
                                          ? scheme.onPrimary
                                          : scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        results.length == 1
                            ? '1 résultat'
                            : '${results.length} résultats',
                        key: const ValueKey('message_search_count'),
                        style: AppTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? _emptyState(context)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMargin,
                      AppSpacing.lg,
                      AppSpacing.pageMargin,
                      AppSpacing.lg,
                    ),
                    children: [
                      Text(
                        'Conversations correspondantes',
                        style: AppTypography.labelMd.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (var i = 0; i < results.length; i++) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.sm),
                        _resultCard(context, results[i]),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.search_off, size: 28, color: scheme.primary),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Aucune conversation trouvée',
              key: const ValueKey('message_search_empty'),
              textAlign: TextAlign.center,
              style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Essayez un autre mot-clé ou désactivez le filtre « Non lus » '
              'pour afficher toutes vos discussions.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton(
              key: const ValueKey('message_search_reset'),
              onPressed: _reset,
              style: TextButton.styleFrom(
                backgroundColor: scheme.primaryContainer,
                foregroundColor: scheme.onPrimaryContainer,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              child: const Text('Réinitialiser la recherche'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultCard(BuildContext context, ConversationPreview conversation) {
    final scheme = Theme.of(context).colorScheme;
    final unread = conversation.unread > 0;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: InkWell(
        key: ValueKey('message_search_result_${conversation.id}'),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        onTap: () => _openConversation(conversation),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: unread
                  ? scheme.primary.withValues(alpha: 0.4)
                  : scheme.outlineVariant,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _avatar(conversation, unread),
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
                    _highlighted(
                      context,
                      conversation.listingTitle,
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.primary,
                      ),
                      maxLines: 1,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _highlighted(
                            context,
                            conversation.searchPreview,
                            style: AppTypography.bodyMd.copyWith(
                              color: unread
                                  ? scheme.onSurface
                                  : scheme.onSurfaceVariant,
                            ),
                            maxLines: 2,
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

  Widget _avatar(ConversationPreview conversation, bool unread) {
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

  /// Texte avec les occurrences de la recherche surlignées (fond primaire doux).
  Widget _highlighted(
    BuildContext context,
    String text, {
    required TextStyle style,
    required int maxLines,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final query = _query;
    if (query.isEmpty) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }

    final spans = <TextSpan>[];
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    var start = 0;
    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index < 0) break;
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }
      spans.add(
        TextSpan(
          text: text.substring(index, index + query.length),
          style: style.copyWith(
            backgroundColor: scheme.primaryContainer,
            color: scheme.onPrimaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
      start = index + query.length;
    }
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }
    if (spans.isEmpty) spans.add(TextSpan(text: text));

    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}
