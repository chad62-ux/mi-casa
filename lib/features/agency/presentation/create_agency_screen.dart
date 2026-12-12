import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../data/agency_demo.dart';
import 'agency_verification_screen.dart';

const _cities = [
  'Libreville',
  'Akanda',
  'Owendo',
  'Port-Gentil',
  'Franceville',
  'Lambaréné',
  'Oyem',
];

/// Écran « Créer mon agence » (maquette Stitch).
class CreateAgencyScreen extends StatefulWidget {
  const CreateAgencyScreen({super.key});

  @override
  State<CreateAgencyScreen> createState() => _CreateAgencyScreenState();
}

class _CreateAgencyScreenState extends State<CreateAgencyScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  String _city = 'Libreville';
  Uint8List? _logoBytes;
  String? _logoName;

  bool get _logoAdded => _logoName != null;

  @override
  void dispose() {
    _nameController.dispose();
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

  void _create() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Renseignez le nom de votre agence')),
      );
      return;
    }
    if (!_emailController.text.trim().contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Renseignez une adresse e-mail valide')),
      );
      return;
    }
    final phoneDigits = RegExp(r'\d').allMatches(_phoneController.text).length;
    if (phoneDigits < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Renseignez un numéro de téléphone valide'),
        ),
      );
      return;
    }
    demoAgencyName = _nameController.text.trim();
    demoAgencyCity = _city;
    demoAgencyPhone = _phoneController.text.trim();
    demoAgencyEmail = _emailController.text.trim();
    demoAgencyLogoName = _logoName;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const AgencyVerificationScreen()),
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
                  key: const ValueKey('create_agency_back'),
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
                    'Créer mon agence',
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
                  Center(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: const ValueKey('create_agency_logo'),
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        onTap: _pickLogo,
                        child: Container(
                          width: 96,
                          height: 96,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: _logoAdded
                                ? scheme.primaryContainer
                                : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(AppRadius.xl),
                            border: Border.all(
                              color: _logoAdded
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                              style: _logoAdded
                                  ? BorderStyle.solid
                                  : BorderStyle.solid,
                            ),
                          ),
                          child: _logoBytes != null
                              ? Image.memory(
                                  _logoBytes!,
                                  fit: BoxFit.cover,
                                  width: 96,
                                  height: 96,
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _logoAdded
                                          ? Icons.check_circle_outline
                                          : Icons.add_business_outlined,
                                      size: 30,
                                      color: scheme.primary,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      _logoName ?? 'Ajouter un logo',
                                      textAlign: TextAlign.center,
                                      style: AppTypography.labelSm.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _logoAdded
                        ? '$_logoName · remplacez-le en touchant l’image'
                        : 'PNG ou JPG · max 5 Mo',
                    textAlign: TextAlign.center,
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    key: const ValueKey('create_agency_name'),
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom de l’agence',
                      hintText: 'Ex. Estuaire Immobilier',
                    ),
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    key: const ValueKey('create_agency_city'),
                    initialValue: _city,
                    decoration: const InputDecoration(
                      labelText: 'Ville principale',
                    ),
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
                    key: const ValueKey('create_agency_phone'),
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Téléphone professionnel',
                      hintText: '+241 …',
                    ),
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    key: const ValueKey('create_agency_email'),
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-mail professionnel',
                      hintText: 'contact@agence.ga',
                    ),
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.accentGoldSoft,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: AppColors.accentGold.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          size: 20,
                          color: AppColors.onAccentGold,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Prochaine étape : vous devrez vérifier votre '
                            'agence (RCCM / NIF) pour obtenir le badge officiel '
                            'MI CASA.',
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.onAccentGold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    key: const ValueKey('create_agency_submit'),
                    onPressed: _create,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      textStyle: AppTypography.labelLg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: const Text('Créer mon agence'),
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
