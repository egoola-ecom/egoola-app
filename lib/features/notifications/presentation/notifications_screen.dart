import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../data/notification_providers.dart';
import '../domain/app_notification.dart';

/// "All Notifications" — reached from the top bar's bell icon, matching
/// production's own bell (`route('notification.index')`): a plain unread
/// count badge, no dropdown preview on mobile. Row content (thumbnail, bold
/// title fragment + message, relative timestamp, unread indicator) and the
/// "Mark as all read" action are copied from `notifications.blade.php`
/// verbatim — production has no "nothing here" copy for this screen at all,
/// so the empty state below is authored in-house to match this app's
/// existing "Woops ...!" tone (Cart, Favourites) rather than invented from
/// nothing. See `description_phase_4.md`.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text('All Notifications'),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(notificationsProvider.notifier).markAllRead();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All mark as read')),
              );
            },
            child: const Text('Mark as all read', style: TextStyle(decoration: TextDecoration.underline)),
          ),
        ],
      ),
      body: notifications.isEmpty
          ? const EmptyState(icon: Icons.notifications_none_rounded, message: 'Woops ...!\nNo Notifications Found.')
          : ListView.separated(
              itemCount: notifications.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) => _NotificationRow(notification: notifications[index]),
            ),
    );
  }
}

class _NotificationRow extends ConsumerWidget {
  const _NotificationRow({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      onTap: () => ref.read(notificationsProvider.notifier).markRead(notification.id),
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(notification.imageUrl, width: 48, height: 48, fit: BoxFit.cover),
          ),
          if (!notification.isRead)
            const Positioned(
              right: -2,
              top: -2,
              child: CircleAvatar(radius: 5, backgroundColor: AppTheme.primaryGreen),
            ),
        ],
      ),
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: notification.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            TextSpan(text: ', ${notification.body}'),
          ],
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(_timeAgo(notification.createdAt), style: const TextStyle(color: Colors.black45, fontSize: 11.5)),
    );
  }
}

String _timeAgo(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
  if (diff.inHours < 24) return '${diff.inHours} hours ago';
  return '${diff.inDays} days ago';
}
