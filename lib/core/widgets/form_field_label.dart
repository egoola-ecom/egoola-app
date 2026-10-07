import 'package:flutter/material.dart';

/// A bold field label with an optional red `*`, matching the style
/// Checkout's "Delivery Address" form established — reused here by every
/// Phase 5 form (Sign Up) that needed the same look.
class FormFieldLabel extends StatelessWidget {
  const FormFieldLabel(this.label, {super.key, this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w700, fontSize: 13),
          children: [
            if (required) const TextSpan(text: '* ', style: TextStyle(color: Colors.redAccent)),
            TextSpan(text: label),
          ],
        ),
      ),
    );
  }
}

/// A plain dropdown field, matching Checkout's District/Thana look.
class SimpleDropdownField<T> extends StatelessWidget {
  const SimpleDropdownField({super.key, required this.hint, required this.value, required this.items, required this.onChanged});

  final String hint;
  final T? value;
  final List<T> items;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      hint: Text(hint, overflow: TextOverflow.ellipsis),
      items: [for (final item in items) DropdownMenuItem(value: item, child: Text('$item', overflow: TextOverflow.ellipsis))],
      onChanged: onChanged,
    );
  }
}
