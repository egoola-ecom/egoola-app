import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../data/order_providers.dart';
import '../domain/order.dart';
import 'widgets/order_status_chip.dart';
import 'widgets/pay_now_dialog.dart';

/// "My Orders" from the server: All / Products / Services tabs, newest first,
/// loaded page by page. A row opens the order's detail.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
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
            tabs: [Tab(text: 'All'), Tab(text: 'Products'), Tab(text: 'Services')],
          ),
        ),
        body: const TabBarView(
          children: [_OrderTab(tab: 'all'), _OrderTab(tab: 'product'), _OrderTab(tab: 'service')],
        ),
      ),
    );
  }
}

class _OrderTab extends ConsumerWidget {
  const _OrderTab({required this.tab});

  final String tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(orderFeedProvider(tab));
    return async.when(
      data: (list) {
        if (list.orders.isEmpty) {
          return const EmptyState(icon: Icons.receipt_long_outlined, message: "You haven't placed an order yet.");
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(orderFeedProvider(tab)),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            itemCount: list.orders.length + (list.hasMore ? 1 : 0),
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == list.orders.length) {
                return Center(
                  child: TextButton(
                    onPressed: () => ref.read(orderFeedProvider(tab).notifier).loadMore(),
                    child: const Text('Load more'),
                  ),
                );
              }
              return _OrderCard(order: list.orders[index]);
            },
          ),
        );
      },
      loading: () => ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonBox(width: double.infinity, height: 96, borderRadius: 12),
          SizedBox(height: 12),
          SkeletonBox(width: double.infinity, height: 96, borderRadius: 12),
        ],
      ),
      error: (e, s) => Center(
        child: TextButton(
          onPressed: () => ref.invalidate(orderFeedProvider(tab)),
          child: const Text('Could not load your orders. Tap to retry.'),
        ),
      ),
    );
  }
}

class _OrderCard extends ConsumerWidget {
  const _OrderCard({required this.order});

  final OrderSummary order;

  Future<void> _payNow(BuildContext context, WidgetRef ref) async {
    final paid = await showPayNowDialog(context, order.id);
    if (paid == true) ref.invalidate(orderFeedProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placed = order.createdAt == null ? '' : ' · placed ${DateFormat('dd/MM/yyyy').format(order.createdAt!)}';
    final avatar = order.seller?.avatarUrl ?? '';

    return InkWell(
      onTap: () => context.push('/orders/${order.id}'),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE7EBE9)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipOval(
                  child: avatar.isEmpty
                      ? Container(width: 36, height: 36, color: const Color(0xFFF2F4F3), child: const Icon(Icons.storefront_outlined, size: 18))
                      : AppNetworkImage(url: avatar, width: 36, height: 36),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.seller?.name ?? 'Egoola', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('Order #${order.id}$placed', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                    ],
                  ),
                ),
                StatusChip.order(order.status),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text('To pay: BDT ${order.payable.toStringAsFixed(0)} ৳', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                ),
                const Text('Payment ', style: TextStyle(color: Colors.black54, fontSize: 12)),
                StatusChip.payment(order.paymentStatus),
              ],
            ),
            if (order.canPayNow) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(onPressed: () => _payNow(context, ref), child: const Text('Pay now')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
