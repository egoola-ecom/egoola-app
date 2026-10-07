import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../data/chat_providers.dart';
import '../domain/chat_message.dart';
import '../domain/chat_thread.dart';

/// A single open conversation — the mobile-friendly, single-column half of
/// production's two-pane `message.blade.php` (sidebar list + chat pane side
/// by side on desktop). Opening it marks the thread read, mirroring
/// `MessageController::index` flipping the other participant's messages to
/// seen as soon as the buyer opens the chat.
class ConversationScreen extends ConsumerStatefulWidget {
  const ConversationScreen({super.key, required this.threadId});

  final String threadId;

  @override
  ConsumerState<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends ConsumerState<ConversationScreen> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatThreadsProvider.notifier).markRead(widget.threadId);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    ref.read(chatMessagesProvider(widget.threadId).notifier).send(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatMessagesProvider(widget.threadId));
    ChatThread? thread;
    for (final candidate in ref.watch(chatThreadsProvider)) {
      if (candidate.id == widget.threadId) {
        thread = candidate;
        break;
      }
    }

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 16, 12),
            child: Row(
              children: [
                IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_rounded)),
                if (thread != null) ...[
                  CircleAvatar(radius: 18, backgroundImage: NetworkImage(thread.participantAvatarUrl)),
                  const SizedBox(width: 10),
                  Text(thread.participantName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) => _MessageBubble(message: messages[messages.length - 1 - index]),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Attachments aren\'t available yet')),
                  ),
                  icon: const Icon(Icons.attach_file_rounded),
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(hintText: 'Type a message'),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _send,
                  child: const Text('Send', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final alignment = message.sentByMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bubbleColor = message.sentByMe ? AppTheme.primaryGreen : const Color(0xFFF2F3F2);
    final textColor = message.sentByMe ? Colors.white : Colors.black87;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: bubbleColor, borderRadius: BorderRadius.circular(14)),
            child: Text(message.text, style: TextStyle(color: textColor)),
          ),
          const SizedBox(height: 4),
          Text(DateFormat('MMM d / h:mm a').format(message.sentAt), style: const TextStyle(color: Colors.black38, fontSize: 11)),
        ],
      ),
    );
  }
}
