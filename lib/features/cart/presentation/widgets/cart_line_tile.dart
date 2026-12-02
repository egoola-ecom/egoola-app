import 'package:flutter/material.dart';

import '../../../../core/widgets/app_network_image.dart';
import '../../../catalog/domain/gig_detail.dart';
import '../../domain/cart.dart';

/// One cart line: image, title, variant, live unit price, a +/- stepper that
/// edits the line's own quantity (products) or duration (gigs), the line
/// subtotal and a remove button. A line that is no longer [CartLine.available]
/// stays visible but flagged and struck through — never hidden.
class CartLineTile extends StatelessWidget {
  const CartLineTile({
    super.key,
    required this.line,
    required this.busy,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartLine line;

  /// A request for this line is in flight; the steppers pause.
  final bool busy;
  final VoidCallback onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final unit = line.isService ? (priceUnitLabel(line.priceType)) : null;
    final strike = line.available ? null : TextDecoration.lineThrough;
    final muted = line.available ? Colors.black87 : Colors.black38;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Opacity(
            opacity: line.available ? 1 : 0.5,
            child: ExcludeSemantics(
              child: AppNetworkImage(url: line.imageUrl, width: 72, height: 72, borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: muted, decoration: strike),
                ),
                if (line.variantLabel.isNotEmpty)
                  Text(line.variantLabel, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  'BDT ${line.unitPrice.toStringAsFixed(0)} ৳${unit == null ? '' : ' / $unit'}',
                  style: TextStyle(color: Colors.black54, fontSize: 13, decoration: strike),
                ),
                if (!line.available)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      'No longer available — remove it to continue',
                      style: TextStyle(color: Color(0xFFB42318), fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (line.isService && line.priceType == 'fixed')
                      const Text('Fixed price', style: TextStyle(color: Colors.black54))
                    else ...[
                      _StepperButton(icon: Icons.remove, label: 'Decrease', onTap: busy ? null : onDecrement),
                      SizedBox(
                        width: line.isService ? 76 : 32,
                        child: Text(
                          line.isService ? durationText(line.amount, line.priceType) : '${line.amount}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      _StepperButton(icon: Icons.add, label: 'Increase', onTap: busy ? null : onIncrement),
                    ],
                    const Spacer(),
                    Text(
                      'BDT ${line.lineSubtotal.toStringAsFixed(0)} ৳',
                      style: TextStyle(fontWeight: FontWeight.w800, color: muted, decoration: strike),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: busy ? null : onRemove,
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
            tooltip: 'Remove',
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFD8DDDA)),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 16, color: onTap == null ? Colors.black26 : Colors.black87),
          ),
        ),
      ),
    );
  }
}
