import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/catalog_providers.dart';

/// 5-option server-side ordering, matching egoola-web's `BrowseScreen`.
const kCatalogOrderings = <(String value, String label)>[
  ('newest', 'Newest first'),
  ('oldest', 'Oldest first'),
  ('price_asc', 'Price: low to high'),
  ('price_desc', 'Price: high to low'),
  ('title', 'Title A-Z'),
];

const kGigPriceTypes = <(String value, String label)>[
  ('hourly', 'Hourly'),
  ('daily', 'Daily'),
  ('weekly', 'Weekly'),
  ('monthly', 'Monthly'),
  ('fixed', 'Fixed price'),
];

/// Every filter the catalog (category/product-section/search) screens can
/// apply, independent of [ProductQuery]/[GigQuery] so one value object works
/// for both — each screen turns this into the right query record.
class CatalogFilters {
  const CatalogFilters({
    this.inStock,
    this.priceType,
    this.priceMin,
    this.priceMax,
    this.deliveryDaysMax,
    this.urgent,
    this.country,
    this.state,
    this.city,
    this.thana,
    this.ordering = 'newest',
  });

  static const empty = CatalogFilters();

  final bool? inStock;
  final String? priceType;
  final num? priceMin;
  final num? priceMax;
  final int? deliveryDaysMax;
  final bool? urgent;
  final int? country;
  final int? state;
  final int? city;
  final int? thana;
  final String ordering;

  bool get hasAnyFilter =>
      inStock != null ||
      priceType != null ||
      priceMin != null ||
      priceMax != null ||
      deliveryDaysMax != null ||
      urgent != null ||
      country != null ||
      state != null ||
      city != null ||
      thana != null;

  CatalogFilters copyWith({
    bool? inStock,
    String? priceType,
    num? priceMin,
    num? priceMax,
    int? deliveryDaysMax,
    bool? urgent,
    int? country,
    int? state,
    int? city,
    int? thana,
    String? ordering,
  }) => CatalogFilters(
    inStock: inStock ?? this.inStock,
    priceType: priceType ?? this.priceType,
    priceMin: priceMin ?? this.priceMin,
    priceMax: priceMax ?? this.priceMax,
    deliveryDaysMax: deliveryDaysMax ?? this.deliveryDaysMax,
    urgent: urgent ?? this.urgent,
    country: country ?? this.country,
    state: state ?? this.state,
    city: city ?? this.city,
    thana: thana ?? this.thana,
    ordering: ordering ?? this.ordering,
  );
}

/// The "Filters" button + active-filter count + the 5-option sort dropdown —
/// sits above [ListingFeed] on the category, product-section and search
/// screens. Tapping "Filters" opens [_FilterSheet] as a modal bottom sheet.
class CatalogFilterBar extends StatelessWidget {
  const CatalogFilterBar({
    super.key,
    required this.isProduct,
    required this.values,
    required this.onChanged,
  });

  /// `true` for a products-only screen, `false` for gigs-only, `null` for a
  /// mixed results list (search) — hides the stock/rate-type-specific fields.
  final bool? isProduct;
  final CatalogFilters values;
  final ValueChanged<CatalogFilters> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Row(
        children: [
          OutlinedButton.icon(
            onPressed: () async {
              final result = await showModalBottomSheet<CatalogFilters>(
                context: context,
                isScrollControlled: true,
                builder: (_) => _FilterSheet(isProduct: isProduct, initial: values),
              );
              if (result != null) onChanged(result);
            },
            icon: const Icon(Icons.filter_list_rounded, size: 18),
            label: Text(values.hasAnyFilter ? 'Filters •' : 'Filters'),
          ),
          const Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Sort ', style: TextStyle(fontSize: 12, color: Colors.black54)),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: values.ordering,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black87),
                  items: [
                    for (final o in kCatalogOrderings) DropdownMenuItem(value: o.$1, child: Text(o.$2)),
                  ],
                  onChanged: (v) {
                    if (v != null) onChanged(values.copyWith(ordering: v));
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet({required this.isProduct, required this.initial});

  final bool? isProduct;
  final CatalogFilters initial;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late bool? _inStock = widget.initial.inStock;
  late String? _priceType = widget.initial.priceType;
  late final _priceMinCtrl = TextEditingController(text: widget.initial.priceMin?.toString() ?? '');
  late final _priceMaxCtrl = TextEditingController(text: widget.initial.priceMax?.toString() ?? '');
  late final _deliveryCtrl = TextEditingController(text: widget.initial.deliveryDaysMax?.toString() ?? '');
  late bool? _urgent = widget.initial.urgent;
  late int? _country = widget.initial.country;
  late int? _state = widget.initial.state;
  late int? _city = widget.initial.city;
  late int? _thana = widget.initial.thana;

  @override
  void dispose() {
    _priceMinCtrl.dispose();
    _priceMaxCtrl.dispose();
    _deliveryCtrl.dispose();
    super.dispose();
  }

  CatalogFilters _collect() => CatalogFilters(
    inStock: _inStock,
    priceType: _priceType,
    priceMin: num.tryParse(_priceMinCtrl.text),
    priceMax: num.tryParse(_priceMaxCtrl.text),
    deliveryDaysMax: int.tryParse(_deliveryCtrl.text),
    urgent: _urgent,
    country: _country,
    state: _state,
    city: _city,
    thana: _thana,
    ordering: widget.initial.ordering,
  );

  @override
  Widget build(BuildContext context) {
    final countries = ref.watch(countriesProvider);
    final states = _country == null ? const AsyncValue<List<GeoPlace>>.data([]) : ref.watch(statesProvider(_country!));
    final cities = _state == null ? const AsyncValue<List<GeoPlace>>.data([]) : ref.watch(citiesOfStateProvider(_state!));
    final thanas = _city == null ? const AsyncValue<List<GeoPlace>>.data([]) : ref.watch(thanaPlacesProvider(_city!));

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: ListView(
          controller: scrollController,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Filter', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(const CatalogFilters()),
                  child: const Text('Clear'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (widget.isProduct == true) ...[
              const Text('Stock'),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Any'),
                    selected: _inStock == null,
                    onSelected: (_) => setState(() => _inStock = null),
                  ),
                  ChoiceChip(
                    label: const Text('In stock'),
                    selected: _inStock == true,
                    onSelected: (_) => setState(() => _inStock = true),
                  ),
                  ChoiceChip(
                    label: const Text('Sold out'),
                    selected: _inStock == false,
                    onSelected: (_) => setState(() => _inStock = false),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ] else if (widget.isProduct == false) ...[
              const Text('Rate type'),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Any'),
                    selected: _priceType == null,
                    onSelected: (_) => setState(() => _priceType = null),
                  ),
                  for (final t in kGigPriceTypes)
                    ChoiceChip(
                      label: Text(t.$2),
                      selected: _priceType == t.$1,
                      onSelected: (_) => setState(() => _priceType = t.$1),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _deliveryCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Delivered within (days)'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Urgent only'),
                value: _urgent ?? false,
                onChanged: (v) => setState(() => _urgent = v ? true : null),
              ),
              const SizedBox(height: 4),
            ],
            const Text('Price range'),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _priceMinCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price from'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _priceMaxCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price to'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Location'),
            const SizedBox(height: 4),
            countries.when(
              data: (rows) => _GeoDropdown(
                hint: 'Any country',
                value: _country,
                items: rows,
                onChanged: (v) => setState(() {
                  _country = v;
                  _state = null;
                  _city = null;
                  _thana = null;
                }),
              ),
              loading: () => const LinearProgressIndicator(),
              error: (e, s) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 8),
            states.when(
              data: (rows) => _GeoDropdown(
                hint: 'Any state/division',
                value: _state,
                items: rows,
                onChanged: _country == null
                    ? null
                    : (v) => setState(() {
                        _state = v;
                        _city = null;
                        _thana = null;
                      }),
              ),
              loading: () => const LinearProgressIndicator(),
              error: (e, s) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 8),
            cities.when(
              data: (rows) => _GeoDropdown(
                hint: 'Any city/district',
                value: _city,
                items: rows,
                onChanged: _state == null
                    ? null
                    : (v) => setState(() {
                        _city = v;
                        _thana = null;
                      }),
              ),
              loading: () => const LinearProgressIndicator(),
              error: (e, s) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 8),
            thanas.when(
              data: (rows) => _GeoDropdown(
                hint: 'Any thana',
                value: _thana,
                items: rows,
                onChanged: _city == null ? null : (v) => setState(() => _thana = v),
              ),
              loading: () => const LinearProgressIndicator(),
              error: (e, s) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_collect()),
              child: const Text('Apply filters'),
            ),
          ],
        ),
      ),
    );
  }
}

class _GeoDropdown extends StatelessWidget {
  const _GeoDropdown({required this.hint, required this.value, required this.items, required this.onChanged});

  final String hint;
  final int? value;
  final List<GeoPlace> items;
  final ValueChanged<int?>? onChanged;

  @override
  Widget build(BuildContext context) {
    // Guard against a stale selection once its parent level changes and the
    // list it came from is no longer loaded.
    final safeValue = items.any((p) => p.id == value) ? value : null;
    return DropdownButtonFormField<int>(
      initialValue: safeValue,
      isExpanded: true,
      decoration: InputDecoration(labelText: hint),
      items: [for (final p in items) DropdownMenuItem(value: p.id, child: Text(p.name))],
      onChanged: onChanged,
    );
  }
}
