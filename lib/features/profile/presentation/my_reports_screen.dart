import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'profile_widgets.dart';

enum _ReportFilter { all, pending, handled }

class ReportItem {
  const ReportItem({
    required this.type,
    required this.subject,
    required this.reason,
    required this.date,
    required this.reference,
    required this.status,
    required this.icon,
  });

  final String type;
  final String subject;
  final String reason;
  final String date;
  final String reference;
  final String status;
  final IconData icon;

  bool get pending => status == 'En cours';
}

final List<ReportItem> demoReports = [
  ReportItem(
    type: 'Annonce',
    subject: 'Villa à Glass',
    reason: 'Photos trompeuses ou ne correspondant pas au bien',
    date: '09 déc. 2026',
    reference: '#SIG-402',
    status: 'En cours',
    icon: Icons.home_work_outlined,
  ),
  ReportItem(
    type: 'Message',
    subject: 'Jean-Marc K.',
    reason: 'Sollicitation financière suspecte',
    date: '04 déc. 2026',
    reference: '#SIG-389',
    status: 'Traité',
    icon: Icons.chat_bubble_outline,
  ),
  ReportItem(
    type: 'Annonce',
    subject: 'Studio Akanda',
    reason: 'Bien déjà loué ou indisponible',
    date: '27 nov. 2026',
    reference: '#SIG-361',
    status: 'Classé',
    icon: Icons.home_work_outlined,
  ),
];

/// Écran « Mes signalements » (maquette Stitch).
class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  _ReportFilter _filter = _ReportFilter.all;

  List<ReportItem> get _visible => [
    for (final report in demoReports)
      if (switch (_filter) {
        _ReportFilter.all => true,
        _ReportFilter.pending => report.pending,
        _ReportFilter.handled => !report.pending,
      })
        report,
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reports = _visible;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Mes signalements',
            backKey: ValueKey('reports_back'),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _filterChip(
                        key: const ValueKey('reports_filter_all'),
                        label: 'Tous',
                        value: _ReportFilter.all,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _filterChip(
                        key: const ValueKey('reports_filter_pending'),
                        label: 'En cours',
                        value: _ReportFilter.pending,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _filterChip(
                        key: const ValueKey('reports_filter_handled'),
                        label: 'Traités',
                        value: _ReportFilter.handled,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (reports.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.flag_outlined,
                              size: 28,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Aucun signalement',
                            key: const ValueKey('reports_empty'),
                            style: AppTypography.titleMd.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Vous n’avez envoyé aucun signalement pour le '
                            'moment. Vos signalements d’annonces ou de messages '
                            'apparaîtront ici.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyMd.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final report in reports) ...[
                      _ReportCard(report: report),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip({
    required Key key,
    required String label,
    required _ReportFilter value,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _filter == value;

    return Expanded(
      child: Material(
        color: selected ? scheme.primary : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(AppRadius.full),
          onTap: () => setState(() => _filter = value),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.labelMd.copyWith(
                color: selected ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report});

  final ReportItem report;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onHold = report.pending;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(report.icon, size: 20, color: scheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  '${report.type} · ${report.subject}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelLg.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: onHold
                      ? AppColors.accentGoldSoft
                      : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  report.status,
                  style: AppTypography.labelSm.copyWith(
                    color: onHold
                        ? AppColors.onAccentGold
                        : scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Motif : ${report.reason}',
            style: AppTypography.bodyMd.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  report.date,
                  style: AppTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Text(
                'Réf. ${report.reference}',
                style: AppTypography.labelSm.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
