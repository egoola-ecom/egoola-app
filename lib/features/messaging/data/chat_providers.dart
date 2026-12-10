import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/chat.dart';
import 'chat_repository.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) => ApiChatRepository(ref.watch(chatDioProvider)));

/// Chats loaded so far for the inbox, page by page.
class ChatInboxState {
  const ChatInboxState({required this.chats, required this.next});
  final List<Chat> chats;
  final String? next;
  bool get hasMore => next != null;
}

/// The buyer's conversations, most-recent-first. Dropped when the screen
/// closes, same reasoning as `OrderFeedNotifier` — fresh on return.
class ChatInboxNotifier extends AsyncNotifier<ChatInboxState> {
  bool _loadingMore = false;

  @override
  Future<ChatInboxState> build() async {
    if (!ref.watch(isLoggedInProvider)) return const ChatInboxState(chats: [], next: null);
    final page = await ref.watch(chatRepositoryProvider).listChats();
    return ChatInboxState(chats: page.items, next: page.next);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final page = await ref.read(chatRepositoryProvider).listChats(next: current.next);
      state = AsyncData(ChatInboxState(chats: [...current.chats, ...page.items], next: page.next));
    } catch (_) {
      // Keep what is shown; the buyer can tap "Load more" again.
    } finally {
      _loadingMore = false;
    }
  }
}

final chatInboxProvider = AsyncNotifierProvider.autoDispose<ChatInboxNotifier, ChatInboxState>(ChatInboxNotifier.new);

final _unreadMessageCountAsyncProvider = FutureProvider.autoDispose<int>((ref) async {
  if (!ref.watch(isLoggedInProvider)) return 0;
  return ref.watch(chatRepositoryProvider).unreadCount();
});

/// Drives the bottom nav's Message badge. `0` while the count is loading or
/// failed to load — same "never block the shell on this" choice as every
/// other badge in `_TopBar`.
final unreadMessageCountProvider = Provider.autoDispose<int>((ref) => ref.watch(_unreadMessageCountAsyncProvider).value ?? 0);

/// Messages loaded so far for one room, oldest first (reversed from the
/// server's newest-first pages) plus the cursor for "load older".
class ChatMessagesState {
  const ChatMessagesState({required this.messages, required this.olderCursor});
  final List<ChatMessage> messages;
  final String? olderCursor;
}

class ChatMessagesNotifier extends AsyncNotifier<ChatMessagesState> {
  ChatMessagesNotifier(this.roomId);

  final String roomId;
  bool _loadingOlder = false;

  // A socket push can arrive (and call append()) while the initial REST
  // load below is still in flight, when `state.value` is still null —
  // buffered here instead of being silently dropped, then merged in once
  // the history load resolves.
  final List<ChatMessage> _pendingLive = [];

  @override
  Future<ChatMessagesState> build() async {
    final page = await ref.watch(chatRepositoryProvider).listMessages(roomId);
    unawaited(ref.read(chatRepositoryProvider).markSeen(roomId));
    final messages = page.items.reversed.toList();
    if (_pendingLive.isNotEmpty) {
      final existingIds = messages.map((m) => m.id).toSet();
      for (final pending in _pendingLive) {
        if (existingIds.add(pending.id)) messages.add(pending);
      }
      _pendingLive.clear();
    }
    return ChatMessagesState(messages: messages, olderCursor: page.next);
  }

  Future<void> loadOlder() async {
    final current = state.value;
    if (current == null || current.olderCursor == null || _loadingOlder) return;
    _loadingOlder = true;
    try {
      final page = await ref.read(chatRepositoryProvider).listMessages(roomId, next: current.olderCursor);
      state = AsyncData(
        ChatMessagesState(messages: [...page.items.reversed, ...current.messages], olderCursor: page.next),
      );
    } catch (_) {
      // Keep what is shown; the buyer can tap "Load older" again.
    } finally {
      _loadingOlder = false;
    }
  }

  /// Appends a message already created elsewhere (a socket push, or this
  /// buyer's own send) — never re-fetches, so an optimistic send or a live
  /// push shows up immediately.
  void append(ChatMessage message) {
    final current = state.value;
    if (current == null) {
      // build() hasn't resolved yet — stash it so build() can merge it in
      // instead of this message being lost.
      if (!_pendingLive.any((m) => m.id == message.id)) _pendingLive.add(message);
      return;
    }
    if (current.messages.any((m) => m.id == message.id)) return;
    state = AsyncData(ChatMessagesState(messages: [...current.messages, message], olderCursor: current.olderCursor));
  }

  Future<void> send(String text) async {
    final message = await ref.read(chatRepositoryProvider).sendMessage(roomId, type: 'text', body: text);
    append(message);
    ref.invalidate(chatInboxProvider);
  }
}

final chatMessagesProvider = AsyncNotifierProvider.autoDispose.family<ChatMessagesNotifier, ChatMessagesState, String>(
  ChatMessagesNotifier.new,
);
