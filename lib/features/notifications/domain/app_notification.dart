/// One row in the buyer's Notifications screen — modeled on production's
/// `DatabaseNotification` rows (`notifications.blade.php`): a thumbnail (the
/// related listing's image, or the other person's avatar — production has
/// no generic per-type icon system), a bold title fragment, a plain-English
/// message fragment, and a read/unread flag.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.imageUrl,
    required this.createdAt,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final String imageUrl;
  final DateTime createdAt;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        imageUrl: imageUrl,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
      );
}
