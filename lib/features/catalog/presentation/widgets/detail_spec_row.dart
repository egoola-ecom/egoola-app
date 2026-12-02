import 'package:flutter/material.dart';

/// A "Label: Value" pair, two per row — Category/Sub-Category,
/// District/Thana, etc. on both detail screens.
class DetailSpecRow extends StatelessWidget {
  const DetailSpecRow({super.key, required this.leftLabel, required this.leftValue, this.rightLabel, this.rightValue});

  final String leftLabel;
  final String leftValue;
  final String? rightLabel;
  final String? rightValue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _Pair(label: leftLabel, value: leftValue),
          ),
          if (rightLabel != null)
            Expanded(
              child: _Pair(label: rightLabel!, value: rightValue ?? ''),
            ),
        ],
      ),
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF808080), fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 14)),
      ],
    );
  }
}
