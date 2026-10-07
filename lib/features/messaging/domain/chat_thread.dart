/// One conversation in the buyer's Message tab — a summary row, not the
/// full message history (see [ChatMessage] for that).
class ChatThread {
  const ChatThread({
    required this.id,
    required this.participantName,
    required this.participantAvatarUrl,
    required this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = 0,
  });

  final String id;
  final String participantName;
  final String participantAvatarUrl;
  final String lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;

  ChatThread copyWith({String? lastMessage, DateTime? lastMessageAt, int? unreadCount}) => ChatThread(
        id: id,
        participantName: participantName,
        participantAvatarUrl: participantAvatarUrl,
        lastMessage: lastMessage ?? this.lastMessage,
        lastMessageAt: lastMessageAt ?? this.lastMessageAt,
        unreadCount: unreadCount ?? this.unreadCount,
      );
}
