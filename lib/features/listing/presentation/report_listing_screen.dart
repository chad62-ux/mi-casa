import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../profile/presentation/my_reports_screen.dart';
import '../../profile/presentation/profile_widgets.dart';

const _reasons = <(String, String)>[
  ('fraud', 'Annonce frauduleuse'),
  ('inappropriate', 'Contenu inapproprié'),
  ('duplicate', 'Doublon'),
  ('unavailable', 'Bien déjà loué ou vendu'),
  ('harassment', 'Harcèlement'),
  ('other', 'Autre'),
];

/// Signaler cette annonce (maquette Stitch : « Signaler cette annonce »).
class ReportListingScreen extends StatefulWidget {
  const ReportListingScreen({super.key});

  @override
  State<ReportListingScreen> createState() => _ReportListingScreenState();
}

class _ReportListingScreenState extends State<ReportListingScreen> {
  String _reason = 'fraud';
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
        type: 'Annonce',
        subject: 'Annonce signalée',
        reason: reasonLabel,
        date: 'À l’instant',
        reference: '#SIG-${400 + demoReports.length}',
        status: 'En cours',
        icon: Icons.home_work_outlined,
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
            title: 'Signaler cette annonce',
            backKey: ValueKey('report_back'),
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
                    'Sélectionnez le motif qui correspond le mieux à votre '
                    'signalement. Nos équipes vérifient chaque demande de '
                    'manière confidentielle.',
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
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
                    key: const ValueKey('report_comment'),
                    controller: _commentController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Précisez les détails de votre signalement...',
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
              child: OutlinedButton(
                key: const ValueKey('report_submit'),
                onPressed: _submit,
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                  backgroundColor: AppColors.surfaceWhite,
                  side: BorderSide(color: scheme.error, width: 2),
                  minimumSize: const Size.fromHeight(52),
                  textStyle: AppTypography.labelLg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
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
            ? scheme.primaryContainer.withValues(alpha: 0.35)
            : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          key: ValueKey('report_reason_$value'),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () => setState(() => _reason = value),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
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
                const SizedBox(width: AppSpacing.sm),
                Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? scheme.primary : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: scheme.primary,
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
