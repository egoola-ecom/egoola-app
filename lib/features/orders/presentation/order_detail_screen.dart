import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/empty_state.dart';
import '../data/order_providers.dart';
import '../data/order_repository.dart';
import '../../catalog/domain/gig_detail.dart';
import '../../reviews/data/review_providers.dart';
import '../../reviews/data/review_repository.dart';
import '../domain/order.dart';
import 'widgets/order_status_chip.dart';
import 'widgets/pay_now_dialog.dart';

/// One order: items and money, the frozen delivery address, the payment with
/// its own timeline, the order's timeline, and Cancel while it is allowed.
class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  bool _cancelling = false;
  String? _notice;

  Future<void> _cancel() async {
    final reason = await showDialog<String>(context: context, builder: (context) => const _CancelDialog());
    if (reason == null) return;
    final text = reason;

    setState(() {
      _cancelling = true;
      _notice = null;
    });
    try {
      await ref.read(orderRepositoryProvider).cancel(widget.orderId, reason: text);
    } on OrderException catch (e) {
      _notice = e.message;
    } catch (_) {
      _notice = 'Something went wrong. Please try again.';
    }
    // Show the order as it is now — it may have moved on since this page loaded.
    ref.invalidate(orderDetailProvider(widget.orderId));
    ref.invalidate(orderFeedProvider);
    if (mounted) setState(() => _cancelling = false);
  }

  Future<void> _payNow() async {
    final paid = await showPayNowDialog(context, widget.orderId);
    if (paid == true) {
      ref.invalidate(orderDetailProvider(widget.orderId));
      ref.invalidate(orderFeedProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(orderDetailProvider(widget.orderId));

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 40,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: Text('Order #${widget.orderId}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) {
          if (e is OrderException && e.notFound) {
            return const EmptyState(icon: Icons.receipt_long_outlined, message: "We couldn't find that order.");
          }
          return Center(
            child: TextButton(
              onPressed: () => ref.invalidate(orderDetailProvider(widget.orderId)),
              child: const Text('Could not load this order. Tap to retry.'),
            ),
          );
        },
        data: (order) => _body(order),
      ),
    );
  }

  Widget _body(OrderDetail order) {
    String money(double v) => 'BDT ${v.toStringAsFixed(0)} ৳';
    final a = order.address;
    final placed = order.createdAt == null ? null : DateFormat('dd MMM yyyy, hh:mm a').format(order.createdAt!);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            StatusChip.order(order.status),
            const SizedBox(width: 8),
            StatusChip(label: order.isService ? 'Service' : 'Product', color: Colors.black54),
          ],
        ),
        if (order.canPayNow || order.status.canCancel)
          Row(
            children: [
              if (order.canPayNow) ...[
                OutlinedButton(onPressed: _payNow, child: const Text('Pay now')),
                const SizedBox(width: 8),
              ],
              if (order.status.canCancel)
                TextButton(
                  onPressed: _cancelling ? null : _cancel,
                  style: TextButton.styleFrom(foregroundColor: Colors.redAccent, padding: EdgeInsets.zero),
                  child: Text(_cancelling ? 'Cancelling…' : 'Cancel order'),
                ),
            ],
          ),
        if (_notice != null) _banner(_notice!, const Color(0xFFFEF3F2), const Color(0xFFB42318)),
        if (order.shownReason != null)
          _banner('${order.status == OrderStatus.cancelled ? 'Cancelled' : 'Rejected'}: ${order.shownReason}', const Color(0xFFF2F4F7), Colors.black87),
        const SizedBox(height: 12),
        _card([
          Text('Seller: ${order.seller?.name ?? 'Egoola'}', style: const TextStyle(fontWeight: FontWeight.w700)),
          if (placed != null) Text('Placed $placed', style: const TextStyle(color: Colors.black54, fontSize: 12)),
          const SizedBox(height: 8),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.title}\n${_rate(item, money)}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      Text(money(item.subtotal), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    ],
                  ),
                  if (order.status == OrderStatus.delivered)
                    _ReviewBlock(orderId: order.id, listingId: '${item.listingId}'),
                ],
              ),
            ),
          const Divider(),
          _line('Subtotal', money(order.subtotal)),
          _line('Delivery', money(order.deliveryCost)),
          _line('Discount', money(order.discount)),
          _line('To pay', money(order.payable), bold: true),
        ]),
        if (a != null) ...[
          const SizedBox(height: 12),
          _card([
            const Text('Delivering to', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(a.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(a.lines, style: const TextStyle(fontSize: 13)),
            Text([a.placeText, a.zip].whereType<String>().where((s) => s.isNotEmpty).join(' — '), style: const TextStyle(color: Colors.black54, fontSize: 12)),
            Text(a.phone, style: const TextStyle(fontSize: 13)),
          ]),
        ],
        if (order.payment case final p?) ...[
          const SizedBox(height: 12),
          _card([
            Row(
              children: [
                const Expanded(child: Text('Payment', style: TextStyle(fontWeight: FontWeight.w800))),
                StatusChip.payment(p.status),
              ],
            ),
            const SizedBox(height: 4),
            Text('${p.method} · ${money(p.amount)}', style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 8),
            _Timeline(rows: p.history, label: (s) => PaymentStatus.parse(s).label),
          ]),
        ],
        const SizedBox(height: 12),
        _card([
          const Text('Order history', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          _Timeline(rows: order.history, label: (s) => OrderStatus.parse(s).label),
        ]),
      ],
    );
  }

  /// "BDT 500 ৳ × 2" for a product line; "BDT 100 ৳ / hour × 3 hours" for a gig.
  String _rate(OrderItem item, String Function(double) money) {
    if (item.qty != null) return '${money(item.price)} × ${item.qty}';
    final unit = item.priceType == 'fixed' ? '' : _unitOf(item.priceType);
    return '${money(item.price)}${unit.isEmpty ? '' : ' / $unit'} × ${durationText(item.duration ?? 1, item.priceType)}';
  }

  String _unitOf(String? priceType) => priceUnitLabel(priceType) ?? '';

  Widget _banner(String text, Color bg, Color fg) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: TextStyle(color: fg)),
      );

  Widget _card(List<Widget> children) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE7EBE9)), borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );

  Widget _line(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Row(
          children: [
            Expanded(child: Text(label, style: TextStyle(color: bold ? Colors.black87 : Colors.black54, fontSize: 13))),
            Text(value, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500, fontSize: 13)),
          ],
        ),
      );
}

/// Status moves, newest first: the new status, what it came from, when, who,
/// and the reason when there is one.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.rows, required this.label});

  final List<StatusChange> rows;
  final String Function(String) label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final r in rows)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10, left: 4),
            padding: const EdgeInsets.only(left: 12),
            decoration: const BoxDecoration(border: Border(left: BorderSide(color: Color(0xFFD0D5DD), width: 2))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: label(r.to), style: const TextStyle(fontWeight: FontWeight.w700)),
                      if (r.from != null) TextSpan(text: '  (from ${label(r.from!)})', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                    ],
                  ),
                ),
                Text(
                  [
                    if (r.at != null) DateFormat('dd MMM yyyy, hh:mm a').format(r.at!),
                    if (r.by != null) r.by!,
                  ].join(' · '),
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
                if (r.reason != null && r.reason!.isNotEmpty) Text('Reason: ${r.reason}', style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Asks for confirmation and an optional reason. Pops the reason (possibly
/// empty) to cancel, or `null` to keep the order. It owns its controller, so
/// the controller outlives the dialog's closing animation.
class _CancelDialog extends StatefulWidget {
  const _CancelDialog();

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cancel this order?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('You can only do this before the seller ships it, and it cannot be undone.'),
          const SizedBox(height: 12),
          TextField(
            controller: _reason,
            maxLength: 500,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Reason (optional)'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Keep the order')),
        TextButton(onPressed: () => Navigator.pop(context, _reason.text), child: const Text('Yes, cancel it')),
      ],
    );
  }
}

/// Lets the buyer write a review for one delivered-order item — write-once:
/// once submitted it shows as already reviewed, with no edit/delete UI.
class _ReviewBlock extends ConsumerStatefulWidget {
  const _ReviewBlock({required this.orderId, required this.listingId});

  final int orderId;
  final String listingId;

  @override
  ConsumerState<_ReviewBlock> createState() => _ReviewBlockState();
}

class _ReviewBlockState extends ConsumerState<_ReviewBlock> {
  bool _open = false;
  bool _submitting = false;
  String? _error;
  final _content = TextEditingController();

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _content.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(reviewActionsProvider).submit(orderId: widget.orderId, listingId: widget.listingId, content: text);
      if (mounted) setState(() => _open = false);
    } on ReviewException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not submit your review. Please try again.';
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final myReviews = ref.watch(myReviewsForOrderProvider(widget.orderId));
    return myReviews.when(
      data: (reviews) {
        final reviewed = reviews.any((r) => r.listingId == widget.listingId);
        if (reviewed) {
          return const Padding(
            padding: EdgeInsets.only(top: 2, bottom: 2),
            child: Text(
              'You reviewed this item',
              style: TextStyle(color: Color(0xFF1BAE5C), fontSize: 12, fontWeight: FontWeight.w700),
            ),
          );
        }
        if (!_open) {
          return Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _open = true),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
              child: const Text('Write a review'),
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _content,
                maxLines: 3,
                maxLength: 1000,
                decoration: const InputDecoration(hintText: 'Write a review for this item…'),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _submitting ? null : () => setState(() => _open = false),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    child: Text(_submitting ? 'Submitting…' : 'Submit review'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (e, s) => const SizedBox.shrink(),
    );
  }
}
