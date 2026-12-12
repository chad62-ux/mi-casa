import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../data/agency_demo.dart';

const _cities = [
  'Libreville',
  'Port-Gentil',
  'Franceville',
  'Oyem',
  'Lambaréné',
];

String _initialAgencyCity() {
  final city = demoAgencyCity.split(',').first.trim();
  return _cities.contains(city) ? city : 'Libreville';
}

/// Écran « Modifier l'agence » (maquette Stitch).
class EditAgencyScreen extends StatefulWidget {
  const EditAgencyScreen({super.key});

  @override
  State<EditAgencyScreen> createState() => _EditAgencyScreenState();
}

class _EditAgencyScreenState extends State<EditAgencyScreen> {
  final _nameController = TextEditingController(text: demoAgencyName);
  final _descriptionController = TextEditingController(
    text: demoAgencyDescription,
  );
  final _phoneController = TextEditingController(text: demoAgencyPhone);
  final _emailController = TextEditingController(text: demoAgencyEmail);
  String _city = _initialAgencyCity();
  Uint8List? _logoBytes;
  String? _logoName = demoAgencyLogoName;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _logoBytes = bytes;
        _logoName = picked.name;
      });
    } catch (_) {
      return;
    }
  }

  void _save() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le nom de l’agence est obligatoire')),
      );
      return;
    }
    demoAgencyName = _nameController.text.trim();
    demoAgencyDescription = _descriptionController.text.trim();
    demoAgencyCity = _city;
    demoAgencyPhone = _phoneController.text.trim();
    demoAgencyEmail = _emailController.text.trim();
    demoAgencyLogoName = _logoName;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Informations de l’agence enregistrées')),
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
                  key: const ValueKey('edit_agency_back'),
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
                    'Modifier l’agence',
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
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.admin_panel_settings_outlined,
                          size: 20,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Seuls le propriétaire et les administrateurs '
                            'peuvent modifier les informations de l’agence.',
                            style: AppTypography.labelSm.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: const ValueKey('edit_agency_logo'),
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        onTap: _pickLogo,
                        child: Column(
                          children: [
                            Container(
                              width: 84,
                              height: 84,
                              alignment: Alignment.center,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: AppColors.deepGreen,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.xl,
                                ),
                              ),
                              child: _logoBytes != null
                                  ? Image.memory(
                                      _logoBytes!,
                                      fit: BoxFit.cover,
                                      width: 84,
                                      height: 84,
                                    )
                                  : _logoName != null
                                  ? const Icon(
                                      Icons.check_circle_outline,
                                      size: 32,
                                      color: AppColors.accentGold,
                                    )
                                  : Text(
                                      demoAgencyInitials,
                                      style: AppTypography.titleMd.copyWith(
                                        color: AppColors.accentGold,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              _logoName ?? 'Modifier le logo',
                              style: AppTypography.labelSm.copyWith(
                                color: scheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    key: const ValueKey('edit_agency_name'),
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom de l’agence',
                    ),
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    key: const ValueKey('edit_agency_description'),
                    controller: _descriptionController,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      alignLabelWithHint: true,
                    ),
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    key: const ValueKey('edit_agency_city'),
                    initialValue: _city,
                    decoration: const InputDecoration(labelText: 'Ville'),
                    items: [
                      for (final city in _cities)
                        DropdownMenuItem(value: city, child: Text(city)),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _city = value);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    key: const ValueKey('edit_agency_phone'),
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Téléphone'),
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    key: const ValueKey('edit_agency_email'),
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-mail professionnel',
                    ),
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    key: const ValueKey('edit_agency_save'),
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      textStyle: AppTypography.labelLg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: const Text('Enregistrer'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
