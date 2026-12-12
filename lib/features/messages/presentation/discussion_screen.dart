import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/models/listing.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/persistence/demo_persistence.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/state/favorites_controller.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../listing/presentation/listing_detail_screen.dart';
import '../../search/data/demo_listings.dart';
import '../../profile/presentation/blocked_users_screen.dart';
import '../data/conversations.dart';
import 'block_user_dialog.dart';
import 'report_message_screen.dart';

class _Contact {
  const _Contact({
    required this.name,
    required this.initials,
    required this.status,
    this.avatarAsset,
    this.verified = false,
    this.avatarColor,
    this.avatarTextColor,
  });

  final String name;
  final String initials;
  final String status;
  final String? avatarAsset;
  final bool verified;
  final Color? avatarColor;
  final Color? avatarTextColor;
}

class _ThreadMessage {
  _ThreadMessage({
    required this.text,
    required this.time,
    required this.outgoing,
    this.read = false,
    this.imageAsset,
    this.imageBytes,
    this.docName,
    this.docSize,
  });

  final String text;
  final String time;
  final bool outgoing;
  bool read;

  /// Distribué au destinataire, pas encore lu (statuts Stitch :
  /// envoyé → distribué → lu).
  bool delivered = false;

  /// Vrai uniquement si un envoi échoue réellement (aucun cas démo actuel) ;
  /// l'UI d'échec/réessai reste en place pour ce cas.
  bool failed = false;
  final String? imageAsset;

  /// Photo réellement sélectionnée dans la galerie (sinon [imageAsset] démo).
  final Uint8List? imageBytes;
  final String? docName;
  final String? docSize;
}

const _contacts = {
  'nadia': _Contact(
    name: 'Nadia Obiang',
    initials: 'NO',
    status: 'En ligne',
    avatarAsset: 'assets/images/avatar_nadia.webp',
    verified: true,
  ),
  'estuaire-immo': _Contact(
    name: 'Estuaire Immo',
    initials: 'EI',
    status: 'En ligne',
    avatarColor: AppColors.lightPrimaryContainer,
  ),
  'marc-nzoghe': _Contact(
    name: 'Marc Nzoghe',
    initials: 'MN',
    status: 'Vu récemment',
    avatarColor: AppColors.accentGoldSoft,
    avatarTextColor: AppColors.onAccentGold,
  ),
  'clarisse-mba': _Contact(
    name: 'Clarisse Mba',
    initials: 'CM',
    status: 'Vu récemment',
    avatarColor: AppColors.lightSurfaceVariant,
    avatarTextColor: AppColors.onAccentGold,
  ),
};

const _listingByContact = {
  'nadia': 'villa-sabliere',
  'estuaire-immo': 'appartement-batterie-iv',
  'marc-nzoghe': 'duplex-angondje',
  'clarisse-mba': 'bureau-centre-ville',
};

List<_ThreadMessage> _seedThread(String contactId) {
  if (contactId == 'nadia') {
    return [
      _ThreadMessage(
        text:
            'Bonjour Nadia, la villa à La Sablière est-elle toujours '
            'disponible à la location ?',
        time: '17:20',
        outgoing: true,
        read: true,
      ),
      _ThreadMessage(
        text:
            'Bonjour ! Oui, tout à fait. Souhaitez-vous organiser une '
            'visite cette semaine ?',
        time: '17:28',
        outgoing: false,
      ),
      _ThreadMessage(
        text: 'Oui volontiers, demain matin vers 10h si cela vous convient.',
        time: '09:50',
        outgoing: true,
        read: true,
      ),
      _ThreadMessage(
        text:
            'C’est noté pour demain à 10h00. Je vous envoie la '
            'localisation exacte par message ce soir.',
        time: '10:42',
        outgoing: false,
      ),
    ];
  }
  // Fil générique aligné sur l'aperçu de la liste des conversations.
  String? previewText;
  var previewTime = '09:18';
  for (final conversation in conversations) {
    if (conversation.id == contactId) {
      previewText = conversation.preview;
      previewTime = conversation.time;
    }
  }
  return [
    _ThreadMessage(
      text: 'Bonjour, votre annonce est-elle toujours disponible ?',
      time: '09:12',
      outgoing: true,
      read: true,
    ),
    if (previewText != null)
      _ThreadMessage(text: previewText, time: previewTime, outgoing: false),
  ];
}

/// Fil de discussion avec un annonceur (maquette Stitch : « Discussion »).
class DiscussionScreen extends StatefulWidget {
  const DiscussionScreen({
    super.key,
    required this.contactId,
    this.onListingTap,
    this.favorites,
  });

  final String contactId;

  /// Favoris partagés (propagés par le shell) ; éphémère si absent.
  final FavoritesController? favorites;

  /// Action de la carte annonce liée (ex. retour au détail ouvert).
  final VoidCallback? onListingTap;

  @override
  State<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends State<DiscussionScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  /// Fils conservés en mémoire de session par contact : rouvrir une
  /// conversation ne réinitialise pas les messages envoyés (démo).
  static final Map<String, List<_ThreadMessage>> _threadCache = {};

  late List<_ThreadMessage> _messages;

  bool _attachMenuOpen = false;
  bool _photoAttached = false;
  Uint8List? _photoBytes;
  bool _docAttached = false;
  double _docProgress = 0.68;
  int _sentCount = 0;
  Timer? _docTimer;

  /// Simulation des statuts envoyé → distribué → lu et de la saisie
  /// du correspondant (maquettes Stitch « Discussion — Statuts » /
  /// « En train d'écrire »).
  bool _typing = false;
  Timer? _deliveredTimer;
  Timer? _typingTimer;
  Timer? _replyTimer;

  _Contact get _contact => _contacts[widget.contactId] ?? _contacts['nadia']!;

  Listing? get _listing {
    final id = _listingByContact[widget.contactId];
    for (final listing in demoListings) {
      if (listing.id == id) return listing;
    }
    return demoListings.first;
  }

  @override
  void initState() {
    super.initState();
    // Assignation synchrone depuis le cache de session (ou seed) pour un
    // premier rendu immédiat ; la restauration persistée la remplace
    // ensuite de façon asynchrone (cf. ci-dessous).
    _messages = _threadCache.putIfAbsent(
      widget.contactId,
      () => _seedThread(widget.contactId),
    );
    // Ouverture du fil = lecture (badge décrémenté en session).
    for (final conversation in conversations) {
      if (conversation.id == widget.contactId) conversation.unread = 0;
    }
    DemoPersistence.saveConversationsState(conversationsStateToJson());
    DemoPersistence.loadThread(widget.contactId).then((data) {
      if (!mounted) return;
      if (data == null) {
        // Aucune donnée persistée (mock vide en test, première ouverture) :
        // reseed complet, même si le cache de session contenait des
        // messages d'un écran précédent — rend les tests widget
        // déterministes.
        final seed = _seedThread(widget.contactId);
        _threadCache[widget.contactId] = seed;
        setState(() => _messages = seed);
      } else {
        final msgs = data.whereType<Map>().map((m) => _fromJson(m)).toList();
        _threadCache[widget.contactId] = msgs;
        setState(() => _messages = msgs);
      }
    });
  }

  /// Sérialisation du fil courant pour la persistance locale.
  /// [imageBytes] n'est jamais persisté (restauré à null).
  List<Map<String, dynamic>> _toJsonList() {
    return _messages.map((message) {
      return <String, dynamic>{
        'text': message.text,
        'time': message.time,
        'outgoing': message.outgoing,
        'read': message.read,
        'delivered': message.delivered,
        'failed': message.failed,
        'imageAsset': message.imageAsset,
        'docName': message.docName,
        'docSize': message.docSize,
      };
    }).toList();
  }

  _ThreadMessage _fromJson(Map<dynamic, dynamic> json) {
    final message = _ThreadMessage(
      text: json['text'] as String? ?? '',
      time: json['time'] as String? ?? '',
      outgoing: json['outgoing'] as bool? ?? false,
      read: json['read'] as bool? ?? false,
      imageBytes: null,
      imageAsset: json['imageAsset'] as String?,
      docName: json['docName'] as String?,
      docSize: json['docSize'] as String?,
    );
    message.delivered = json['delivered'] as bool? ?? false;
    message.failed = json['failed'] as bool? ?? false;
    return message;
  }

  void _openListingDetail() {
    final listing = _listing;
    if (listing == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListingDetailScreen(
          listing: listing,
          favorites: widget.favorites ?? FavoritesController(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _docTimer?.cancel();
    _deliveredTimer?.cancel();
    _typingTimer?.cancel();
    _replyTimer?.cancel();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String get _nowTime {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _addPhoto() async {
    Uint8List? bytes;
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        imageQuality: 85,
      );
      bytes = await picked?.readAsBytes();
    } catch (_) {
      bytes = null;
    }
    if (!mounted) return;
    setState(() {
      // Annulation du sélecteur : aucune pièce jointe fantôme.
      if (bytes != null) {
        _photoBytes = bytes;
        _photoAttached = true;
      }
      _attachMenuOpen = false;
    });
  }

  void _addDocument() {
    setState(() {
      _docAttached = true;
      _docProgress = 0.68;
      _attachMenuOpen = false;
    });
    _docTimer?.cancel();
    _docTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _docProgress = (_docProgress + 0.08).clamp(0.0, 1.0);
        if (_docProgress >= 1.0) timer.cancel();
      });
    });
  }

  void _removePhoto() => setState(() {
    _photoAttached = false;
    _photoBytes = null;
  });

  void _removeDocument() {
    _docTimer?.cancel();
    setState(() => _docAttached = false);
  }

  void _send() {
    final text = _inputController.text.trim();
    final hasPhoto = _photoAttached;
    final hasDoc = _docAttached;
    if (text.isEmpty && !hasPhoto && !hasDoc) return;
    if (hasDoc && _docProgress < 1.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Téléversement du document en cours…')),
      );
      return;
    }
    if (_sentCount >= 20) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Limite quotidienne de messages atteinte'),
        ),
      );
      return;
    }
    final time = _nowTime;
    // Démo jury : envoi réussi déterministe dès le premier message.
    // L'UI « Non envoyé / Réessayer » subsiste pour un vrai échec
    // (message.failed), jamais déclenchée par un compteur premier envoi.
    _ThreadMessage? outgoingText;
    _ThreadMessage? lastOutgoing;
    setState(() {
      if (text.isNotEmpty) {
        outgoingText = _ThreadMessage(text: text, time: time, outgoing: true);
        _messages.add(outgoingText!);
        lastOutgoing = outgoingText;
      }
      if (hasPhoto) {
        lastOutgoing = _ThreadMessage(
          text: '',
          time: time,
          outgoing: true,
          imageAsset: 'assets/images/property_villa.webp',
          imageBytes: _photoBytes,
        );
        _messages.add(lastOutgoing!);
      }
      if (hasDoc) {
        lastOutgoing = _ThreadMessage(
          text: '',
          time: time,
          outgoing: true,
          docName: 'Dossier_locataire.pdf',
          docSize: '3,5 Mo',
        );
        _messages.add(lastOutgoing!);
      }
      // Aperçu de la liste mis à jour après envoi (session démo).
      if (text.isNotEmpty) {
        for (final conversation in conversations) {
          if (conversation.id == widget.contactId) {
            conversation.preview = text.length > 60
                ? '${text.substring(0, 60)}…'
                : text;
            conversation.time = time;
          }
        }
      }
      _inputController.clear();
      _sentCount++;
      _photoAttached = false;
      _photoBytes = null;
      _docAttached = false;
      _attachMenuOpen = false;
    });
    DemoPersistence.saveThread(widget.contactId, _toJsonList());
    DemoPersistence.saveConversationsState(conversationsStateToJson());
    analytics.track('message_sent', {'conversation_id': widget.contactId});
    _scrollToBottom();
    if (outgoingText != null) {
      _scheduleStatusProgression(outgoingText!);
    } else if (lastOutgoing != null) {
      _scheduleDeliveredRead(lastOutgoing!);
    }
  }

  /// Photo/document seuls : progression distribué → lu sans saisie/réponse.
  void _scheduleDeliveredRead(_ThreadMessage message) {
    _deliveredTimer?.cancel();
    _typingTimer?.cancel();
    _replyTimer?.cancel();
    _deliveredTimer = Timer(const Duration(milliseconds: 800), () {
      if (!mounted || message.failed) return;
      setState(() => message.delivered = true);
    });
    _replyTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted || message.failed) return;
      setState(() {
        message.delivered = true;
        message.read = true;
      });
    });
  }

  /// Progression simulée des statuts d'un message envoyé :
  /// distribué (~800 ms), saisie du correspondant (~900 ms),
  /// réponse entrante + lecture (~2,4 s).
  void _scheduleStatusProgression(_ThreadMessage message) {
    _deliveredTimer?.cancel();
    _typingTimer?.cancel();
    _replyTimer?.cancel();
    _deliveredTimer = Timer(const Duration(milliseconds: 800), () {
      if (!mounted || message.failed) return;
      setState(() => message.delivered = true);
    });
    _typingTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _typing = true);
      _scrollToBottom();
    });
    _replyTimer = Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      setState(() {
        _typing = false;
        for (final m in _messages) {
          if (m.outgoing && !m.failed) {
            m.delivered = true;
            m.read = true;
          }
        }
        _messages.add(
          _ThreadMessage(
            text: 'Bien reçu ! Je vérifie et je vous confirme très vite.',
            time: _nowTime,
            outgoing: false,
          ),
        );
      });
      DemoPersistence.saveThread(widget.contactId, _toJsonList());
      _scrollToBottom();
    });
  }

  _ThreadMessage get _lastIncoming {
    for (final message in _messages.reversed) {
      if (!message.outgoing) return message;
    }
    return _messages.last;
  }

  void _openReportMessage() {
    final incoming = _lastIncoming;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportMessageScreen(
          senderName: _contact.name,
          messageText: incoming.text,
          messageTime: incoming.time,
        ),
      ),
    );
  }

  Future<void> _deleteConversation() async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cette conversation ?'),
        content: const Text(
          'Cette discussion sera effacée uniquement de votre appareil. '
          'L’autre participant conservera sa copie.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const ValueKey('conversation_delete_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if ((confirmed ?? false) && mounted) {
      conversations.removeWhere(
        (conversation) => conversation.id == widget.contactId,
      );
      _threadCache.remove(widget.contactId);
      DemoPersistence.deleteThread(widget.contactId);
      DemoPersistence.saveConversationsState(conversationsStateToJson());
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Conversation supprimée')),
      );
    }
  }

  /// Actions sur un message (appui long, maquette Stitch dédiée) :
  /// copier, signaler, supprimer pour soi.
  void _showMessageActions(_ThreadMessage message) {
    final scheme = Theme.of(context).colorScheme;
    final senderName = message.outgoing ? 'Vous' : _contact.name;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppRadius.xl),
            topRight: Radius.circular(AppRadius.xl),
          ),
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.sm,
          AppSpacing.pageMargin,
          AppSpacing.lg,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '$senderName · ${message.time}',
                style: AppTypography.labelMd.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text(
                  message.text.isEmpty ? 'Pièce jointe' : message.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMd.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _optionRow(
                sheetContext,
                key: const ValueKey('msg_action_copy'),
                icon: Icons.content_copy,
                label: 'Copier',
                iconColor: scheme.primary,
                iconBg: scheme.primaryContainer,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  Clipboard.setData(ClipboardData(text: message.text));
                  showAppToast(context, 'Message copié');
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              _optionRow(
                sheetContext,
                key: const ValueKey('msg_action_report'),
                icon: Icons.flag_outlined,
                label: 'Signaler',
                iconColor: scheme.primary,
                iconBg: scheme.primaryContainer,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ReportMessageScreen(
                        senderName: senderName,
                        messageText: message.text,
                        messageTime: message.time,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              _optionRow(
                sheetContext,
                key: const ValueKey('msg_action_delete'),
                icon: Icons.delete_outline,
                label: 'Supprimer pour moi',
                iconColor: scheme.error,
                iconBg: scheme.error.withValues(alpha: 0.1),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  setState(() => _messages.remove(message));
                  DemoPersistence.saveThread(widget.contactId, _toJsonList());
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Message supprimé')),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                key: const ValueKey('msg_action_cancel'),
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: const Text('Annuler'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openBlockDialog() {
    showBlockUserDialog(
      context,
      userName: _contact.name,
      onBlocked: () {
        if (!demoBlockedUsers.contains(_contact.name)) {
          demoBlockedUsers.add(_contact.name);
        }
        DemoPersistence.saveBlocked(demoBlockedUsers);
        Navigator.of(context).pop();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Utilisateur bloqué')));
      },
      onReport: _openReportMessage,
    );
  }

  void _showOptions() {
    final scheme = Theme.of(context).colorScheme;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppRadius.xl),
            topRight: Radius.circular(AppRadius.xl),
          ),
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.sm,
          AppSpacing.pageMargin,
          AppSpacing.lg,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _optionRow(
                sheetContext,
                key: const ValueKey('discussion_report_message'),
                icon: Icons.flag_outlined,
                label: 'Signaler un message',
                iconColor: scheme.primary,
                iconBg: scheme.primaryContainer,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _openReportMessage();
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              _optionRow(
                sheetContext,
                key: const ValueKey('discussion_block'),
                icon: Icons.block,
                label: 'Bloquer cet utilisateur',
                iconColor: scheme.error,
                iconBg: scheme.error.withValues(alpha: 0.1),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _openBlockDialog();
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              _optionRow(
                sheetContext,
                key: const ValueKey('discussion_delete_conversation'),
                icon: Icons.delete_outline,
                label: 'Supprimer cette conversation',
                iconColor: scheme.error,
                iconBg: scheme.error.withValues(alpha: 0.1),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _deleteConversation();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _optionRow(
    BuildContext context, {
    Key? key,
    required IconData icon,
    required String label,
    required Color iconColor,
    required Color iconBg,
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
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12,
          ),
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
                  color: iconBg,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelLg.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final listing = _listing;
    final showDateSeparator =
        widget.contactId == 'nadia' && _messages.length >= 4;

    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.sm,
                  AppSpacing.pageMargin,
                  AppSpacing.sm,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleIconButton(
                          key: const ValueKey('discussion_back'),
                          icon: Icons.arrow_back,
                          tooltip: 'Retour',
                          size: 40,
                          iconSize: 20,
                          backgroundColor: scheme.surfaceContainerHighest,
                          foregroundColor: scheme.onSurfaceVariant,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _ContactAvatar(contact: _contact, size: 40),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      _contact.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.labelLg.copyWith(
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  if (_contact.verified) ...[
                                    const SizedBox(width: AppSpacing.xs),
                                    Icon(
                                      Icons.verified,
                                      size: 16,
                                      color: scheme.primary,
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                _contact.status,
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('discussion_more'),
                          tooltip: 'Plus d’options',
                          icon: Icon(
                            Icons.more_vert,
                            size: 20,
                            color: scheme.onSurfaceVariant,
                          ),
                          onPressed: _showOptions,
                        ),
                      ],
                    ),
                    if (listing != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      _ListingChip(
                        listing: listing,
                        onTap: widget.onListingTap ?? _openListingDetail,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              key: const ValueKey('discussion_thread'),
              controller: _scrollController,
              cacheExtent: 1200,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.md,
              ),
              children: [
                if (_messages.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 64),
                    child: Column(
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 40,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Aucun message pour le moment',
                          style: AppTypography.labelLg.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Envoyez le premier message pour démarrer la '
                          'conversation.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (showDateSeparator) ...[
                  const _DateSeparator('Hier'),
                  const SizedBox(height: AppSpacing.md),
                  _bubbleRow(_messages[0], 0),
                  const SizedBox(height: AppSpacing.md),
                  _bubbleRow(_messages[1], 1),
                  const SizedBox(height: AppSpacing.md),
                  const _DateSeparator('Aujourd’hui'),
                  const SizedBox(height: AppSpacing.md),
                  _bubbleRow(_messages[2], 2),
                  const SizedBox(height: AppSpacing.md),
                  _bubbleRow(_messages[3], 3),
                ] else
                  for (var i = 0; i < _messages.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.md),
                    _bubbleRow(_messages[i], i),
                  ],
                if (_messages.length > 4)
                  for (var i = 4; i < _messages.length; i++) ...[
                    const SizedBox(height: AppSpacing.md),
                    _bubbleRow(_messages[i], i),
                  ],
                if (_typing) ...[
                  const SizedBox(height: AppSpacing.md),
                  _typingBubble(),
                ],
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.sm,
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_photoAttached || _docAttached) ...[
                    if (_photoAttached) _photoPreviewCard(context),
                    if (_photoAttached && _docAttached)
                      const SizedBox(height: AppSpacing.xs),
                    if (_docAttached) _docPreviewCard(context),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (_attachMenuOpen) ...[
                    _attachMenu(context),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Row(
                    children: [
                      Material(
                        color: scheme.primaryContainer,
                        shape: const CircleBorder(),
                        child: InkWell(
                          key: const ValueKey('discussion_attach'),
                          customBorder: const CircleBorder(),
                          onTap: () => setState(
                            () => _attachMenuOpen = !_attachMenuOpen,
                          ),
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.attach_file,
                              size: 20,
                              color: scheme.primary,
                              semanticLabel: 'Joindre un fichier',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: TextField(
                          key: const ValueKey('discussion_input'),
                          controller: _inputController,
                          maxLength: 2000,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: (_photoAttached || _docAttached)
                                ? 'Ajouter un commentaire…'
                                : 'Écrire un message...',
                            filled: true,
                            fillColor: scheme.surface,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadius.full,
                              ),
                              borderSide: BorderSide(
                                color: scheme.outlineVariant,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadius.full,
                              ),
                              borderSide: BorderSide(
                                color: scheme.outlineVariant,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadius.full,
                              ),
                              borderSide: BorderSide(color: scheme.primary),
                            ),
                          ),
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Material(
                        color: scheme.primary,
                        shape: const CircleBorder(),
                        child: InkWell(
                          key: const ValueKey('discussion_send'),
                          customBorder: const CircleBorder(),
                          onTap: _send,
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.send,
                              size: 20,
                              color: scheme.onPrimary,
                              semanticLabel: 'Envoyer',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photoPreviewCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      key: const ValueKey('discussion_photo_preview'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: SizedBox(
              width: 48,
              height: 48,
              child: _photoBytes != null
                  ? Image.memory(
                      _photoBytes!,
                      fit: BoxFit.cover,
                      width: 48,
                      height: 48,
                    )
                  : Image.asset(
                      'assets/images/property_villa.webp',
                      fit: BoxFit.cover,
                      cacheWidth: 144,
                      errorBuilder: (_, _, _) => ColoredBox(
                        color: scheme.surfaceContainerHighest,
                        child: Icon(
                          Icons.image_outlined,
                          color: scheme.primary,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Justificatif_domicile.jpg',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMd.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.check_circle, size: 16, color: scheme.primary),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '1,8 Mo · Prêt à envoyer',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('discussion_photo_remove'),
            tooltip: 'Retirer la photo',
            icon: Icon(Icons.close, size: 20, color: scheme.onSurfaceVariant),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            padding: EdgeInsets.zero,
            onPressed: _removePhoto,
          ),
        ],
      ),
    );
  }

  Widget _docPreviewCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ready = _docProgress >= 1.0;
    final sentMo = (3.5 * _docProgress).toStringAsFixed(1).replaceAll('.', ',');
    final pct = (_docProgress * 100).round();

    return Container(
      key: const ValueKey('discussion_doc_preview'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.accentGoldSoft,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: const Icon(
              Icons.description_outlined,
              size: 20,
              color: AppColors.onAccentGold,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Dossier_locataire.pdf',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMd.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      ready ? '100 %' : '$pct %',
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.primary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: LinearProgressIndicator(
                    key: const ValueKey('doc_upload_bar'),
                    value: _docProgress,
                    minHeight: 3,
                    backgroundColor: scheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation(scheme.primary),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                if (ready)
                  Row(
                    children: [
                      Icon(Icons.check_circle, size: 16, color: scheme.primary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '3,5 Mo · Prêt à envoyer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'Envoi en cours… $sentMo Mo / 3,5 Mo',
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('discussion_doc_remove'),
            tooltip: ready ? 'Retirer le document' : 'Annuler le téléversement',
            icon: Icon(Icons.close, size: 20, color: scheme.onSurfaceVariant),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            padding: EdgeInsets.zero,
            onPressed: _removeDocument,
          ),
        ],
      ),
    );
  }

  Widget _attachMenu(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 240,
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: scheme.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: scheme.onSurface.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(6),
        child: Column(
          children: [
            _attachMenuRow(
              context,
              key: const ValueKey('discussion_attach_photo'),
              icon: Icons.photo_library_outlined,
              iconBg: scheme.primaryContainer,
              iconColor: scheme.primary,
              title: 'Photo',
              subtitle: 'Galerie ou appareil',
              onTap: _addPhoto,
            ),
            _attachMenuRow(
              context,
              key: const ValueKey('discussion_attach_document'),
              icon: Icons.description_outlined,
              iconBg: AppColors.accentGoldSoft,
              iconColor: AppColors.onAccentGold,
              title: 'Document',
              subtitle: 'PDF, contrat, justificatif',
              onTap: _addDocument,
            ),
          ],
        ),
      ),
    );
  }

  Widget _attachMenuRow(
    BuildContext context, {
    Key? key,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      key: key,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
          ],
        ),
      ),
    );
  }

  Widget _bubbleRow(_ThreadMessage message, int index) {
    return _MessageBubble(
      key: ValueKey(
        'discussion_message_${message.outgoing ? 'out' : 'in'}_$index',
      ),
      message: message,
      onRetry: () => _retryMessage(message),
      onLongPress: () => _showMessageActions(message),
    );
  }

  /// Bulle « En train d'écrire… » du correspondant (maquette Stitch).
  Widget _typingBubble() {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        key: const ValueKey('chat_typing'),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'En train d’écrire…',
              style: AppTypography.labelMd.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 3),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: scheme.onSurfaceVariant,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _retryMessage(_ThreadMessage message) {
    setState(() {
      message.failed = false;
      message.delivered = true;
      message.read = true;
    });
  }
}

class _DateSeparator extends StatelessWidget {
  const _DateSeparator(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Text(
          label,
          style: AppTypography.labelSm.copyWith(color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    super.key,
    required this.message,
    this.onRetry,
    this.onLongPress,
  });

  final _ThreadMessage message;
  final VoidCallback? onRetry;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final outgoing = message.outgoing;

    return Align(
      alignment: outgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.82,
          ),
          child: Column(
            crossAxisAlignment: outgoing
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              if (message.imageBytes != null || message.imageAsset != null)
                ClipRRect(
                  key: const ValueKey('discussion_sent_photo'),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: SizedBox(
                    width: 180,
                    height: 120,
                    child: message.imageBytes != null
                        ? Image.memory(
                            message.imageBytes!,
                            fit: BoxFit.cover,
                            width: 180,
                            height: 120,
                          )
                        : Image.asset(
                            message.imageAsset!,
                            fit: BoxFit.cover,
                            cacheWidth: 360,
                            errorBuilder: (_, _, _) => ColoredBox(
                              color: scheme.surfaceContainerHighest,
                              child: Icon(
                                Icons.image_outlined,
                                size: 32,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                  ),
                )
              else if (message.docName != null)
                Container(
                  key: const ValueKey('discussion_sent_doc'),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.accentGoldSoft,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: const Icon(
                          Icons.description_outlined,
                          size: 18,
                          color: AppColors.onAccentGold,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              message.docName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelMd.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                            Text(
                              message.docSize ?? '',
                              style: AppTypography.labelSm.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              else if (message.failed)
                Row(
                  key: const ValueKey('discussion_failed_bubble'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error, size: 20, color: scheme.error),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.deepGreen.withValues(alpha: 0.9),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(AppRadius.lg),
                            topRight: Radius.circular(AppRadius.sm),
                            bottomLeft: Radius.circular(AppRadius.lg),
                            bottomRight: Radius.circular(AppRadius.lg),
                          ),
                          border: Border.all(color: scheme.error),
                        ),
                        child: Text(
                          message.text,
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.onDeepGreen,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: outgoing
                        ? AppColors.deepGreen
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(
                        outgoing ? AppRadius.lg : AppRadius.sm,
                      ),
                      topRight: Radius.circular(
                        outgoing ? AppRadius.sm : AppRadius.lg,
                      ),
                      bottomLeft: const Radius.circular(AppRadius.lg),
                      bottomRight: const Radius.circular(AppRadius.lg),
                    ),
                  ),
                  child: Text(
                    message.text,
                    style: AppTypography.bodyMd.copyWith(
                      color: outgoing
                          ? AppColors.onDeepGreen
                          : scheme.onSurface,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.xs),
              if (message.failed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Non envoyé',
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.error,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Material(
                      color: scheme.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      child: InkWell(
                        key: const ValueKey('discussion_retry'),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        onTap: onRetry,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: AppSpacing.xs,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.refresh,
                                size: 16,
                                color: scheme.error,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                'Réessayer',
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message.time,
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (outgoing) ...[
                      const SizedBox(width: AppSpacing.xs),
                      if (message.read)
                        Icon(Icons.done_all, size: 16, color: scheme.primary)
                      else if (message.delivered)
                        Icon(
                          Icons.done_all,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        )
                      else
                        Icon(
                          Icons.check,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactAvatar extends StatelessWidget {
  const _ContactAvatar({required this.contact, required this.size});

  final _Contact contact;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final asset = contact.avatarAsset;

    if (asset != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.accentGold),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          asset,
          fit: BoxFit.cover,
          cacheWidth: 120,
          errorBuilder: (_, _, _) => ColoredBox(
            color: scheme.primaryContainer,
            child: Center(
              child: Text(
                contact.initials,
                style: AppTypography.labelMd.copyWith(color: scheme.primary),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: contact.avatarColor ?? scheme.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      child: Text(
        contact.initials,
        style: AppTypography.labelMd.copyWith(
          color: contact.avatarTextColor ?? scheme.primary,
        ),
      ),
    );
  }
}

class _ListingChip extends StatelessWidget {
  const _ListingChip({required this.listing, required this.onTap});

  final Listing listing;
  final VoidCallback onTap;

  String get _chipTitle {
    switch (listing.id) {
      case 'villa-sabliere':
        return 'Villa contemporaine — La Sablière';
      case 'appartement-batterie-iv':
        return 'Appartement vue mer — Batterie IV';
      case 'duplex-angondje':
        return 'Duplex familial — Angondjé';
      case 'bureau-centre-ville':
        return 'Plateau de bureau — Centre-ville';
      default:
        return '${listing.title} — ${listing.neighborhood}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        key: const ValueKey('discussion_listing'),
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Image.asset(
                    listing.imageAsset,
                    fit: BoxFit.cover,
                    cacheWidth: 108,
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: scheme.primaryContainer,
                      child: Icon(
                        Icons.home_work_outlined,
                        size: 18,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _chipTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    Text(
                      listing.displayPriceLabel,
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.primary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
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
