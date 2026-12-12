import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/status_scaffold.dart';
import 'profile_widgets.dart';

enum _Severity { low, medium, high }

/// Taille lisible d'une capture : « X,X Mo » au-delà de 1 Mio,
/// sinon « X Ko » (arrondi).
String _formatScreenshotSize(int bytes) {
  if (bytes >= 1024 * 1024) {
    final mo = (bytes / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',');
    return '$mo Mo';
  }
  return '${(bytes / 1024).round()} Ko';
}

/// Signalement de bug (maquette Stitch : « Signaler un bug »).
///
/// Démonstration : l'envoi est simulé ; la capture éventuellement
/// sélectionnée reste locale et n'est pas téléversée (Lot B : Storage).
class ReportBugScreen extends StatefulWidget {
  const ReportBugScreen({super.key});

  @override
  State<ReportBugScreen> createState() => _ReportBugScreenState();
}

class _ReportBugScreenState extends State<ReportBugScreen> {
  final _descriptionController = TextEditingController();
  final _stepsController = TextEditingController();
  _Severity _severity = _Severity.low;
  String? _screenshotName;
  int? _screenshotSize;

  @override
  void dispose() {
    _descriptionController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  Future<void> _pickScreenshot() async {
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
      _screenshotName = name;
      _screenshotSize = size;
    });
  }

  void _submit() {
    if (_descriptionController.text.trim().isEmpty) {
      showAppToast(
        context,
        'Décrivez le problème rencontré',
        type: AppToastType.error,
      );
      return;
    }
    showAppToast(context, 'Bug signalé — merci !', type: AppToastType.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Signaler un bug',
            backKey: ValueKey('bug_report_back'),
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
                    'Gravité du problème',
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _severityOption(
                    context,
                    value: _Severity.low,
                    key: const ValueKey('bug_severity_faible'),
                    icon: Icons.info_outline,
                    color: scheme.primary,
                    label: 'Faible',
                    description: 'Petit désagrément sans blocage.',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _severityOption(
                    context,
                    value: _Severity.medium,
                    key: const ValueKey('bug_severity_moderee'),
                    icon: Icons.warning_amber_outlined,
                    color: AppColors.accentGold,
                    label: 'Modérée',
                    description: 'Fonction gênée mais utilisable.',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _severityOption(
                    context,
                    value: _Severity.high,
                    key: const ValueKey('bug_severity_critique'),
                    icon: Icons.error_outline,
                    color: scheme.error,
                    label: 'Critique',
                    description: 'Bloquant ou argent en jeu.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Description du problème',
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    key: const ValueKey('bug_description'),
                    controller: _descriptionController,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText: 'Que s’est-il passé ?',
                      alignLabelWithHint: true,
                    ),
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Étapes pour reproduire',
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    key: const ValueKey('bug_steps'),
                    controller: _stepsController,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText: '1. …\n2. …\n3. …',
                      alignLabelWithHint: true,
                    ),
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Captures d’écran',
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Facultatif · max 3',
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    key: const ValueKey('bug_add_screenshot'),
                    onPressed: _pickScreenshot,
                    icon: const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 18,
                    ),
                    label: const Text('Ajouter une capture'),
                  ),
                  if (_screenshotName != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      key: const ValueKey('bug_screenshot_chip'),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 22,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              '$_screenshotName · '
                              '${_formatScreenshotSize(_screenshotSize ?? 0)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelMd.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          IconButton(
                            key: const ValueKey('bug_screenshot_remove'),
                            tooltip: 'Retirer la capture',
                            onPressed: () => setState(() {
                              _screenshotName = null;
                              _screenshotSize = null;
                            }),
                            icon: const Icon(Icons.close, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Container(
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
                            Icon(
                              Icons.devices_outlined,
                              size: 18,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Informations techniques',
                                style: AppTypography.labelMd.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                              ),
                              child: Text(
                                'Prérempli',
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const StatusInfoRow(
                          label: 'Application',
                          value: 'MI CASA v1.0.0',
                        ),
                        const StatusInfoRow(
                          label: 'Système',
                          value: 'Android (APK démo)',
                        ),
                        const StatusInfoRow(
                          label: 'Réseau',
                          value: '4G · Libreville',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    key: const ValueKey('bug_submit'),
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    icon: const Icon(Icons.send, size: 18),
                    label: const Text('Envoyer'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _severityOption(
    BuildContext context, {
    required _Severity value,
    required Key key,
    required IconData icon,
    required Color color,
    required String label,
    required String description,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _severity == value;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () => setState(() => _severity = value),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 20,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(icon, size: 20, color: color),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    Text(
                      description,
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
      ),
    );
  }
}
