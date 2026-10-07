import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/chat_message.dart';
import '../domain/chat_thread.dart';
import 'chat_repository.dart';
import 'mock_chat_repository.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) => MockChatRepository());

/// The buyer's conversations, most-recent-first — same synchronous,
/// locally-mutated shape as `cartItemsProvider`/`ordersProvider`.
class ChatThreadsNotifier extends Notifier<List<ChatThread>> {
  late final ChatRepository _repository;

  @override
  List<ChatThread> build() {
    _repository = ref.watch(chatRepositoryProvider);
    return _repository.threads;
  }

  void refresh() => state = _repository.threads;

  void markRead(String threadId) {
    _repository.markThreadRead(threadId);
    state = _repository.threads;
  }
}

final chatThreadsProvider = NotifierProvider<ChatThreadsNotifier, List<ChatThread>>(ChatThreadsNotifier.new);

/// Drives the bottom nav's Message badge — production's own mobile nav shows
/// a plain unread count span next to the message icon once signed in.
final unreadMessageCountProvider = Provider<int>((ref) {
  return ref.watch(chatThreadsProvider).fold<int>(0, (sum, thread) => sum + thread.unreadCount);
});

/// One conversation's messages, keyed by thread id.
class ChatMessagesNotifier extends Notifier<List<ChatMessage>> {
  ChatMessagesNotifier(this.threadId);

  final String threadId;
  late final ChatRepository _repository;

  @override
  List<ChatMessage> build() {
    _repository = ref.watch(chatRepositoryProvider);
    return _repository.messagesFor(threadId);
  }

  void send(String text) {
    _repository.sendMessage(threadId, text);
    state = _repository.messagesFor(threadId);
    ref.read(chatThreadsProvider.notifier).refresh();
  }
}

final chatMessagesProvider = NotifierProvider.family<ChatMessagesNotifier, List<ChatMessage>, String>(ChatMessagesNotifier.new);
