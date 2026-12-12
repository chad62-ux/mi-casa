import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'profile_widgets.dart';

// Dépendances réelles du pubspec (section `dependencies`, dans l'ordre du
// fichier). `marionette_flutter` n'est utilisée qu'en debug. Le texte complet
// de chaque licence est affiché par `showLicensePage` (voir `_openLicenses`).
const _libraries = [
  (
    name: 'flutter',
    version: 'SDK Flutter',
    license: 'BSD-3-Clause',
    link: 'flutter.dev',
  ),
  (
    name: 'flutter_localizations',
    version: 'SDK Flutter',
    license: 'BSD-3-Clause',
    link: 'flutter.dev',
  ),
  (
    name: 'intl',
    version: 'any',
    license: 'BSD-3-Clause',
    link: 'pub.dev/packages/intl',
  ),
  (
    name: 'cupertino_icons',
    version: '^1.0.8',
    license: 'Licence MIT',
    link: 'pub.dev/packages/cupertino_icons',
  ),
  (
    name: 'go_router',
    version: '^17.0.0',
    license: 'BSD-3-Clause',
    link: 'pub.dev/packages/go_router',
  ),
  (
    name: 'marionette_flutter',
    version: '^1.0.0',
    license: 'Apache 2.0',
    link: 'pub.dev/packages/marionette_flutter',
  ),
  (
    name: 'share_plus',
    version: '^12.0.2',
    license: 'BSD-3-Clause',
    link: 'pub.dev/packages/share_plus',
  ),
  (
    name: 'url_launcher',
    version: '^6.3.2',
    license: 'BSD-3-Clause',
    link: 'pub.dev/packages/url_launcher',
  ),
  (
    name: 'image_picker',
    version: '^1.2.2',
    license: 'BSD-3-Clause',
    link: 'pub.dev/packages/image_picker',
  ),
  (
    name: 'path_provider',
    version: '^2.1.5',
    license: 'BSD-3-Clause',
    link: 'pub.dev/packages/path_provider',
  ),
  (
    name: 'pdf',
    version: '^3.12.0',
    license: 'Apache 2.0',
    link: 'pub.dev/packages/pdf',
  ),
  (
    name: 'connectivity_plus',
    version: '^7.3.2',
    license: 'BSD-3-Clause',
    link: 'pub.dev/packages/connectivity_plus',
  ),
  (
    name: 'sentry_flutter',
    version: '^9.30.2',
    license: 'Licence MIT',
    link: 'pub.dev/packages/sentry_flutter',
  ),
  (
    name: 'shared_preferences',
    version: '^2.3.2',
    license: 'BSD-3-Clause',
    link: 'pub.dev/packages/shared_preferences',
  ),
];

/// Écran « Licences open source » : liste les dépendances du pubspec ;
/// « Voir » ouvre la page de licences intégrée de Flutter.
class LicensesScreen extends StatefulWidget {
  const LicensesScreen({super.key});

  @override
  State<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends State<LicensesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<({String name, String version, String license, String link})>
  get _visible {
    final needle = _searchController.text.trim().toLowerCase();
    return [
      for (final library in _libraries)
        if (needle.isEmpty ||
            library.name.toLowerCase().contains(needle) ||
            library.license.toLowerCase().contains(needle) ||
            library.link.toLowerCase().contains(needle))
          library,
    ];
  }

  void _openLicenses() {
    showLicensePage(
      context: context,
      applicationName: 'MI CASA',
      applicationVersion: '1.0.0',
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final libraries = _visible;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Licences open source',
            backKey: ValueKey('licenses_back'),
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
                  TextField(
                    key: const ValueKey('licenses_search'),
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Rechercher une bibliothèque…',
                      prefixIcon: Icon(Icons.search, size: 20),
                    ),
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    () {
                      final count = libraries.length;
                      final plural = count > 1 ? 's' : '';
                      final state = _searchController.text.trim().isEmpty
                          ? 'intégrée'
                          : 'trouvée';
                      return '$count bibliothèque$plural tierce$plural '
                          '$state$plural';
                    }(),
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (libraries.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Text(
                        'Aucune bibliothèque ne correspond à votre recherche.',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMd.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (var i = 0; i < libraries.length; i++) ...[
                            if (i > 0)
                              Divider(height: 1, color: scheme.outlineVariant),
                            _LibraryRow(
                              name: libraries[i].name,
                              version: libraries[i].version,
                              license: libraries[i].license,
                              link: libraries[i].link,
                              onOpen: _openLicenses,
                            ),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'MI CASA remercie les communautés open source qui rendent '
                    'ces outils possibles.',
                    textAlign: TextAlign.center,
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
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
}

class _LibraryRow extends StatelessWidget {
  const _LibraryRow({
    required this.name,
    required this.version,
    required this.license,
    required this.link,
    required this.onOpen,
  });

  final String name;
  final String version;
  final String license;
  final String link;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(Icons.code, size: 18, color: scheme.primary),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        version,
                        style: AppTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '$license · $link',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              key: ValueKey('license_view_${name.toLowerCase()}'),
              onPressed: onOpen,
              style: TextButton.styleFrom(
                foregroundColor: scheme.primary,
                textStyle: AppTypography.labelSm,
                minimumSize: const Size(44, 32),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              ),
              child: const Text('Voir'),
            ),
          ],
        ),
      ),
    );
  }
}
