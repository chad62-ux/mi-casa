import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../profile/presentation/my_reports_screen.dart';
import '../../profile/presentation/profile_widgets.dart';

const _reasons = <(String, String)>[
  ('scam', 'Tentative d’arnaque ou paiement suspect'),
  ('harassment', 'Harcèlement ou propos offensants'),
  ('spam', 'Spam ou démarchage commercial'),
  ('impersonation', 'Usurpation d’identité'),
  ('other', 'Autre motif'),
];

/// Signaler un message (maquette Stitch : « Signaler un message »).
class ReportMessageScreen extends StatefulWidget {
  const ReportMessageScreen({
    super.key,
    required this.senderName,
    required this.messageText,
    required this.messageTime,
  });

  final String senderName;
  final String messageText;
  final String messageTime;

  @override
  State<ReportMessageScreen> createState() => _ReportMessageScreenState();
}

class _ReportMessageScreenState extends State<ReportMessageScreen> {
  String _reason = 'scam';
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submit() {
    final reasonLabel = _reasons
        .firstWhere((r) => r.$1 == _reason, orElse: () => _reasons.first)
        .$2;
    demoReports.insert(
      0,
      ReportItem(
        type: 'Message',
        subject: 'Message signalé',
        reason: reasonLabel,
        date: 'À l’instant',
        reference: '#SIG-${400 + demoReports.length}',
        status: 'En cours',
        icon: Icons.chat_bubble_outline,
      ),
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Signalement envoyé. Merci.')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Signaler ce message',
            backKey: ValueKey('report_message_back'),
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
                  Text(
                    'Message concerné',
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(width: 4, color: scheme.error),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                widget.senderName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTypography.labelMd
                                                    .copyWith(
                                                      color: scheme.onSurface,
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.xs,
                                            ),
                                            Text(
                                              '• ${widget.messageTime}',
                                              style: AppTypography.labelSm
                                                  .copyWith(
                                                    color:
                                                        scheme.onSurfaceVariant,
                                                    fontFeatures: const [
                                                      FontFeature.tabularFigures(),
                                                    ],
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Icon(
                                        Icons.flag_outlined,
                                        size: 16,
                                        color: scheme.error,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '« ${widget.messageText} »',
                                    style: AppTypography.bodyMd.copyWith(
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Motif du signalement',
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (var i = 0; i < _reasons.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.sm),
                    _reasonRow(context, _reasons[i]),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Commentaire (optionnel)',
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    key: const ValueKey('report_message_comment'),
                    controller: _commentController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText:
                          'Ajoutez des précisions utiles pour notre équipe '
                          'de modération...',
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        borderSide: BorderSide(color: scheme.error),
                      ),
                    ),
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: FilledButton(
                key: const ValueKey('report_message_submit'),
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Envoyer le signalement'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reasonRow(BuildContext context, (String, String) reason) {
    final scheme = Theme.of(context).colorScheme;
    final (value, label) = reason;
    final selected = _reason == value;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: Material(
        color: selected
            ? scheme.error.withValues(alpha: 0.05)
            : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: InkWell(
          key: ValueKey('report_message_reason_$value'),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          onTap: () => setState(() => _reason = value),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(
                color: selected ? scheme.error : scheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? scheme.error : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: scheme.error,
                            shape: BoxShape.circle,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
