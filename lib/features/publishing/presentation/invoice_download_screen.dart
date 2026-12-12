import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../core/models/listing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../profile/presentation/profile_widgets.dart';
import '../domain/boost_plan.dart';

enum _InvoicePhase { generating, failed, done }

/// Téléchargement de la facture PDF (maquette Stitch).
///
/// Démonstration : la génération progresse par paliers ; un premier
/// essai échoue à 68 % (réseau simulé), le réessai va au bout et la
/// facture devient partageable. Aucun fichier n'est réellement produit.
class InvoiceDownloadScreen extends StatefulWidget {
  const InvoiceDownloadScreen({
    super.key,
    required this.listing,
    required this.plan,
    this.reference = 'MC-2026-8492',
  });

  final Listing listing;
  final BoostPlan plan;
  final String reference;

  @override
  State<InvoiceDownloadScreen> createState() => _InvoiceDownloadScreenState();
}

class _InvoiceDownloadScreenState extends State<InvoiceDownloadScreen> {
  _InvoicePhase _phase = _InvoicePhase.generating;
  double _progress = 0;
  bool _failedOnce = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startGeneration();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startGeneration() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 120), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final next = (_progress + 0.04).clamp(0.0, 1.0);
      if (!_failedOnce && next >= 0.68) {
        _failedOnce = true;
        timer.cancel();
        setState(() {
          _progress = 0.68;
          _phase = _InvoicePhase.failed;
        });
        return;
      }
      if (next >= 1.0) {
        timer.cancel();
        setState(() {
          _progress = 1.0;
          _phase = _InvoicePhase.done;
        });
        return;
      }
      setState(() => _progress = next);
    });
  }

  void _retry() {
    setState(() => _phase = _InvoicePhase.generating);
    _startGeneration();
  }

  Future<void> _shareInvoice() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final doc = pw.Document();
      doc.addPage(
        pw.Page(
          build: (pw.Context context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'MI CASA',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Text('Facture ${widget.reference}'),
              pw.SizedBox(height: 8),
              pw.Text('${widget.plan.title} — ${widget.listing.sellerLine}'),
              pw.Text('Montant : ${widget.plan.priceLabel}'),
              pw.Text('Statut : Confirmé'),
              pw.SizedBox(height: 16),
              pw.Text('Facture officielle · MI CASA'),
            ],
          ),
        ),
      );
      final bytes = await doc.save();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/facture_${widget.reference}.pdf');
      await file.writeAsBytes(bytes);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: 'Facture MI CASA ${widget.reference}',
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Partage du reçu bientôt disponible')),
      );
    }
  }

  int get _percent => (_progress * 100).round();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Facture PDF',
            backKey: ValueKey('invoice_back'),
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
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.errorContainer,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Icon(
                            Icons.picture_as_pdf,
                            size: 24,
                            color: scheme.onErrorContainer,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Facture PDF',
                                style: AppTypography.labelLg.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                              Text(
                                '${widget.reference} · ${widget.plan.title}',
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              Text(
                                widget.listing.sellerLine,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          widget.plan.priceLabel,
                          style: AppTypography.labelMd.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  switch (_phase) {
                    _InvoicePhase.generating => _generatingSection(context),
                    _InvoicePhase.failed => _failedSection(context),
                    _InvoicePhase.done => _doneSection(context),
                  },
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _generatingSection(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: AppColors.accentGoldSoft,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                'En cours',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onAccentGold,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Spacer(),
            Text(
              '$_percent %',
              key: const ValueKey('invoice_percent'),
              style: AppTypography.labelLg.copyWith(
                color: scheme.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        LinearProgressIndicator(
          key: const ValueKey('invoice_progress_bar'),
          value: _progress,
          minHeight: 6,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Génération du PDF en cours',
          style: AppTypography.labelLg.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Mise en forme des informations de paiement et du justificatif '
          'officiel…',
          style: AppTypography.bodyMd.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _failedSection(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const ValueKey('invoice_failed'),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: scheme.errorContainer.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.error.withValues(alpha: 0.35)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline, size: 22, color: scheme.error),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Téléchargement interrompu',
                      style: AppTypography.labelLg.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'La génération de votre facture PDF n’a pas pu '
                      'aboutir. Vérifiez votre connexion et réessayez.',
                      style: AppTypography.bodyMd.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton.icon(
          key: const ValueKey('invoice_retry'),
          onPressed: _retry,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Réessayer'),
        ),
      ],
    );
  }

  Widget _doneSection(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle,
              size: 36,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Facture prête',
          textAlign: TextAlign.center,
          style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_outlined, size: 18, color: scheme.primary),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                'Facture officielle · MI CASA',
                style: AppTypography.labelMd.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          key: const ValueKey('invoice_share'),
          onPressed: _shareInvoice,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          icon: const Icon(Icons.share_outlined, size: 18),
          label: const Text('Partager le reçu'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton(
          key: const ValueKey('invoice_done'),
          onPressed: () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          child: const Text('Terminer'),
        ),
      ],
    );
  }
}
