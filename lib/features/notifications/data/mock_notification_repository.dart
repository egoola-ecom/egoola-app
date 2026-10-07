import '../domain/app_notification.dart';
import 'notification_repository.dart';

/// Seeds a handful of buyer-relevant notifications, copied from production's
/// real `App\Notifications\*` classes and their exact `msg` text
/// (`Send*NotifToBuyer` — see `description_phase_4.md`). Like chat, nothing
/// in this buyer-only, seller-less app could ever generate these on its own
/// (they all originate from a seller or admin action), so — same reasoning
/// as the Projects board and mock chat threads — they're seeded instead of
/// starting empty.
class MockNotificationRepository implements NotificationRepository {
  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'notif_1',
      title: 'AC Servicing & Repair',
      body: 'Seller is accept your order',
      imageUrl: 'https://picsum.photos/seed/egoola-ac/400/300',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    AppNotification(
      id: 'notif_2',
      title: 'Need a logo and brand card designed for a new shop',
      body: 'project is bid by the seller',
      imageUrl: 'https://picsum.photos/seed/egoola-logo/400/300',
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    ),
    AppNotification(
      id: 'notif_3',
      title: 'Need a 3-bedroom flat deep cleaned before move-in',
      body: 'seller is accept the project',
      imageUrl: 'https://picsum.photos/seed/egoola-cleaning/400/300',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
    AppNotification(
      id: 'notif_4',
      title: 'Logo & Brand Card Design',
      body: 'the project is completed, please check and pay the payment.',
      imageUrl: 'https://picsum.photos/seed/egoola-logo/400/300',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
    ),
    AppNotification(
      id: 'notif_5',
      title: 'Home Deep Cleaning',
      body: 'Seller is cancel your order, please choose another service',
      imageUrl: 'https://picsum.photos/seed/egoola-cleaning/400/300',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    AppNotification(
      id: 'notif_6',
      title: 'Your Account',
      body: 'Your account is approved now you can add service.',
      imageUrl: 'https://i.pravatar.cc/150?img=68',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      isRead: true,
    ),
  ];

  @override
  List<AppNotification> get notifications {
    final sorted = [..._notifications]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  @override
  void markRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
  }

  @override
  void markAllRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
  }
}
