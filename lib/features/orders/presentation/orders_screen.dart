import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../data/order_providers.dart';
import '../domain/order.dart';
import 'widgets/give_review_dialog.dart';

/// "My Orders" — production keeps Product orders and Service orders as
/// entirely separate page families (reached from different sidebar
/// sections, under `UserProductController`/`UserServiceController`), each
/// further split into three separate Pending/Complete/Cancel pages. There's
/// also no order-detail page anywhere in production — the "View" button on
/// every order row links straight back to that item's public listing page,
/// not to a dedicated detail screen.
///
/// This screen reproduces that content as one tabbed list per kind (Goods /
/// Services) instead of six separate pages, since a buyer-only mock app has
/// no reason to navigate between them the way a real multi-page site does —
/// but every label, status line, and flash message below is copied from the
/// real pending/complete/cancel pages, not invented. See
/// `description_phase_4.md` for the full reasoning.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final goods = orders.where((o) => o.kind == OrderKind.goods).toList();
    final services = orders.where((o) => o.kind == OrderKind.service).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          title: const Text('My Orders'),
          bottom: const TabBar(
            labelColor: AppTheme.primaryGreen,
            unselectedLabelColor: Colors.black54,
            indicatorColor: AppTheme.primaryGreen,
            tabs: [Tab(text: 'Products'), Tab(text: 'Services')],
          ),
        ),
        body: TabBarView(
          children: [
            _OrderList(orders: goods, emptyMessage: 'You have no pending Product'),
            _OrderList(orders: services, emptyMessage: 'You did not any order.'),
          ],
        ),
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({required this.orders, required this.emptyMessage});

  final List<Order> orders;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return EmptyState(icon: Icons.receipt_long_outlined, message: emptyMessage);
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      itemCount: orders.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _OrderCard(order: orders[index]),
    );
  }
}

/// (statusText, color) for a given order — copied verbatim from the three
/// real pages a buyer would otherwise see this order on, depending on kind.
(String, Color) _statusDisplay(Order order) {
  final isGoods = order.kind == OrderKind.goods;
  switch (order.status) {
    case OrderStatus.placed:
      return (isGoods ? 'Please wait for accept order' : 'Order is pending', Colors.green.shade700);
    case OrderStatus.accepted:
      return (isGoods ? 'Please Wait for Received Product' : 'Please Wait for Delivery', Colors.green.shade700);
    case OrderStatus.completed:
      return (isGoods ? 'Delivery Success' : 'Received Success', Colors.green.shade700);
    case OrderStatus.cancelled:
      return ('The Order was cancel', Colors.redAccent);
  }
}

class _OrderCard extends ConsumerWidget {
  const _OrderCard({required this.order});

  final Order order;

  void _cancel(BuildContext context, WidgetRef ref, bool isGoods) {
    ref.read(ordersProvider.notifier).cancel(order.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isGoods ? 'Order canceled successfully' : 'Successfully Canceled')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final (statusText, statusColor) = _statusDisplay(order);
    final isGoods = order.kind == OrderKind.goods;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE7EBE9)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(order.imageUrl, width: 60, height: 60, fit: BoxFit.cover),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(
                      isGoods
                          ? '${order.quantity} × BDT ${order.price.toStringAsFixed(0)} ৳ = BDT ${order.totalPrice.toStringAsFixed(0)} ৳'
                          : 'BDT ${order.price.toStringAsFixed(0)} ৳',
                      style: const TextStyle(color: Colors.black54, fontSize: 12.5),
                    ),
                    const SizedBox(height: 2),
                    Text('Order Date: ${dateFormat.format(order.placedAt)}', style: const TextStyle(color: Colors.black38, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.w700, fontSize: 12.5)),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go(isGoods ? '/listing/${order.listingId}' : '/service/${order.listingId}'),
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: const Text('View'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), textStyle: const TextStyle(fontSize: 12.5)),
              ),
              if (order.status == OrderStatus.placed) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _cancel(context, ref, isGoods),
                  style: TextButton.styleFrom(foregroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                  child: const Text('Cancel'),
                ),
              ],
            ],
          ),
          if (order.status == OrderStatus.completed) ...[
            const SizedBox(height: 8),
            if (order.reviewRating != null)
              Row(
                children: [
                  ...List.generate(5, (i) {
                    final filled = i < order.reviewRating!.round();
                    return Icon(filled ? Icons.star_rounded : Icons.star_border_rounded, color: AppTheme.ratingStarColor, size: 18);
                  }),
                  const SizedBox(width: 6),
                  Text(order.reviewRating!.toStringAsFixed(1), style: const TextStyle(color: Colors.black54, fontSize: 12.5)),
                ],
              )
            else
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: () => showGiveReviewDialog(context, ref, order),
                  icon: const Icon(Icons.star_outline_rounded, size: 16),
                  label: const Text('Give Review'),
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), textStyle: const TextStyle(fontSize: 12.5)),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
