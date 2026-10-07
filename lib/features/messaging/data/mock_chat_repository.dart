import '../domain/chat_message.dart';
import '../domain/chat_thread.dart';
import 'chat_repository.dart';

/// Seeds a couple of conversations with a seller so the Message tab and
/// conversation screen aren't permanently empty — unlike Cart/Favourites/
/// Orders, nothing in this buyer-only app can ever start a chat on its own
/// (production's own "message a seller" entry point,
/// `ServiceController::chat`, turns out to just redirect back to the
/// listing page rather than open a real chat), so there's no buyer action
/// that could populate this feature the way Checkout populates Orders.
class MockChatRepository implements ChatRepository {
  final List<ChatThread> _threads = [
    ChatThread(
      id: 'thread_1',
      participantName: 'CoolFix BD',
      participantAvatarUrl: 'https://i.pravatar.cc/150?img=22',
      lastMessage: 'Sure, I can come by tomorrow afternoon.',
      lastMessageAt: DateTime.now().subtract(const Duration(minutes: 20)),
      unreadCount: 1,
    ),
    ChatThread(
      id: 'thread_2',
      participantName: 'Rafiul Karim',
      participantAvatarUrl: 'https://i.pravatar.cc/150?img=14',
      lastMessage: 'Thanks, the logo files look great!',
      lastMessageAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
    ),
  ];

  final Map<String, List<ChatMessage>> _messages = {
    'thread_1': [
      ChatMessage(
        id: 'msg_1_1',
        threadId: 'thread_1',
        text: 'Hi, is your AC servicing available this week?',
        sentByMe: true,
        sentAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      ChatMessage(
        id: 'msg_1_2',
        threadId: 'thread_1',
        text: 'Yes, I have slots open from Wednesday onward.',
        sentByMe: false,
        sentAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 40)),
      ),
      ChatMessage(
        id: 'msg_1_3',
        threadId: 'thread_1',
        text: 'Sure, I can come by tomorrow afternoon.',
        sentByMe: false,
        sentAt: DateTime.now().subtract(const Duration(minutes: 20)),
      ),
    ],
    'thread_2': [
      ChatMessage(
        id: 'msg_2_1',
        threadId: 'thread_2',
        text: 'Here are the first logo concepts, let me know what you think.',
        sentByMe: false,
        sentAt: DateTime.now().subtract(const Duration(days: 1, hours: 5)),
      ),
      ChatMessage(
        id: 'msg_2_2',
        threadId: 'thread_2',
        text: 'Thanks, the logo files look great!',
        sentByMe: true,
        sentAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      ),
    ],
  };

  @override
  List<ChatThread> get threads {
    final sorted = [..._threads]..sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
    return List.unmodifiable(sorted);
  }

  @override
  List<ChatMessage> messagesFor(String threadId) => List.unmodifiable(_messages[threadId] ?? const []);

  @override
  void sendMessage(String threadId, String text) {
    final index = _threads.indexWhere((thread) => thread.id == threadId);
    if (index == -1) return;
    final now = DateTime.now();
    (_messages[threadId] ??= []).add(ChatMessage(
      id: 'msg_${now.microsecondsSinceEpoch}',
      threadId: threadId,
      text: text,
      sentByMe: true,
      sentAt: now,
    ));
    _threads[index] = _threads[index].copyWith(lastMessage: text, lastMessageAt: now);
  }

  @override
  void markThreadRead(String threadId) {
    final index = _threads.indexWhere((thread) => thread.id == threadId);
    if (index == -1 || _threads[index].unreadCount == 0) return;
    _threads[index] = _threads[index].copyWith(unreadCount: 0);
  }
}
