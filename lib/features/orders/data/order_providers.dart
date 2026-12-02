import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/order.dart';
import 'order_repository.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) => ApiOrderRepository(ref.watch(dioProvider)));

/// Active payment methods, fetched once and kept for the session.
final paymentGatewaysProvider = FutureProvider<List<PaymentGateway>>((ref) {
  return ref.watch(orderRepositoryProvider).fetchGateways();
});

/// One order, fetched fresh each time its screen opens.
final orderDetailProvider = FutureProvider.autoDispose.family<OrderDetail, int>((ref, id) {
  return ref.watch(orderRepositoryProvider).fetchOrder(id);
});

/// Orders loaded so far for one tab, page by page.
class OrderList {
  const OrderList({required this.orders, required this.count, required this.page, required this.totalPages});

  final List<OrderSummary> orders;
  final int count;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;
}

/// The order list for one tab (`all`, `product` or `service`). Dropped when
/// the screen closes, so it is fresh on return.
class OrderFeedNotifier extends AsyncNotifier<OrderList> {
  OrderFeedNotifier(this.tab);

  final String tab;
  bool _loadingMore = false;

  String? get _type => tab == 'all' ? null : tab;

  @override
  Future<OrderList> build() async {
    if (!ref.watch(isLoggedInProvider)) return const OrderList(orders: [], count: 0, page: 1, totalPages: 1);
    final page = await ref.watch(orderRepositoryProvider).fetchOrders(type: _type, page: 1);
    return OrderList(orders: page.results, count: page.count, page: page.page, totalPages: page.totalPages);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await ref.read(orderRepositoryProvider).fetchOrders(type: _type, page: current.page + 1);
      state = AsyncData(
        OrderList(orders: [...current.orders, ...next.results], count: next.count, page: next.page, totalPages: next.totalPages),
      );
    } catch (_) {
      // Keep what is shown; the buyer can tap "Load more" again.
    } finally {
      _loadingMore = false;
    }
  }
}

final orderFeedProvider = AsyncNotifierProvider.autoDispose.family<OrderFeedNotifier, OrderList, String>(
  OrderFeedNotifier.new,
);
