import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'faq_article_screen.dart';
import 'profile_widgets.dart';
import 'rate_app_sheet.dart';
import 'report_bug_screen.dart';
import 'service_status_screen.dart';
import 'support_screen.dart';

const _faqs = [
  (
    'Comment publier une annonce ?',
    'Ouvrez « Mes annonces », appuyez sur « Nouvelle annonce » puis suivez '
        'les 5 étapes jusqu’à la publication.',
  ),
  (
    'Comment payer par Mobile Money ?',
    'Sélectionnez votre formule de boost ou d’abonnement, choisissez '
        'Airtel Money ou Moov Money et validez sur votre téléphone.',
  ),
  (
    'Délai de vérification d’une agence ?',
    'Notre équipe examine vos justificatifs (RCCM, pièce d’identité, '
        'mandat) sous 24 à 48 heures ouvrées.',
  ),
  (
    'Comment signaler une annonce ?',
    'Touchez « Signaler cette annonce » en bas de la fiche du bien pour '
        'alerter notre équipe de modération.',
  ),
];

/// Aide et support (maquette Stitch : « Aide et support »).
class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final _searchController = TextEditingController();
  int _expanded = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<int> get _visibleIndexes {
    final needle = _searchController.text.trim().toLowerCase();
    return [
      for (var i = 0; i < _faqs.length; i++)
        if (needle.isEmpty ||
            _faqs[i].$1.toLowerCase().contains(needle) ||
            _faqs[i].$2.toLowerCase().contains(needle))
          i,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visible = _visibleIndexes;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Aide et support',
            backKey: ValueKey('help_back'),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    key: const ValueKey('help_search'),
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Rechercher une question...',
                      prefixIcon: Icon(
                        Icons.search,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Questions fréquentes',
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: visible.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Text(
                              'Aucune réponse trouvée',
                              style: AppTypography.bodyMd.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              for (var v = 0; v < visible.length; v++) ...[
                                if (v > 0)
                                  Divider(
                                    height: 1,
                                    color: scheme.outlineVariant,
                                  ),
                                _faqItem(visible[v]),
                              ],
                            ],
                          ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Material(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: InkWell(
                      key: const ValueKey('help_article'),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const FaqArticleScreen(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.article_outlined,
                              size: 20,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Guide de publication',
                                    style: AppTypography.labelMd.copyWith(
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  Text(
                                    'Comment publier et vérifier une annonce',
                                    style: AppTypography.labelSm.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Contacter le support',
                          style: AppTypography.titleMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Disponible du lundi au samedi, 8h–18h.',
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                key: const ValueKey('help_email'),
                                onPressed: () async {
                                  final navigator = Navigator.of(context);
                                  try {
                                    final ok = await launchUrl(
                                      Uri.parse(
                                        'mailto:support@micasa.ga'
                                        '?subject=MI%20CASA%20—%20Support',
                                      ),
                                    );
                                    if (!ok) throw Exception();
                                  } catch (_) {
                                    navigator.push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const SupportScreen(),
                                      ),
                                    );
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: scheme.onSurface,
                                  side: BorderSide(
                                    color: scheme.outlineVariant,
                                  ),
                                  minimumSize: const Size.fromHeight(40),
                                  textStyle: AppTypography.labelMd,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                  ),
                                ),
                                icon: Icon(
                                  Icons.mail_outline,
                                  size: 20,
                                  color: scheme.primary,
                                ),
                                label: const Text('E-mail'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: FilledButton.icon(
                                key: const ValueKey('help_whatsapp'),
                                onPressed: () async {
                                  final navigator = Navigator.of(context);
                                  try {
                                    final ok = await launchUrl(
                                      Uri.parse(
                                        'https://wa.me/24177451289'
                                        '?text=Bonjour%20MI%20CASA%2C%20j%27ai%20besoin%20d%27aide.',
                                      ),
                                      mode: LaunchMode.externalApplication,
                                    );
                                    if (!ok) throw Exception();
                                  } catch (_) {
                                    navigator.push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const SupportScreen(),
                                      ),
                                    );
                                  }
                                },
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(40),
                                  textStyle: AppTypography.labelMd,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.chat_bubble_outline,
                                  size: 20,
                                ),
                                label: const Text('WhatsApp'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Material(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: InkWell(
                      key: const ValueKey('help_bug_report'),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ReportBugScreen(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.bug_report_outlined,
                              size: 20,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Signaler un bug',
                                style: AppTypography.labelMd.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Material(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: InkWell(
                      key: const ValueKey('help_rate'),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      onTap: () => showRateAppSheet(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.star_outline,
                              size: 20,
                              color: AppColors.onAccentGold,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Noter MI CASA',
                                style: AppTypography.labelMd.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Material(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: InkWell(
                      key: const ValueKey('help_service_status'),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ServiceStatusScreen(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 20,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'État du service',
                                style: AppTypography.labelMd.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                              ),
                              child: Text(
                                'Opérationnel',
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _faqItem(int index) {
    final scheme = Theme.of(context).colorScheme;
    final expanded = _expanded == index;
    final (question, answer) = _faqs[index];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: ValueKey('help_faq_$index'),
          onTap: () => setState(() => _expanded = expanded ? -1 : index),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    question,
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                  color: expanded ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        if (expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Text(
              answer,
              style: AppTypography.bodyMd.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
