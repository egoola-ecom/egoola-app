import 'package:flutter/material.dart';

import '../../domain/order.dart';

/// A small coloured pill for a status. Each order and payment status has its
/// own colour, in the same family as the job and bid statuses.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color});

  factory StatusChip.order(OrderStatus status) => StatusChip(label: status.label, color: _orderColor(status));

  factory StatusChip.payment(PaymentStatus status) => StatusChip(label: status.label, color: _paymentColor(status));

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}

Color _orderColor(OrderStatus s) => switch (s) {
      OrderStatus.pending => const Color(0xFFB54708),
      OrderStatus.accepted => const Color(0xFF175CD3),
      OrderStatus.inProgress => const Color(0xFF5925DC),
      OrderStatus.shipped => const Color(0xFF0E7090),
      OrderStatus.delivered => const Color(0xFF027A48),
      OrderStatus.rejected => const Color(0xFF344054),
      OrderStatus.cancelled => const Color(0xFFB42318),
      OrderStatus.other => Colors.black54,
    };

Color _paymentColor(PaymentStatus s) => switch (s) {
      PaymentStatus.due => const Color(0xFFB54708),
      PaymentStatus.initiated => const Color(0xFF175CD3),
      PaymentStatus.paid => const Color(0xFF027A48),
      PaymentStatus.failed => const Color(0xFFB42318),
      PaymentStatus.cancelled => const Color(0xFF667085),
      PaymentStatus.partiallyPaid => const Color(0xFF5925DC),
      PaymentStatus.other => Colors.black54,
    };
