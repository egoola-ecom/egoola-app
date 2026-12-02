import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/catalog_providers.dart';

/// The "Select Current District" / "Select Current Thana" dropdown row shown
/// at the top of Home and every category/search listing page on the real
/// site. Thana stays disabled until a district is picked, same as
/// production (its options load from the server for the chosen district).
class LocationFilterRow extends ConsumerStatefulWidget {
  const LocationFilterRow({super.key});

  @override
  ConsumerState<LocationFilterRow> createState() => _LocationFilterRowState();
}

class _LocationFilterRowState extends ConsumerState<LocationFilterRow> {
  String? _district;
  String? _thana;

  @override
  Widget build(BuildContext context) {
    final districtsAsync = ref.watch(districtsProvider);
    final thanas = _district == null
        ? const <String>[]
        : ref.watch(thanasProvider(_district!)).value ?? const <String>[];

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: districtsAsync.when(
              data: (districts) => _Dropdown<String>(
                hint: 'Select Current District',
                value: _district,
                items: districts,
                onChanged: (v) => setState(() {
                  _district = v;
                  _thana = null;
                }),
              ),
              loading: () => const _DropdownSkeleton(),
              error: (e, s) => const _DropdownSkeleton(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Dropdown<String>(
              hint: 'Select Current Thana',
              value: _thana,
              items: thanas,
              onChanged: _district == null ? null : (v) => setState(() => _thana = v),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dropdown<T> extends StatelessWidget {
  const _Dropdown({required this.hint, required this.value, required this.items, required this.onChanged});

  final String hint;
  final T? value;
  final List<T> items;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFD8DDDA)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
          hint: Text(
            hint,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.black45, fontSize: 11.5),
          ),
          items: [
            for (final item in items)
              DropdownMenuItem(
                value: item,
                child: Text('$item', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5)),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _DropdownSkeleton extends StatelessWidget {
  const _DropdownSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFD8DDDA)),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}
