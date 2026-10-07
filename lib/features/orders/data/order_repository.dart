import '../domain/order.dart';

/// Contract for anything that can hold the buyer's order history.
abstract class OrderRepository {
  List<Order> get orders;

  void addOrder(Order order);

  /// Cancels an order the buyer placed — the only status transition this
  /// buyer-only app can ever trigger itself (see [OrderStatus]'s doc
  /// comment). Matches production's own buyer cancel actions
  /// (`UserProductController::userCancelOrder`,
  /// `UserServiceController::cancel`): no confirmation step, takes effect
  /// immediately.
  void cancel(String orderId);

  /// Records a review's star rating against the order it was left on, so
  /// the "Give Review" button can be replaced with the rating once given.
  void addReview(String orderId, double rating);
}
