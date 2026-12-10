/// egoola-chat-service's own shapes (NestJS + MongoDB) — a separate service
/// from egoola-server. `buyer`/`seller` only for v1; see the chat service's
/// own README for the full contract.
library;

class ChatContext {
  const ChatContext({this.listingId, this.gigId, this.orderId});

  factory ChatContext.fromJson(Map<String, dynamic> json) => ChatContext(
    listingId: json['listingId'] as int?,
    gigId: json['gigId'] as int?,
    orderId: json['orderId'] as int?,
  );

  final int? listingId;
  final int? gigId;
  final int? orderId;
}

/// `active` (default), `archived` (hidden from one side's inbox, un-hidden
/// by a new message), `blocked` (reserved — nothing sets it yet).
typedef ChatStatus = String;

class Chat {
  const Chat({
    required this.roomId,
    required this.buyerId,
    required this.sellerId,
    required this.buyerName,
    required this.sellerName,
    required this.context,
    required this.lastMessagePreview,
    required this.lastActivity,
    required this.status,
  });

  factory Chat.fromJson(Map<String, dynamic> json) => Chat(
    roomId: json['roomId'] as String,
    buyerId: json['buyerId'] as int,
    sellerId: json['sellerId'] as int,
    buyerName: json['buyerName'] as String,
    sellerName: json['sellerName'] as String,
    context: ChatContext.fromJson((json['context'] as Map?)?.cast<String, dynamic>() ?? const {}),
    lastMessagePreview: json['lastMessagePreview'] as String?,
    lastActivity: json['lastActivity'] != null ? DateTime.parse(json['lastActivity'] as String) : null,
    status: json['status'] as String,
  );

  final String roomId;
  final int buyerId;
  final int sellerId;
  final String buyerName;
  final String sellerName;
  final ChatContext context;
  final String? lastMessagePreview;
  final DateTime? lastActivity;
  final ChatStatus status;
}

class ChatMessageFile {
  const ChatMessageFile({required this.url, required this.mimetype, required this.size});

  factory ChatMessageFile.fromJson(Map<String, dynamic> json) =>
      ChatMessageFile(url: json['url'] as String, mimetype: json['mimetype'] as String, size: json['size'] as int);

  Map<String, dynamic> toJson() => {'url': url, 'mimetype': mimetype, 'size': size};

  final String url;
  final String mimetype;
  final int size;
}

/// `text`, `image`, `file`, `voice` or `video`.
typedef ChatMessageType = String;

/// Classifies an uploaded file's mimetype into one of the non-text message
/// types — same split as egoola-chat-service's own size caps
/// (image/video/other); nothing here records voice notes, so anything that
/// isn't image/video is sent as a plain "file".
String chatMessageTypeForMime(String mimetype) {
  if (mimetype.startsWith('image/')) return 'image';
  if (mimetype.startsWith('video/')) return 'video';
  return 'file';
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.roomId,
    required this.senderType,
    required this.senderId,
    required this.type,
    required this.body,
    required this.file,
    required this.seenByUserIds,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['_id'] as String,
    roomId: json['roomId'] as String,
    senderType: json['senderType'] as String,
    senderId: json['senderId'] as int,
    type: json['type'] as String,
    body: json['body'] as String?,
    file: json['file'] != null ? ChatMessageFile.fromJson((json['file'] as Map).cast<String, dynamic>()) : null,
    seenByUserIds: [for (final row in (json['seenBy'] as List? ?? const [])) (row as Map)['userId'] as int],
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  final String id;
  final String roomId;

  /// `buyer` or `seller` — always derived server-side from the sender's own
  /// token, never trusted from a client payload.
  final String senderType;
  final int senderId;
  final ChatMessageType type;
  final String? body;
  final ChatMessageFile? file;
  final List<int> seenByUserIds;
  final DateTime createdAt;
}

/// egoola-chat-service's own cursor shape: `{items, next}`, where `next` is
/// a message/chat id to send back as `?before=`, not a URL.
class ChatCursorPage<T> {
  const ChatCursorPage({required this.items, required this.next});
  final List<T> items;
  final String? next;
}
