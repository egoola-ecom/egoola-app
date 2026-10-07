import '../domain/order.dart';
import 'order_repository.dart';

/// Checkout/Hire are what actually populate a buyer's own order history, so
/// this starts near-empty — except for two seeded `completed` orders (one
/// goods, one service), the same way the Projects board seeds a couple of
/// other buyers' posts: without them, Phase 5's "Give Review" button would
/// have no reachable order to attach to, since nothing else in this
/// buyer-only app can ever move an order into `completed` itself. See
/// `description_phase_5.md`.
class MockOrderRepository implements OrderRepository {
  final List<Order> _orders = [
    Order(
      id: 'order_seed_1',
      kind: OrderKind.goods,
      listingId: 'p1',
      title: 'Used Laptop — Core i5, 8GB RAM, Good Condition',
      imageUrl: 'https://picsum.photos/seed/egoola-laptop/400/300',
      price: 28000,
      quantity: 1,
      status: OrderStatus.completed,
      placedAt: DateTime.now().subtract(const Duration(days: 14)),
    ),
    Order(
      id: 'order_seed_2',
      kind: OrderKind.service,
      listingId: 's6',
      title: 'Home AC Installation & Servicing',
      imageUrl: 'https://picsum.photos/seed/egoola-ac/400/300',
      price: 1500,
      quantity: 1,
      status: OrderStatus.completed,
      placedAt: DateTime.now().subtract(const Duration(days: 7)),
    ),
  ];

  @override
  List<Order> get orders => List.unmodifiable(_orders.reversed);

  @override
  void addOrder(Order order) => _orders.add(order);

  @override
  void cancel(String orderId) {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index == -1) return;
    _orders[index] = _orders[index].copyWith(status: OrderStatus.cancelled);
  }

  @override
  void addReview(String orderId, double rating) {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index == -1) return;
    _orders[index] = _orders[index].copyWith(reviewRating: rating);
  }
}
