/// One message inside a single conversation (see [ChatThread]).
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.threadId,
    required this.text,
    required this.sentByMe,
    required this.sentAt,
  });

  final String id;
  final String threadId;
  final String text;
  final bool sentByMe;
  final DateTime sentAt;
}
