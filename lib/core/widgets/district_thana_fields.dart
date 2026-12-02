import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/catalog/data/catalog_providers.dart';
import 'form_field_label.dart';

/// The "District" + dependent "Thana / PS" dropdown pair, shared by every
/// form that collects an address (Checkout, Sign Up) — matches production's
/// own AJAX-populated District→Thana dropdowns.
class DistrictThanaFields extends ConsumerWidget {
  const DistrictThanaFields({
    super.key,
    required this.district,
    required this.thana,
    required this.onDistrictChanged,
    required this.onThanaChanged,
    this.required = true,
  });

  final String? district;
  final String? thana;
  final ValueChanged<String?> onDistrictChanged;
  final ValueChanged<String?> onThanaChanged;

  /// Whether the labels are starred. The dropdowns themselves never block
  /// submit — each form decides that.
  final bool required;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final districtsAsync = ref.watch(districtsProvider);
    final thanas = district == null ? const <String>[] : ref.watch(thanasProvider(district!)).value ?? const <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormFieldLabel('District', required: required),
        districtsAsync.when(
          data: (districts) => SimpleDropdownField<String>(
            hint: 'Select District',
            value: district,
            items: districts,
            onChanged: onDistrictChanged,
          ),
          loading: () => const LinearProgressIndicator(),
          error: (e, s) => const Text('Could not load districts.'),
        ),
        const SizedBox(height: 16),
        FormFieldLabel('Thana / PS', required: required),
        SimpleDropdownField<String>(
          hint: 'Select Thana',
          value: thana,
          items: thanas,
          onChanged: district == null ? null : onThanaChanged,
        ),
      ],
    );
  }
}
