import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Aperçu d'une conversation, partagé entre la liste des messages et la
/// recherche dans les messages.
class ConversationPreview {
  const ConversationPreview({
    required this.id,
    required this.name,
    required this.initials,
    required this.preview,
    required this.time,
    required this.listingTitle,
    required this.searchPreview,
    this.avatarAsset,
    this.verified = false,
    this.unread = 0,
    this.avatarColor,
  });

  final String id;
  final String name;
  final String initials;
  final String preview;
  final String time;
  final String listingTitle;
  final String searchPreview;
  final String? avatarAsset;
  final bool verified;
  final int unread;
  final Color? avatarColor;
}

/// Libellé compact d'un compteur de non-lus (« 3 », « 99+ » au-delà de 99,
/// maquette Stitch « Badges non lus »).
String unreadBadgeLabel(int count) => count > 99 ? '99+' : '$count';

/// Conversations de démonstration en attendant Supabase/Realtime.
const conversations = [
  ConversationPreview(
    id: 'nadia',
    name: 'Nadia Obiang',
    initials: 'NO',
    preview: 'La villa à La Sablière est disponible demain matin.',
    time: '10:42',
    listingTitle: 'Villa contemporaine — La Sablière',
    searchPreview:
        'La villa à La Sablière est disponible demain matin pour une visite.',
    avatarAsset: 'assets/images/avatar_nadia.webp',
    verified: true,
    unread: 2,
  ),
  ConversationPreview(
    id: 'estuaire-immo',
    name: 'Estuaire Immo',
    initials: 'EI',
    preview: 'Nous avons reçu votre dossier pour Batterie IV.',
    time: '09:18',
    listingTitle: 'Appartement T4 — Batterie IV',
    searchPreview:
        'Nous avons aussi un bien proche de La Sablière libre dès lundi.',
    unread: 1,
    avatarColor: AppColors.lightPrimaryContainer,
  ),
  ConversationPreview(
    id: 'marc-nzoghe',
    name: 'Marc Nzoghe',
    initials: 'MN',
    preview: 'Merci, je vous confirme le rendez-vous à Angondjé.',
    time: 'Hier',
    listingTitle: 'Terrain constructible — La Sablière',
    searchPreview:
        'Merci, le dossier pour le terrain à La Sablière est bien complet.',
    avatarColor: AppColors.accentGoldSoft,
  ),
  ConversationPreview(
    id: 'clarisse-mba',
    name: 'Clarisse Mba',
    initials: 'CM',
    preview: 'Le plateau de bureau est toujours libre au Centre-ville.',
    time: 'Lun',
    listingTitle: 'Plateau de bureau — Centre-ville',
    searchPreview: 'Le plateau de bureau est toujours libre au Centre-ville.',
    avatarColor: AppColors.lightSurfaceVariant,
  ),
];
