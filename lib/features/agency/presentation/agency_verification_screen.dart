import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../profile/presentation/support_screen.dart';
import '../../publishing/domain/my_listing_status.dart';
import '../../publishing/presentation/my_listings_screen.dart';
import '../data/agency_demo.dart';
import 'kyc_document_rejected_screen.dart';

enum _KycStatus { pending, verified, rejected, suspended }

/// Écran « Vérification agence » (maquette Stitch), avec les variantes
/// En attente / Vérifié / Rejeté et l'aperçu des documents KYC.
class AgencyVerificationScreen extends StatefulWidget {
  const AgencyVerificationScreen({super.key});

  @override
  State<AgencyVerificationScreen> createState() =>
      _AgencyVerificationScreenState();
}

class _AgencyVerificationScreenState extends State<AgencyVerificationScreen> {
  _KycStatus _status = _KycStatus.pending;
  bool _mandateAdded = true;

  void _showKycPreview({
    required String name,
    required String meta,
    required bool rejected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final scheme = Theme.of(sheetContext).colorScheme;
        return Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.xxl),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.md,
            AppSpacing.pageMargin,
            AppSpacing.lg,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Aperçu du document',
                        key: const ValueKey('kyc_preview_title'),
                        style: AppTypography.headlineMd.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      color: rejected ? scheme.error : scheme.outlineVariant,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        rejected
                            ? Icons.description_outlined
                            : Icons.verified_outlined,
                        size: 48,
                        color: rejected ? scheme.error : scheme.primary,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: AppTypography.labelMd.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        meta,
                        style: AppTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: rejected
                              ? scheme.error.withValues(alpha: 0.12)
                              : scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          rejected ? 'Rejeté · illisible' : 'Conforme',
                          style: AppTypography.labelSm.copyWith(
                            color: rejected
                                ? scheme.error
                                : scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (rejected)
                  Text(
                    'Le document RCCM est illisible. Importez une copie nette '
                    'et soumettez à nouveau votre dossier.',
                    style: AppTypography.bodyMd.copyWith(color: scheme.error),
                  )
                else
                  Text(
                    'Document chiffré et utilisé uniquement pour vérifier votre '
                    'agence.',
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton(
                  key: const ValueKey('kyc_preview_close'),
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: scheme.onSurface,
                    side: BorderSide(color: scheme.outlineVariant),
                    textStyle: AppTypography.labelLg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: const Text('Fermer'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openRejectedDocument() async {
    final replaced = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const KycDocumentRejectedScreen(),
      ),
    );
    if (!mounted) return;
    if (replaced ?? false) {
      setState(() => _status = _KycStatus.pending);
    }
  }

  void _submit() {
    setState(() => _status = _KycStatus.pending);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Dossier soumis — examen sous 24 à 48 h ouvrées'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                CircleIconButton(
                  key: const ValueKey('kyc_back'),
                  icon: Icons.arrow_back,
                  tooltip: 'Retour',
                  size: 40,
                  iconSize: 20,
                  backgroundColor: scheme.surfaceContainerHighest,
                  foregroundColor: scheme.onSurfaceVariant,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Vérification agence',
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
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
                      _statusChip(
                        key: const ValueKey('kyc_status_pending'),
                        label: 'En attente',
                        value: _KycStatus.pending,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _statusChip(
                        key: const ValueKey('kyc_status_verified'),
                        label: 'Vérifié',
                        value: _KycStatus.verified,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _statusChip(
                        key: const ValueKey('kyc_status_rejected'),
                        label: 'Rejeté',
                        value: _KycStatus.rejected,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _statusChip(
                        key: const ValueKey('kyc_status_suspended'),
                        label: 'Suspendu',
                        value: _KycStatus.suspended,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _statusCard(scheme),
                  if (_status == _KycStatus.suspended) ...[
                    const SizedBox(height: AppSpacing.lg),
                    _suspendedImpacts(scheme),
                    const SizedBox(height: AppSpacing.md),
                    _suspendedSupport(scheme),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Fournissez les justificatifs officiels de votre agence '
                    'pour obtenir le badge vérifié et rassurer vos futurs '
                    'clients.',
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _documentRow(
                          key: const ValueKey('kyc_document_rccm'),
                          name: 'Registre de commerce',
                          meta: 'rccm_estuaire_2026.pdf · 1,4 Mo',
                          action: 'Remplacer',
                          icon: Icons.description_outlined,
                          rejected:
                              _status == _KycStatus.rejected ||
                              _status == _KycStatus.suspended,
                          onTap: () {
                            if (_status == _KycStatus.rejected ||
                                _status == _KycStatus.suspended) {
                              _openRejectedDocument();
                            } else {
                              _showKycPreview(
                                name: 'rccm_estuaire_2026.pdf',
                                meta: 'Registre de commerce · 1,4 Mo',
                                rejected: false,
                              );
                            }
                          },
                        ),
                        Divider(height: 1, color: scheme.outlineVariant),
                        _documentRow(
                          key: const ValueKey('kyc_document_cni'),
                          name: 'Pièce d’identité',
                          meta: 'cni_nadia_obiang.jpg · 840 Ko',
                          action: 'Voir',
                          icon: Icons.badge_outlined,
                          onTap: () => _showKycPreview(
                            name: 'cni_nadia_obiang.jpg',
                            meta: 'Pièce d’identité · 840 Ko',
                            rejected: false,
                          ),
                        ),
                        Divider(height: 1, color: scheme.outlineVariant),
                        _documentRow(
                          key: const ValueKey('kyc_document_mandate'),
                          name: 'Mandat signé',
                          meta: _mandateAdded
                              ? 'mandat_estuaire_2026.pdf · 620 Ko'
                              : 'PDF ou JPG · Max 5 Mo',
                          action: _mandateAdded ? 'Voir' : 'Ajouter',
                          icon: Icons.upload_file_outlined,
                          onTap: () {
                            if (!_mandateAdded) {
                              setState(() => _mandateAdded = true);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Mandat signé ajouté au dossier',
                                  ),
                                ),
                              );
                            } else {
                              _showKycPreview(
                                name: 'mandat_estuaire_2026.pdf',
                                meta: 'Mandat signé · 620 Ko',
                                rejected: false,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          'Vos documents sont chiffrés et utilisés uniquement '
                          'pour vérifier votre agence.',
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    key: const ValueKey('kyc_submit'),
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      textStyle: AppTypography.labelLg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: const Text('Soumettre pour vérification'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip({
    required Key key,
    required String label,
    required _KycStatus value,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _status == value;

    return Expanded(
      child: Material(
        color: selected ? scheme.primary : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(AppRadius.full),
          onTap: () => setState(() => _status = value),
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
              style: AppTypography.labelSm.copyWith(
                color: selected ? scheme.onPrimary : scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusCard(ColorScheme scheme) {
    final (icon, title, message, color) = switch (_status) {
      _KycStatus.pending => (
        Icons.hourglass_top,
        'Dossier en attente',
        'Complétez les pièces manquantes puis soumettez votre dossier.',
        AppColors.accentGold,
      ),
      _KycStatus.verified => (
        Icons.verified,
        'Agence vérifiée',
        'Votre badge vérifié est actif sur toutes vos annonces.',
        scheme.primary,
      ),
      _KycStatus.rejected => (
        Icons.error_outline,
        'Vérification rejetée',
        'Le document RCCM est illisible. Importez une copie nette et '
            'soumettez à nouveau.',
        scheme.error,
      ),
      _KycStatus.suspended => (
        Icons.error_outline,
        'Vérification suspendue',
        'Le statut vérifié de $demoAgencyName SARL est temporairement '
            'suspendu pendant l’examen de votre dossier.\n'
            'Réf. #KYC-2026-041 · 10 mars 2026',
        scheme.error,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 22, color: color),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  key: const ValueKey('kyc_status_title'),
                  style: AppTypography.labelLg.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: AppTypography.bodyMd.copyWith(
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

  /// Impacts de la suspension (maquette « Vérification agence — Suspendue »).
  Widget _suspendedImpacts(ColorScheme scheme) {
    final publishedCount = demoMyListings
        .where((entry) => entry.status == MyListingStatus.published)
        .length;
    final impacts = <(IconData, String)>[
      (
        Icons.visibility_off_outlined,
        'Vos $publishedCount annonces publiées sont masquées des résultats de recherche.',
      ),
      (
        Icons.block,
        'La mise en ligne de nouvelles annonces est désactivée jusqu’à la '
            'réactivation.',
      ),
      (
        Icons.chat_outlined,
        'Vos brouillons et messages clients restent accessibles en lecture.',
      ),
    ];

    return Container(
      key: const ValueKey('kyc_suspended_impacts'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Impact sur vos annonces',
            style: AppTypography.labelLg.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < impacts.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(impacts[i].$1, size: 18, color: scheme.error),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    impacts[i].$2,
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Motif de la suspension : incohérence relevée entre le numéro '
            'RCCM déclaré et le document transmis. Notre équipe conformité '
            'doit valider votre justificatif original.',
            style: AppTypography.labelSm.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _suspendedSupport(ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.support_agent, size: 22, color: scheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Support conformité MI CASA',
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    Text(
                      'support@micasa.ga · +241 01 74 28 90',
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            key: const ValueKey('kyc_suspended_support'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SupportScreen()),
              );
            },
            icon: const Icon(Icons.mail_outline, size: 18),
            label: const Text('Contacter le support'),
          ),
        ],
      ),
    );
  }

  Widget _documentRow({
    required Key key,
    required String name,
    required String meta,
    required String action,
    required IconData icon,
    required VoidCallback onTap,
    bool rejected = false,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: key,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(
                rejected ? Icons.error_outline : icon,
                size: 22,
                color: rejected ? scheme.error : scheme.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSm.copyWith(
                        color: rejected
                            ? scheme.error
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                action,
                style: AppTypography.labelSm.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
