import '../domain/app_notification.dart';

/// Contract for anything that can supply the buyer's notifications.
///
/// Synchronous and locally mutable, same reasoning as `ChatRepository`:
/// Phase 0's `Future`-returning stub guessed at network-style loading, which
/// doesn't match how this app's other local, buyer-owned state ended up
/// shaped (cart, favourites, orders, chat).
abstract class NotificationRepository {
  List<AppNotification> get notifications;

  void markRead(String id);

  void markAllRead();
}
