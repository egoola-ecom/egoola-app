import 'package:flutter/material.dart';

import '../../domain/job.dart';

/// One row of the budget builder. A saved row ([id] set) is changed in place
/// and cannot be removed; a new row has no id.
class BudgetRow {
  BudgetRow({this.original, String priceType = 'fixed'})
      : id = original?.id,
        priceType = original?.priceType ?? priceType,
        price = TextEditingController(text: original == null ? '' : _plain(original.price)),
        note = TextEditingController(text: original?.description ?? '');

  final int? id;
  final BudgetTier? original;
  String priceType;
  final TextEditingController price;
  final TextEditingController note;

  static String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  void dispose() {
    price.dispose();
    note.dispose();
  }
}

/// The rows behind the builder, and what to send for them.
class BudgetController {
  BudgetController([List<BudgetTier>? saved])
      : rows = (saved == null || saved.isEmpty) ? [BudgetRow()] : [for (final t in saved) BudgetRow(original: t)];

  final List<BudgetRow> rows;

  Set<String> get _used => {for (final r in rows) r.priceType};

  /// A price type no row uses yet, or `null` when all five are taken.
  String? get freeType => priceTypes.where((t) => !_used.contains(t)).firstOrNull;

  /// Whether any row carries a price (a job needs at least one budget option).
  bool get hasPrice => rows.any((r) => r.price.text.trim().isNotEmpty);

  /// A price type used by two rows — the one thing the server refuses.
  String? get duplicateType {
    final seen = <String>{};
    for (final r in rows) {
      if (r.id == null && r.price.text.trim().isEmpty) continue;
      if (!seen.add(r.priceType)) return r.priceType;
    }
    return null;
  }

  /// The items to send. A new row goes whole (when it has a price). A saved
  /// row goes only when something changed, with its id and just the changed
  /// fields; an untouched saved row is left out.
  List<Map<String, dynamic>> items() {
    final out = <Map<String, dynamic>>[];
    for (final r in rows) {
      final price = r.price.text.trim();
      final note = r.note.text.trim();
      if (r.id == null) {
        if (price.isEmpty) continue;
        out.add({'price_type': r.priceType, 'price': price, if (note.isNotEmpty) 'description': note});
        continue;
      }
      final o = r.original!;
      final item = <String, dynamic>{'id': r.id};
      if (r.priceType != o.priceType) item['price_type'] = r.priceType;
      if ((double.tryParse(price) ?? -1) != o.price) item['price'] = price;
      if (note != (o.description ?? '')) item['description'] = note.isEmpty ? null : note;
      if (item.length > 1) out.add(item);
    }
    return out;
  }

  void dispose() {
    for (final r in rows) {
      r.dispose();
    }
  }
}

/// Repeatable price-type / price / note rows, one per price type.
class BudgetBuilder extends StatefulWidget {
  const BudgetBuilder({super.key, required this.controller, this.error});

  final BudgetController controller;
  final String? error;

  @override
  State<BudgetBuilder> createState() => _BudgetBuilderState();
}

class _BudgetBuilderState extends State<BudgetBuilder> {
  BudgetController get _c => widget.controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _c.rows.length; i++) _row(i, _c.rows[i]),
        if (widget.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(widget.error!, style: const TextStyle(color: Color(0xFFB42318), fontSize: 12)),
          ),
        TextButton.icon(
          onPressed: _c.freeType == null ? null : () => setState(() => _c.rows.add(BudgetRow(priceType: _c.freeType!))),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add another option'),
        ),
      ],
    );
  }

  Widget _row(int index, BudgetRow row) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE7EBE9)), borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 5,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('type-${row.hashCode}-${row.priceType}'),
                  initialValue: row.priceType,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Price type'),
                  items: [for (final t in priceTypes) DropdownMenuItem(value: t, child: Text(priceTypeLabel(t)))],
                  onChanged: (v) => setState(() => row.priceType = v ?? row.priceType),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 4,
                child: TextField(
                  controller: row.price,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Price (৳)'),
                ),
              ),
              if (row.id == null && _c.rows.length > 1)
                IconButton(
                  tooltip: 'Remove option',
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => setState(() {
                    _c.rows.removeAt(index);
                    row.dispose();
                  }),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(controller: row.note, decoration: const InputDecoration(labelText: 'Note (optional)')),
        ],
      ),
    );
  }
}
