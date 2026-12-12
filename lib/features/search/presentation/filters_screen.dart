import 'package:flutter/material.dart';

import '../../../core/models/listing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../data/demo_listings.dart';
import '../domain/filter_criteria.dart';
import 'neighborhoods_sheet.dart';
import 'suggest_district_screen.dart';

/// Écran Filtres (maquette Stitch : « Filtres »), ouvert depuis la recherche.
class FiltersScreen extends StatefulWidget {
  const FiltersScreen({super.key, this.initialCriteria, this.query = ''});

  /// Critères courants à réhydrater (reprise sans perte à la réouverture).
  final FilterCriteria? initialCriteria;

  /// Requête texte courante de la recherche (le compteur « Voir les N
  /// biens » l'inclut pour annoncer le vrai nombre de résultats).
  final String query;

  @override
  State<FiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen> {
  static const _propertyTypes = [
    'Appartement',
    'Villa',
    'Maison',
    'Terrain',
    'Bureau',
    'Commerce',
  ];
  static const _cities = [
    'Libreville',
    'Akanda',
    'Owendo',
    'Port-Gentil',
    'Franceville',
    'Lambaréné',
  ];
  static const _bedroomOptions = ['Tout', '1+', '2+', '3+', '4+', '5+'];

  String _transaction = 'Location';
  final Set<String> _types = {'Appartement', 'Villa'};
  String _city = 'Libreville';
  final Set<String> _neighborhoodsSelected = {'Sablière', 'Batterie IV'};
  final _minController = TextEditingController(text: '250 000');
  final _maxController = TextEditingController(text: '1 500 000');
  double _budgetMax = 1500000;
  String _bedrooms = '3+';
  bool _furnished = true;

  /// Plafond du slider selon la transaction (les ventes dépassent 3 M).
  int get _sliderMax => _transaction == 'Vente' ? 150000000 : 3000000;

  @override
  void initState() {
    super.initState();
    final criteria = widget.initialCriteria;
    if (criteria == null) return;
    _transaction = criteria.transaction;
    _types
      ..clear()
      ..addAll(criteria.types);
    _city = criteria.city;
    _neighborhoodsSelected
      ..clear()
      ..addAll(criteria.neighborhoods);
    _minController.text = criteria.minPrice == null
        ? ''
        : _formatBudget(criteria.minPrice!.toDouble());
    _maxController.text = criteria.maxPrice == null
        ? ''
        : _formatBudget(criteria.maxPrice!.toDouble());
    _budgetMax = (criteria.maxPrice ?? 1500000)
        .clamp(100000, _sliderMax)
        .toDouble();
    _bedrooms = criteria.minBedrooms == null
        ? 'Tout'
        : '${criteria.minBedrooms}+';
    _furnished = criteria.furnishedOnly;
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  FilterCriteria _currentCriteria() {
    int? parsePrice(String text) {
      final digits = text.replaceAll(RegExp(r'\s'), '');
      return digits.isEmpty ? null : int.tryParse(digits);
    }

    return FilterCriteria(
      transaction: _transaction,
      types: {..._types},
      city: _city,
      neighborhoods: {..._neighborhoodsSelected},
      minPrice: parsePrice(_minController.text),
      maxPrice: parsePrice(_maxController.text) ?? _budgetMax.round(),
      minBedrooms: _bedrooms == 'Tout'
          ? null
          : int.tryParse(_bedrooms.replaceAll('+', '')),
      furnishedOnly: _furnished,
    );
  }

  /// Résultats annoncés : critères + requête texte courante éventuelle.
  List<Listing> _countedListings() {
    final criteria = _currentCriteria();
    final needle = normalizeSearchText(widget.query);
    return demoListings.where((listing) {
      if (!listingMatchesFilters(listing, criteria)) return false;
      if (needle.isEmpty) return true;
      return normalizeSearchText(listing.title).contains(needle) ||
          normalizeSearchText(listing.description).contains(needle) ||
          normalizeSearchText(listing.neighborhood).contains(needle) ||
          normalizeSearchText(listing.city).contains(needle);
    }).toList();
  }

  void _apply() {
    Navigator.of(context).pop(_currentCriteria());
  }

  void _reset() {
    // Réinitialiser = aucun critère (catalogue complet, transaction par défaut).
    setState(() {
      _transaction = 'Location';
      _types
        ..clear()
        ..addAll(_propertyTypes);
      _city = '';
      _neighborhoodsSelected.clear();
      _minController.text = '';
      _maxController.text = '';
      _budgetMax = 3000000;
      _bedrooms = 'Tout';
      _furnished = false;
    });
  }

  static String _formatBudget(double value) {
    final digits = value.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  void _toggleIn(Set<String> set, String value) {
    setState(() {
      if (!set.remove(value)) set.add(value);
    });
  }

  Future<void> _openNeighborhoods() async {
    final result = await showNeighborhoodsSheet(
      context,
      initialSelected: _neighborhoodsSelected,
    );
    if (result != null && mounted) {
      setState(() {
        _neighborhoodsSelected
          ..clear()
          ..addAll(result);
      });
    }
  }

  Widget _neighborhoodsField(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _neighborhoodsSelected;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        key: const ValueKey('filters_neighborhoods_field'),
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: _openNeighborhoods,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  selected.isEmpty
                      ? 'Sélectionner des quartiers'
                      : selected.join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMd.copyWith(
                    color: selected.isEmpty
                        ? scheme.onSurfaceVariant
                        : scheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                Icons.chevron_right,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(0, 76, 0, 112),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.lg,
                    AppSpacing.pageMargin,
                    AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionLabel('Type de transaction'),
                      const SizedBox(height: AppSpacing.sm),
                      _TransactionSegment(
                        value: _transaction,
                        onChanged: (v) => setState(() {
                          _transaction = v;
                          if (_budgetMax > _sliderMax) {
                            _budgetMax = _sliderMax.toDouble();
                            _maxController.text = _formatBudget(_budgetMax);
                          }
                        }),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _SectionLabel('Type de bien'),
                      const SizedBox(height: AppSpacing.sm),
                      _ChipGroup(
                        options: _propertyTypes,
                        selected: _types,
                        onToggle: (v) => _toggleIn(_types, v),
                        keyPrefix: 'filter_type',
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _SectionLabel('Ville'),
                      const SizedBox(height: AppSpacing.sm),
                      DropdownButton<String>(
                        key: const ValueKey('filter_city'),
                        value: _city,
                        isExpanded: true,
                        underline: Container(
                          height: 1,
                          color: scheme.outlineVariant,
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: '',
                            child: Text('Toutes les villes'),
                          ),
                          for (final city in _cities)
                            DropdownMenuItem(value: city, child: Text(city)),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _city = value);
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _SectionLabel('Quartiers'),
                      const SizedBox(height: AppSpacing.sm),
                      _neighborhoodsField(context),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          key: const ValueKey('filters_suggest_district'),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const SuggestDistrictScreen(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.add_location_alt_outlined,
                            size: 18,
                          ),
                          label: const Text(
                            'Vous ne trouvez pas votre quartier ?',
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _SectionLabel(
                        _transaction == 'Vente'
                            ? 'Prix de vente (FCFA)'
                            : 'Budget mensuel (FCFA)',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: _BudgetField(
                              label: 'Minimum',
                              controller: _minController,
                              fieldKey: const ValueKey('filter_budget_min'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _BudgetField(
                              label: 'Maximum',
                              controller: _maxController,
                              fieldKey: const ValueKey('filter_budget_max'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Slider(
                        key: const ValueKey('filter_budget_slider'),
                        value: _budgetMax.clamp(100000, _sliderMax).toDouble(),
                        min: 100000,
                        max: _sliderMax.toDouble(),
                        divisions: 58,
                        onChanged: (value) {
                          setState(() {
                            _budgetMax = value;
                            _maxController.text = _formatBudget(value);
                          });
                        },
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '100 000 FCFA',
                            style: AppTypography.labelSm.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            _formatBudget(_sliderMax.toDouble()),
                            style: AppTypography.labelSm.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _SectionLabel('Chambres'),
                      const SizedBox(height: AppSpacing.sm),
                      _ChipGroup(
                        options: _bedroomOptions,
                        selected: {_bedrooms},
                        onToggle: (v) => setState(() => _bedrooms = v),
                        keyPrefix: 'filter_bedrooms',
                        single: true,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _FurnishedSwitch(
                        value: _furnished,
                        onChanged: (v) => setState(() => _furnished = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(
                  bottom: BorderSide(color: scheme.outlineVariant),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filtres',
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  CircleIconButton(
                    key: const ValueKey('filters_close'),
                    icon: Icons.close,
                    tooltip: 'Fermer les filtres',
                    size: 40,
                    iconSize: 20,
                    backgroundColor: scheme.surfaceContainerHighest,
                    foregroundColor: scheme.onSurfaceVariant,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    TextButton(
                      key: const ValueKey('filters_reset'),
                      onPressed: _reset,
                      child: Text(
                        'Réinitialiser',
                        style: AppTypography.labelMd.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton(
                        key: const ValueKey('filters_apply'),
                        onPressed: _apply,
                        child: Text(
                          'Voir les ${_countedListings().length} biens',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.labelMd.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}

class _TransactionSegment extends StatelessWidget {
  const _TransactionSegment({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          for (final option in ['Location', 'Vente']) ...[
            if (option == 'Vente') const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Semantics(
                selected: value == option,
                button: true,
                label: option,
                child: InkWell(
                  key: ValueKey('filters_transaction_${option.toLowerCase()}'),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  onTap: () => onChanged(option),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: value == option
                          ? scheme.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      option,
                      style: AppTypography.labelMd.copyWith(
                        color: value == option
                            ? scheme.onPrimary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChipGroup extends StatelessWidget {
  const _ChipGroup({
    required this.options,
    required this.selected,
    required this.onToggle,
    required this.keyPrefix,
    this.single = false,
  });

  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final String keyPrefix;
  final bool single;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final option in options)
          Semantics(
            selected: selected.contains(option),
            button: true,
            label: option,
            child: InkWell(
              key: ValueKey('${keyPrefix}_$option'),
              borderRadius: BorderRadius.circular(AppRadius.full),
              onTap: () => onToggle(option),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: selected.contains(option)
                      ? scheme.primary
                      : AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: selected.contains(option)
                        ? scheme.primary
                        : scheme.outlineVariant,
                  ),
                ),
                child: Text(
                  option,
                  style: AppTypography.labelMd.copyWith(
                    color: selected.contains(option)
                        ? scheme.onPrimary
                        : scheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BudgetField extends StatelessWidget {
  const _BudgetField({
    required this.label,
    required this.controller,
    required this.fieldKey,
  });

  final String label;
  final TextEditingController controller;
  final Key fieldKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelSm.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          key: fieldKey,
          controller: controller,
          keyboardType: TextInputType.number,
          style: AppTypography.bodyMd.copyWith(
            color: scheme.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          decoration: const InputDecoration(
            suffixText: 'FCFA',
            suffixStyle: TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _FurnishedSwitch extends StatelessWidget {
  const _FurnishedSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Meublé uniquement',
                  style: AppTypography.labelMd.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Biens équipés et prêts à habiter',
                  style: AppTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Semantics(
            toggled: value,
            button: true,
            label: 'Meublé uniquement',
            child: InkWell(
              key: const ValueKey('filters_furnished'),
              borderRadius: BorderRadius.circular(AppRadius.full),
              onTap: () => onChanged(!value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 48,
                height: 28,
                padding: const EdgeInsets.all(4),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: value
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceWhite,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
