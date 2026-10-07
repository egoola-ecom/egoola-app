import '../domain/chat_message.dart';
import '../domain/chat_thread.dart';

/// Contract for anything that can supply the buyer's conversations.
///
/// Synchronous and locally mutable, same reasoning as `CartRepository`: this
/// is in-memory mock state a buyer's own actions update directly, not
/// something fetched over a network. Phase 0 modeled this as an async
/// `Future`-returning stub, guessing it'd need network-style loading states —
/// that guess didn't match how every other buyer-local feature in this app
/// (cart, favourites, orders, projects) actually ended up shaped.
abstract class ChatRepository {
  List<ChatThread> get threads;

  List<ChatMessage> messagesFor(String threadId);

  /// Appends a buyer-sent message to a thread and bumps that thread to the
  /// top of [threads] — mirrors production's `MessageController::store`
  /// touching the chat's `updated_at` so it resorts to the top of "Recent".
  void sendMessage(String threadId, String text);

  /// Marks every message in a thread as read — mirrors production's
  /// `MessageController::index` flipping the other participant's messages
  /// to seen as soon as the buyer opens the conversation.
  void markThreadRead(String threadId);
}
