import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'profile_widgets.dart';

const _subjects = [
  'Problème de paiement Mobile Money',
  'Vérification d’annonce ou d’agence',
  'Bug ou erreur technique',
  'Question sur mon compte',
  'Autre demande',
];

/// Taille lisible d'une pièce jointe : « X,X Mo » au-delà de 1 Mio,
/// sinon « X Ko » (arrondi).
String _formatAttachmentSize(int bytes) {
  if (bytes >= 1024 * 1024) {
    final mo = (bytes / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',');
    return '$mo Mo';
  }
  return '${(bytes / 1024).round()} Ko';
}

/// Écran « Contacter le support » (maquette Stitch).
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _messageController = TextEditingController();
  final _emailController = TextEditingController();
  String _subject = _subjects.first;
  String? _attachmentName;
  int? _attachmentSize;
  bool _sending = false;
  bool _sent = false;

  @override
  void dispose() {
    _messageController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment() async {
    String? name;
    int? size;
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        imageQuality: 85,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        name = picked.name;
        size = bytes.length;
      }
    } catch (_) {
      // Annulation ou erreur du sélecteur : aucun changement.
      return;
    }
    if (!mounted || name == null || size == null) return;
    setState(() {
      _attachmentName = name;
      _attachmentSize = size;
    });
  }

  Future<void> _send() async {
    final message = _messageController.text.trim();
    final email = _emailController.text.trim();
    if (message.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Renseignez votre message et une adresse e-mail valide',
          ),
        ),
      );
      return;
    }
    setState(() => _sending = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _sending = false;
      _sent = true;
    });
  }

  void _reset() {
    setState(() {
      _sent = false;
      _attachmentName = null;
      _attachmentSize = null;
      _subject = _subjects.first;
      _messageController.clear();
      _emailController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final attachmentName = _attachmentName;
    final attachmentSize = _attachmentSize;
    final hasAttachment = attachmentName != null && attachmentSize != null;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Contacter le support',
            backKey: ValueKey('support_back'),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.xl,
              ),
              child: _sent
                  ? _success(scheme)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Notre équipe à Libreville répond à vos demandes sous '
                          '24 heures ouvrées.',
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        DropdownButtonFormField<String>(
                          key: const ValueKey('support_subject'),
                          initialValue: _subject,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Sujet'),
                          items: [
                            for (final subject in _subjects)
                              DropdownMenuItem(
                                value: subject,
                                child: Text(
                                  subject,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => _subject = value);
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          key: const ValueKey('support_message'),
                          controller: _messageController,
                          minLines: 4,
                          maxLines: 7,
                          decoration: const InputDecoration(
                            labelText: 'Message',
                            alignLabelWithHint: true,
                            hintText: 'Décrivez votre demande…',
                          ),
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          key: const ValueKey('support_email'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Adresse e-mail',
                            hintText: 'vous@exemple.ga',
                          ),
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Material(
                          color: AppColors.surfaceWhite,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          child: InkWell(
                            key: const ValueKey('support_attach'),
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            onTap: _pickAttachment,
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.lg,
                                ),
                                border: Border.all(
                                  color: scheme.outlineVariant,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    hasAttachment
                                        ? Icons.check_circle_outline
                                        : Icons.add_photo_alternate_outlined,
                                    size: 22,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          hasAttachment
                                              ? '$attachmentName · '
                                                    '${_formatAttachmentSize(attachmentSize)}'
                                              : 'Ajouter une capture d’écran',
                                          style: AppTypography.labelMd.copyWith(
                                            color: scheme.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          hasAttachment
                                              ? 'Capture jointe à la demande'
                                              : 'Formats acceptés : PNG, JPG · '
                                                    'Max 5 Mo',
                                          style: AppTypography.labelSm.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (hasAttachment)
                                    IconButton(
                                      key: const ValueKey(
                                        'support_attach_remove',
                                      ),
                                      tooltip: 'Retirer la capture',
                                      onPressed: () => setState(() {
                                        _attachmentName = null;
                                        _attachmentSize = null;
                                      }),
                                      icon: const Icon(Icons.close, size: 18),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        FilledButton(
                          key: const ValueKey('support_send'),
                          onPressed: _sending ? null : _send,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                            textStyle: AppTypography.labelLg,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          child: _sending
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.onDeepGreen,
                                  ),
                                )
                              : const Text('Envoyer'),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _success(ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle_outline,
              size: 36,
              color: scheme.primary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Demande envoyée',
          key: const ValueKey('support_success'),
          textAlign: TextAlign.center,
          style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Ticket #MC-2026-4819',
          textAlign: TextAlign.center,
          style: AppTypography.labelMd.copyWith(
            color: scheme.primary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Votre message a bien été transmis à notre équipe. Vous recevrez une '
          'réponse par e-mail sous 24 heures ouvrées.',
          textAlign: TextAlign.center,
          style: AppTypography.bodyMd.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          key: const ValueKey('support_back_to_help'),
          onPressed: () => Navigator.of(context).pop(),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            textStyle: AppTypography.labelLg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          child: const Text('Retour à l’aide'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton(
          key: const ValueKey('support_again'),
          onPressed: _reset,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            foregroundColor: scheme.onSurface,
            side: BorderSide(color: scheme.outlineVariant),
            textStyle: AppTypography.labelLg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          child: const Text('Envoyer une autre demande'),
        ),
      ],
    );
  }
}
