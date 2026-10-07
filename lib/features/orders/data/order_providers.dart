import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reviews/data/review_providers.dart';
import '../../reviews/domain/review.dart';
import '../domain/order.dart';
import 'mock_order_repository.dart';
import 'order_repository.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) => MockOrderRepository());

/// The buyer's orders, newest first — a plain synchronous list for the same
/// reason `cartItemsProvider` is: it's local state being mutated directly by
/// checkout/hire, not fetched over a network.
class OrdersNotifier extends Notifier<List<Order>> {
  late final OrderRepository _repository;

  @override
  List<Order> build() {
    _repository = ref.watch(orderRepositoryProvider);
    return _repository.orders;
  }

  void add(Order order) {
    _repository.addOrder(order);
    state = _repository.orders;
  }

  void cancel(String orderId) {
    _repository.cancel(orderId);
    state = _repository.orders;
  }

  /// Stores the review itself (via [reviewsProvider]) and records its rating
  /// on the order so the "Give Review" button is replaced by the rating.
  void submitReview({
    required Order order,
    required double rating,
    required String comment,
    required String reviewerName,
  }) {
    ref.read(reviewsProvider.notifier).add(Review(
          id: 'review_${DateTime.now().microsecondsSinceEpoch}',
          orderId: order.id,
          listingId: order.listingId,
          reviewerName: reviewerName,
          rating: rating,
          comment: comment,
          createdAt: DateTime.now(),
        ));
    _repository.addReview(order.id, rating);
    state = _repository.orders;
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<Order>>(OrdersNotifier.new);
