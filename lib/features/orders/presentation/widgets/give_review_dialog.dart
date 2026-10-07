import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/data/auth_providers.dart';
import '../../data/order_providers.dart';
import '../../domain/order.dart';

/// "Give Review" — a 1–5 star rating plus a required comment, matching
/// production's review modal (shown only for a completed order, one per
/// order). The placeholder text keeps production's own typo ("Somthing")
/// since it's user-visible copy, not a bug in this app's code.
Future<void> showGiveReviewDialog(BuildContext context, WidgetRef ref, Order order) {
  return showDialog<void>(
    context: context,
    builder: (context) => _GiveReviewDialog(order: order),
  );
}

class _GiveReviewDialog extends ConsumerStatefulWidget {
  const _GiveReviewDialog({required this.order});

  final Order order;

  @override
  ConsumerState<_GiveReviewDialog> createState() => _GiveReviewDialogState();
}

class _GiveReviewDialogState extends ConsumerState<_GiveReviewDialog> {
  int _rating = 0;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_rating == 0 || _commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rating and write something.')),
      );
      return;
    }

    final isGoods = widget.order.kind == OrderKind.goods;
    final reviewerName = ref.read(authProvider)?.fullName ?? 'Anonymous Buyer';
    ref.read(ordersProvider.notifier).submitReview(
          order: widget.order,
          rating: _rating.toDouble(),
          comment: _commentController.text.trim(),
          reviewerName: reviewerName,
        );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isGoods ? 'Product Review success' : 'Review Successfully done')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Give Review'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final starValue = i + 1;
              return IconButton(
                onPressed: () => setState(() => _rating = starValue),
                icon: Icon(
                  starValue <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
                  color: AppTheme.ratingStarColor,
                  size: 32,
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _commentController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Write Somthing About This Product *',
              hintText: 'Write here ...',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _submit, child: const Text('Submit')),
      ],
    );
  }
}
