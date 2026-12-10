import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/form_field_label.dart';
import '../../data/address_providers.dart';
import '../../data/full_geography_repository.dart';

/// One picked level's id, or null when nothing's picked at that level yet.
class GeoCascadeValue {
  const GeoCascadeValue({this.countryId, this.stateId, this.cityId, this.thanaId});

  final int? countryId;
  final int? stateId;
  final int? cityId;
  final int? thanaId;

  GeoCascadeValue copyWith({
    int? countryId,
    bool clearCountry = false,
    int? stateId,
    bool clearState = false,
    int? cityId,
    bool clearCity = false,
    int? thanaId,
    bool clearThana = false,
  }) =>
      GeoCascadeValue(
        countryId: clearCountry ? null : (countryId ?? this.countryId),
        stateId: clearState ? null : (stateId ?? this.stateId),
        cityId: clearCity ? null : (cityId ?? this.cityId),
        thanaId: clearThana ? null : (thanaId ?? this.thanaId),
      );
}

/// Country → State → City → Thana, each level loading once its parent is
/// picked, and clearing everything below it when it changes — matches
/// Buyer Web's `GeoSelect`, which (unlike [DistrictThanaFields]) lets a
/// delivery address be anywhere, not just Bangladesh.
class GeoCascadeSelect extends ConsumerWidget {
  const GeoCascadeSelect({
    super.key,
    required this.value,
    required this.onChanged,
    this.required = true,
    this.errors = const {},
  });

  final GeoCascadeValue value;
  final ValueChanged<GeoCascadeValue> onChanged;
  final bool required;

  /// Per-level server error text, keyed "country"/"state"/"city"/"thana".
  final Map<String, String> errors;

  Widget _level({
    required String label,
    required String error,
    required AsyncValue<List<GeoOption>> async,
    required int? value,
    required ValueChanged<int?>? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FormFieldLabel(label, required: required),
          async.when(
            data: (options) => DropdownButtonFormField<int>(
              initialValue: options.any((o) => o.id == value) ? value : null,
              isExpanded: true,
              hint: Text('Select $label', overflow: TextOverflow.ellipsis),
              items: [for (final o in options) DropdownMenuItem(value: o.id, child: Text(o.name, overflow: TextOverflow.ellipsis))],
              onChanged: onChanged,
              decoration: InputDecoration(errorText: error.isEmpty ? null : error),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (e, s) => Text('Could not load $label options.', style: const TextStyle(color: Color(0xFFB42318))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countries = ref.watch(countryOptionsProvider);
    final states = value.countryId == null
        ? const AsyncValue<List<GeoOption>>.data(<GeoOption>[])
        : ref.watch(stateOptionsProvider(value.countryId!));
    final cities = (value.countryId == null || value.stateId == null)
        ? const AsyncValue<List<GeoOption>>.data(<GeoOption>[])
        : ref.watch(cityOptionsProvider((countryId: value.countryId!, stateId: value.stateId!)));
    final thanas = (value.countryId == null || value.stateId == null || value.cityId == null)
        ? const AsyncValue<List<GeoOption>>.data(<GeoOption>[])
        : ref.watch(thanaOptionsProvider((countryId: value.countryId!, stateId: value.stateId!, cityId: value.cityId!)));
    final noThanasYet = value.cityId != null && (thanas.value?.isEmpty ?? false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _level(
          label: 'Country',
          error: errors['country'] ?? '',
          async: countries,
          value: value.countryId,
          onChanged: (id) => onChanged(value.copyWith(countryId: id, clearState: true, clearCity: true, clearThana: true)),
        ),
        _level(
          label: 'State',
          error: errors['state'] ?? '',
          async: states,
          value: value.stateId,
          onChanged: value.countryId == null
              ? null
              : (id) => onChanged(value.copyWith(stateId: id, clearCity: true, clearThana: true)),
        ),
        _level(
          label: 'City',
          error: errors['city'] ?? '',
          async: cities,
          value: value.cityId,
          onChanged: value.stateId == null ? null : (id) => onChanged(value.copyWith(cityId: id, clearThana: true)),
        ),
        _level(
          label: 'Thana',
          error: errors['thana'] ?? '',
          async: thanas,
          value: value.thanaId,
          onChanged: value.cityId == null ? null : (id) => onChanged(value.copyWith(thanaId: id)),
        ),
        if (noThanasYet)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('No thanas are listed for this city yet.', style: TextStyle(color: Colors.black54, fontSize: 12)),
          ),
      ],
    );
  }
}
