import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_notification.dart';
import 'mock_notification_repository.dart';
import 'notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) => MockNotificationRepository());

class NotificationsNotifier extends Notifier<List<AppNotification>> {
  late final NotificationRepository _repository;

  @override
  List<AppNotification> build() {
    _repository = ref.watch(notificationRepositoryProvider);
    return _repository.notifications;
  }

  void markRead(String id) {
    _repository.markRead(id);
    state = _repository.notifications;
  }

  void markAllRead() {
    _repository.markAllRead();
    state = _repository.notifications;
  }
}

final notificationsProvider = NotifierProvider<NotificationsNotifier, List<AppNotification>>(NotificationsNotifier.new);

/// Drives the top bar's bell badge — hidden at 0, raw count otherwise,
/// matching production's own `Auth::user()->unreadNotifications->count()`.
final unreadNotificationCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).where((n) => !n.isRead).length;
});
