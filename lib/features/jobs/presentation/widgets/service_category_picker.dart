import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/data/catalog_providers.dart';
import '../../../catalog/domain/service_category.dart';

/// Service categories only, one dropdown per level: choosing a category that
/// has children opens the next level, and the deepest choice is the job's
/// category. [onChanged] gets that id, or `null` while nothing is chosen.
class ServiceCategoryPicker extends ConsumerStatefulWidget {
  const ServiceCategoryPicker({super.key, required this.onChanged, this.currentName, this.error});

  /// Editing: the saved category's name. Its parents are not known, so it is
  /// shown as text with a way to choose another.
  final String? currentName;
  final ValueChanged<int?> onChanged;
  final String? error;

  @override
  ConsumerState<ServiceCategoryPicker> createState() => _ServiceCategoryPickerState();
}

class _ServiceCategoryPickerState extends ConsumerState<ServiceCategoryPicker> {
  final List<List<ServiceCategory>> _levels = [];
  final List<String?> _picked = [];
  late bool _changing = widget.currentName == null;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (_changing) _loadRoots();
  }

  Future<void> _loadRoots() async {
    try {
      final roots = await ref.read(categoryRepositoryProvider).fetchRoots('service');
      if (!mounted) return;
      setState(() {
        _failed = false;
        _levels
          ..clear()
          ..add(roots);
        _picked
          ..clear()
          ..add(null);
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _pick(int level, String? id) async {
    setState(() {
      _picked
        ..length = level + 1
        ..[level] = id;
      _levels.length = level + 1;
    });
    // An empty pick falls back to the level above.
    final fallback = level > 0 ? int.tryParse(_picked[level - 1] ?? '') : null;
    widget.onChanged(id == null ? fallback : int.parse(id));
    if (id == null) return;
    final chosen = _levels[level].firstWhere((c) => c.id == id);
    if (!chosen.hasChildren) return;
    try {
      final children = await ref.read(categoryRepositoryProvider).fetchChildren(id);
      if (!mounted || _picked.length != level + 1 || _picked[level] != id) return;
      setState(() {
        _levels.add(children);
        _picked.add(null);
      });
    } catch (_) {
      // The category itself stays chosen.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_changing) {
      return Row(
        children: [
          Expanded(child: Text(widget.currentName!, style: const TextStyle(fontWeight: FontWeight.w600))),
          TextButton(
            onPressed: () {
              setState(() => _changing = true);
              _loadRoots();
            },
            child: const Text('Change category'),
          ),
        ],
      );
    }
    if (_failed) {
      return TextButton(onPressed: _loadRoots, child: const Text('Could not load categories. Tap to retry.'));
    }
    if (_levels.isEmpty) return const LinearProgressIndicator();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _levels.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: DropdownButtonFormField<String>(
              key: ValueKey('category-$i-${_levels[i].length}'),
              initialValue: _picked[i],
              isExpanded: true,
              hint: Text(i == 0 ? 'Select category' : 'Select sub-category'),
              items: [for (final c in _levels[i]) DropdownMenuItem(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis))],
              onChanged: (v) => _pick(i, v),
            ),
          ),
        if (widget.error != null) Text(widget.error!, style: const TextStyle(color: Color(0xFFB42318), fontSize: 12)),
      ],
    );
  }
}
