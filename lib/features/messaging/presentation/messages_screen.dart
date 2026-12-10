import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../data/chat_providers.dart';
import '../domain/chat.dart';

/// The Message tab — production's own mobile bottom-nav "Message" button
/// links straight to `chatHold.blade.php` ("Chat History") once signed in,
/// not to the two-pane `message.blade.php` desktop inbox, so that page's
/// heading and empty-state copy (`Chat History` / `Your have no chat
/// history`) are what a buyer actually sees here — the richer per-row
/// content below (avatar, last message, timestamp) is copied from
/// `message.blade.php`'s own sidebar instead, since `chatHold`'s version of
/// that same row has its timestamp/preview commented out in production,
/// which reads as leftover dead markup rather than a deliberate design to
/// reproduce. See `description_phase_4.md`.
class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inbox = ref.watch(chatInboxProvider);

    return Scaffold(
      body: SafeArea(
        child: inbox.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text("Couldn't load your messages. Pull down to try again.", textAlign: TextAlign.center),
            ),
          ),
          data: (state) => RefreshIndicator(
            onRefresh: () => ref.refresh(chatInboxProvider.future),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      state.chats.isEmpty ? 'Your have no chat history' : 'Chat History',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                Expanded(
                  child: state.chats.isEmpty
                      ? ListView(children: const [SizedBox(height: 1)]) // keeps RefreshIndicator pullable when empty
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          itemCount: state.chats.length + (state.hasMore ? 1 : 0),
                          separatorBuilder: (context, index) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            if (index == state.chats.length) {
                              ref.read(chatInboxProvider.notifier).loadMore();
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }
                            return _ChatRow(chat: state.chats[index]);
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatRow extends StatelessWidget {
  const _ChatRow({required this.chat});

  final Chat chat;

  @override
  Widget build(BuildContext context) {
    final preview = chat.lastMessagePreview ?? '';
    return ListTile(
      onTap: () => context.push('/messages/${chat.roomId}', extra: chat.sellerName),
      leading: CircleAvatar(
        radius: 24,
        child: Text(chat.sellerName.trim().isNotEmpty ? chat.sellerName.trim()[0].toUpperCase() : '?'),
      ),
      title: Text(chat.sellerName, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        preview.length > 30 ? '${preview.substring(0, 30)}...' : (preview.isEmpty ? 'No messages yet' : preview),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: chat.lastActivity == null
          ? null
          : Text(DateFormat('MMM d').format(chat.lastActivity!), style: const TextStyle(color: Colors.black38, fontSize: 11)),
    );
  }
}
