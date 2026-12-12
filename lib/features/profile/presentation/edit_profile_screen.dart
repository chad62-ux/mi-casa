import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/models/user_profile.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'change_phone_screen.dart';
import 'profile_widgets.dart';

/// Édition du profil (maquette Stitch : « Éditer le profil »).
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const _cities = [
    'Libreville',
    'Port-Gentil',
    'Franceville',
    'Oyem',
    'Lambaréné',
  ];

  late final TextEditingController _nameController = TextEditingController(
    text: widget.profile.fullName,
  );
  late final TextEditingController _bioController = TextEditingController(
    text: widget.profile.bio.isNotEmpty
        ? widget.profile.bio
        : 'Conseillère immobilière à Libreville. Villas et appartements de '
              'standing à La Sablière et Batterie IV.',
  );
  late String _city = widget.profile.city;

  List<String> get _cityOptions => _cities.contains(widget.profile.city)
      ? _cities
      : [widget.profile.city, ..._cities];

  Uint8List? _avatarBytes;

  Future<void> _pickAvatar() async {
    Uint8List? bytes;
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        imageQuality: 85,
      );
      bytes = await picked?.readAsBytes();
    } catch (_) {
      bytes = null;
    }
    if (!mounted) return;
    if (bytes != null) {
      setState(() => _avatarBytes = bytes);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucune photo sélectionnée')),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Indiquez votre nom')));
      return;
    }
    final updated = widget.profile.copyWith(
      fullName: _nameController.text.trim(),
      city: _city,
      bio: _bioController.text.trim(),
      avatarBytes: _avatarBytes ?? widget.profile.avatarBytes,
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(updated);
    messenger.showSnackBar(const SnackBar(content: Text('Profil enregistré')));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Éditer le profil',
            backKey: ValueKey('edit_profile_back'),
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 96,
                    height: 96,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: scheme.primary, width: 2),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _avatarBytes != null
                              ? Image.memory(
                                  _avatarBytes!,
                                  fit: BoxFit.cover,
                                  width: 96,
                                  height: 96,
                                )
                              : widget.profile.avatarAsset != null
                              ? Image.asset(
                                  widget.profile.avatarAsset!,
                                  fit: BoxFit.cover,
                                  cacheWidth: 288,
                                  errorBuilder: (_, _, _) =>
                                      _initialsFallback(),
                                )
                              : _initialsFallback(),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Material(
                            color: AppColors.deepGreen,
                            shape: const CircleBorder(),
                            child: InkWell(
                              key: const ValueKey('edit_profile_photo'),
                              customBorder: const CircleBorder(),
                              onTap: _pickAvatar,
                              child: Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: scheme.surface,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.photo_camera_outlined,
                                  size: 16,
                                  color: AppColors.onDeepGreen,
                                  semanticLabel: 'Modifier la photo de profil',
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Changer la photo',
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Align(alignment: Alignment.centerLeft, child: _label('Nom')),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    key: const ValueKey('edit_profile_name'),
                    controller: _nameController,
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _label('Ville'),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<String>(
                    key: const ValueKey('edit_profile_city'),
                    initialValue: _city,
                    isExpanded: true,
                    items: [
                      for (final city in _cityOptions)
                        DropdownMenuItem(
                          value: city,
                          child: Text(
                            city,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _city = value);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Align(alignment: Alignment.centerLeft, child: _label('Bio')),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    key: const ValueKey('edit_profile_bio'),
                    controller: _bioController,
                    maxLines: 3,
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _label('Téléphone'),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  InkWell(
                    key: const ValueKey('edit_profile_phone_tap'),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ChangePhoneScreen(),
                        ),
                      );
                    },
                    child: TextField(
                      key: const ValueKey('edit_profile_phone'),
                      controller: TextEditingController(
                        text: widget.profile.phone ?? '+241 077 45 12 89',
                      ),
                      enabled: false,
                      keyboardType: TextInputType.phone,
                      style: AppTypography.bodyMd.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.lock_outlined,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                        filled: true,
                        fillColor: scheme.surfaceContainerHighest.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Touchez le champ pour modifier ce numéro vérifié.',
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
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
                key: const ValueKey('edit_profile_save'),
                onPressed: _save,
                child: const Text('Enregistrer'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _initialsFallback() {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.primary,
      child: Center(
        child: Text(
          widget.profile.initials,
          style: AppTypography.headlineMd.copyWith(color: scheme.onPrimary),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: AppTypography.labelMd.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}
