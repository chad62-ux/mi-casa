import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/models/user_profile.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/auth_page_header.dart';
import 'welcome_success_screen.dart';

/// Configuration du profil (maquette Stitch : « Configuration du profil »).
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, this.phoneNumber, this.role});

  /// Numéro vérifié à l'OTP, affiché ensuite sur le profil.
  final String? phoneNumber;

  /// Rôle choisi à l'inscription (client/agent/agency).
  final String? role;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  static const _cities = [
    'Libreville',
    'Port-Gentil',
    'Franceville',
    'Oyem',
    'Lambaréné',
    'Moanda',
    'Mouila',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _agencyController = TextEditingController();
  String _city = _cities.first;
  Uint8List? _avatarBytes;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onNameChanged);
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    _agencyController.dispose();
    super.dispose();
  }

  void _onNameChanged() => setState(() {});

  Future<void> _pickAvatar() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        imageQuality: 85,
      );
      if (picked == null) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Aucune photo sélectionnée')),
        );
        return;
      }
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() => _avatarBytes = bytes);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Photo non ajoutée')),
      );
    }
  }

  UserProfile get _profile => UserProfile(
    fullName: _nameController.text.trim(),
    city: _city,
    phone: widget.phoneNumber,
    role: widget.role ?? 'client',
    avatarBytes: _avatarBytes,
    agencyName: _agencyController.text.trim().isEmpty
        ? null
        : _agencyController.text.trim(),
  );

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // Maquette « Bienvenue sur MI CASA — Succès » avant l'accueil.
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WelcomeSuccessScreen(profile: _profile),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initials = _profile.initials;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.lg,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthPageHeader(
                  title: 'Complétez votre profil',
                  onBack: () => popOrGo(context, AppRoutes.otp),
                  subtitle: Text(
                    'Présentez-vous en quelques secondes pour démarrer sur '
                    'MI CASA.',
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: InkWell(
                    key: const ValueKey('profile_setup_avatar'),
                    onTap: _pickAvatar,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    child: Semantics(
                      button: true,
                      label: 'Ajouter une photo de profil',
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 96,
                                height: 96,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: scheme.primaryContainer,
                                  border: Border.all(
                                    color: scheme.primary,
                                    width: 2,
                                  ),
                                ),
                                child: _avatarBytes == null
                                    ? Text(
                                        initials,
                                        style: AppTypography.headlineMd
                                            .copyWith(
                                              color: scheme.onPrimaryContainer,
                                            ),
                                      )
                                    : ClipOval(
                                        child: Image.memory(
                                          _avatarBytes!,
                                          width: 96,
                                          height: 96,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: scheme.primary,
                                    border: Border.all(
                                      color: Theme.of(
                                        context,
                                      ).scaffoldBackgroundColor,
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.photo_camera_outlined,
                                    size: 16,
                                    color: scheme.onPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Ajouter une photo',
                            style: AppTypography.labelMd.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _FieldLabel(label: 'Nom complet'),
                const SizedBox(height: AppSpacing.xs),
                TextFormField(
                  key: const ValueKey('profile_setup_name'),
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  decoration: const InputDecoration(
                    hintText: 'Ex. Marc Kouassi',
                  ),
                  validator: (value) =>
                      (value == null || value.trim().length < 2)
                      ? 'Indiquez votre nom complet'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                _FieldLabel(label: 'Ville'),
                const SizedBox(height: AppSpacing.xs),
                DropdownButtonFormField<String>(
                  key: const ValueKey('profile_setup_city'),
                  initialValue: _city,
                  items: [
                    for (final city in _cities)
                      DropdownMenuItem(value: city, child: Text(city)),
                  ],
                  onChanged: (city) => setState(() => _city = city ?? _city),
                  decoration: const InputDecoration(),
                ),
                const SizedBox(height: AppSpacing.md),
                _FieldLabel(label: 'Nom de l’agence (optionnel)'),
                const SizedBox(height: AppSpacing.xs),
                TextField(
                  key: const ValueKey('profile_setup_agency'),
                  controller: _agencyController,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.organizationName],
                  decoration: const InputDecoration(
                    hintText: 'Ex. Estuaire Immobilier',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline, size: 16, color: scheme.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Vos informations restent confidentielles et ne sont '
                        'jamais partagées sans votre accord.',
                        style: AppTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  key: const ValueKey('profile_setup_continue'),
                  label: 'Continuer',
                  onPressed: _save,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTypography.labelMd.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}
