import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';

import '../domain/chat.dart';

/// A rejected chat call, already turned into words the buyer can read.
class ChatException implements Exception {
  const ChatException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// `/buyer/chats/*` on egoola-chat-service — this buyer's own inbox and
/// messaging, plus starting a new chat (`initiate`).
abstract class ChatRepository {
  Future<ChatCursorPage<Chat>> listChats({String? next});
  Future<int> unreadCount();

  /// Exactly one of `sellerId` or `listingId`/`gigId`/`orderId`, plus the
  /// chat's first message. Starts a new chat or reuses the existing one with
  /// that seller.
  Future<({Chat chat, ChatMessage message})> initiate({
    int? sellerId,
    int? listingId,
    int? gigId,
    int? orderId,
    required String body,
  });

  Future<ChatCursorPage<ChatMessage>> listMessages(String roomId, {String? next});
  Future<ChatMessage> sendMessage(String roomId, {required ChatMessageType type, String? body, ChatMessageFile? file});
  Future<ChatMessageFile> uploadAttachment(String roomId, {required String filename, required List<int> bytes, required String mimetype});
  Future<void> markSeen(String roomId);
  Future<Chat> archive(String roomId);
  Future<Chat> unarchive(String roomId);
}

class ApiChatRepository implements ChatRepository {
  ApiChatRepository(this._dio);

  final Dio _dio;

  /// egoola-chat-service is NestJS, not Django — its error body is
  /// `{statusCode, message, error}`, `message` a string or (a DTO
  /// validation failure) a string array.
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      final body = e.response?.data;
      if (body is Map) {
        final message = body['message'];
        if (message is String) throw ChatException(message);
        if (message is List && message.isNotEmpty) throw ChatException(message.first.toString());
      }
      throw const ChatException('Something went wrong. Please try again.');
    }
  }

  @override
  Future<ChatCursorPage<Chat>> listChats({String? next}) => _guard(() async {
    final r = await _dio.get<Map<String, dynamic>>('/buyer/chats', queryParameters: next != null ? {'before': next} : null);
    final data = r.data!;
    return ChatCursorPage(
      items: [for (final row in (data['items'] as List).cast<Map<String, dynamic>>()) Chat.fromJson(row)],
      next: data['next'] as String?,
    );
  });

  @override
  Future<int> unreadCount() => _guard(() async {
    final r = await _dio.get<Map<String, dynamic>>('/buyer/chats/unread-count');
    return r.data!['count'] as int;
  });

  @override
  Future<({Chat chat, ChatMessage message})> initiate({
    int? sellerId,
    int? listingId,
    int? gigId,
    int? orderId,
    required String body,
  }) => _guard(() async {
    final data = <String, dynamic>{'body': body};
    if (sellerId != null) data['sellerId'] = sellerId;
    if (listingId != null) data['listingId'] = listingId;
    if (gigId != null) data['gigId'] = gigId;
    if (orderId != null) data['orderId'] = orderId;
    final r = await _dio.post<Map<String, dynamic>>('/buyer/chats/initiate', data: data);
    final response = r.data!;
    return (
      chat: Chat.fromJson(response['chat'] as Map<String, dynamic>),
      message: ChatMessage.fromJson(response['message'] as Map<String, dynamic>),
    );
  });

  @override
  Future<ChatCursorPage<ChatMessage>> listMessages(String roomId, {String? next}) => _guard(() async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/buyer/chats/$roomId/messages',
      queryParameters: next != null ? {'before': next} : null,
    );
    final data = r.data!;
    return ChatCursorPage(
      items: [for (final row in (data['items'] as List).cast<Map<String, dynamic>>()) ChatMessage.fromJson(row)],
      next: data['next'] as String?,
    );
  });

  @override
  Future<ChatMessage> sendMessage(String roomId, {required ChatMessageType type, String? body, ChatMessageFile? file}) =>
      _guard(() async {
        final data = <String, dynamic>{'type': type};
        if (body != null) data['body'] = body;
        if (file != null) data['file'] = file.toJson();
        final r = await _dio.post<Map<String, dynamic>>('/buyer/chats/$roomId/messages', data: data);
        return ChatMessage.fromJson(r.data!);
      });

  @override
  Future<ChatMessageFile> uploadAttachment(
    String roomId, {
    required String filename,
    required List<int> bytes,
    required String mimetype,
  }) => _guard(() async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename, contentType: MediaType.parse(mimetype)),
    });
    final r = await _dio.post<Map<String, dynamic>>('/buyer/chats/$roomId/attachments', data: form);
    return ChatMessageFile.fromJson(r.data!);
  });

  @override
  Future<void> markSeen(String roomId) => _guard(() async {
    await _dio.patch<void>('/buyer/chats/$roomId/seen');
  });

  @override
  Future<Chat> archive(String roomId) => _guard(() async {
    final r = await _dio.patch<Map<String, dynamic>>('/buyer/chats/$roomId/archive');
    return Chat.fromJson(r.data!);
  });

  @override
  Future<Chat> unarchive(String roomId) => _guard(() async {
    final r = await _dio.patch<Map<String, dynamic>>('/buyer/chats/$roomId/unarchive');
    return Chat.fromJson(r.data!);
  });
}
