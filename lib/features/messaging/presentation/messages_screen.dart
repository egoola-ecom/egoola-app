import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../data/chat_providers.dart';
import '../domain/chat_thread.dart';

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
    final threads = ref.watch(chatThreadsProvider);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              threads.isEmpty ? 'Your have no chat history' : 'Chat History',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          Expanded(
            child: threads.isEmpty
                ? const SizedBox.shrink()
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: threads.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) => _ThreadRow(thread: threads[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ThreadRow extends StatelessWidget {
  const _ThreadRow({required this.thread});

  final ChatThread thread;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => context.push('/messages/${thread.id}'),
      leading: CircleAvatar(radius: 24, backgroundImage: NetworkImage(thread.participantAvatarUrl)),
      title: Text(thread.participantName, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        thread.lastMessage.length > 30 ? '${thread.lastMessage.substring(0, 30)}...' : thread.lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(DateFormat('MMM d').format(thread.lastMessageAt), style: const TextStyle(color: Colors.black38, fontSize: 11)),
          if (thread.unreadCount > 0) ...[
            const SizedBox(height: 6),
            CircleAvatar(
              radius: 9,
              backgroundColor: Colors.redAccent,
              child: Text('${thread.unreadCount}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
          ],
        ],
      ),
    );
  }
}
