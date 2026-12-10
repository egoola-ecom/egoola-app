import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mime/mime.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;
import 'package:url_launcher/url_launcher.dart';

import '../../../core/storage/secure_storage_service.dart';
import '../../../core/theme/app_theme.dart';
import '../data/chat_providers.dart';
import '../data/chat_socket.dart';
import '../domain/chat.dart';

/// A single open conversation — the mobile-friendly, single-column half of
/// production's two-pane `message.blade.php` (sidebar list + chat pane side
/// by side on desktop). History loads over REST (`chatMessagesProvider`,
/// which also marks the room seen on open); new messages arrive live over a
/// socket.io connection to egoola-chat-service.
class ConversationScreen extends ConsumerStatefulWidget {
  const ConversationScreen({super.key, required this.roomId, this.otherName});

  final String roomId;
  final String? otherName;

  @override
  ConsumerState<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends ConsumerState<ConversationScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  socket_io.Socket? _socket;
  bool _sending = false;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _connectSocket();
  }

  Future<void> _connectSocket() async {
    final socket = await connectChatSocket(ref.read(secureStorageProvider));
    if (!mounted) {
      socket.disconnect();
      return;
    }
    _socket = socket;
    socket.onConnect((_) => socket.emit('room:join', {'roomId': widget.roomId}));
    socket.on('chat:message', (data) {
      if (!mounted) return;
      final message = ChatMessage.fromJson((data as Map).cast<String, dynamic>());
      if (message.roomId != widget.roomId) return;
      ref.read(chatMessagesProvider(widget.roomId).notifier).append(message);
      if (message.senderType != 'buyer') {
        ref.read(chatRepositoryProvider).markSeen(widget.roomId);
      }
    });
  }

  @override
  void dispose() {
    _socket?.emit('room:leave', {'roomId': widget.roomId});
    _socket?.dispose();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final socket = _socket;
      if (socket != null && socket.connected) {
        socket.emit('chat:message', {'roomId': widget.roomId, 'type': 'text', 'body': text});
      } else {
        await ref.read(chatMessagesProvider(widget.roomId).notifier).send(text);
      }
      _controller.clear();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Couldn't send that message.")));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  // Same per-kind caps as egoola-chat-service's UploadService — checked
  // client-side only to fail fast with a clear message; the service itself
  // is still the real enforcement.
  int _maxBytesFor(String mimetype) {
    if (mimetype.startsWith('image/')) return 2 * 1024 * 1024;
    if (mimetype.startsWith('video/')) return 10 * 1024 * 1024;
    return 30 * 1024 * 1024;
  }

  Future<void> _pickAndSendAttachment() async {
    if (_sending || _uploading) return;
    final files = await FilePicker.pickFiles();
    final picked = files.isEmpty ? null : files.first;
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    final mimetype = lookupMimeType(picked.name) ?? 'application/octet-stream';
    final maxBytes = _maxBytesFor(mimetype);
    if (bytes.length > maxBytes) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${picked.name}: must be ${maxBytes ~/ (1024 * 1024)} MB or smaller.')));
      }
      return;
    }

    setState(() => _uploading = true);
    try {
      final uploaded = await ref
          .read(chatRepositoryProvider)
          .uploadAttachment(widget.roomId, filename: picked.name, bytes: bytes, mimetype: mimetype);
      final type = chatMessageTypeForMime(uploaded.mimetype);
      final socket = _socket;
      if (socket != null && socket.connected) {
        socket.emit('chat:message', {'roomId': widget.roomId, 'type': type, 'file': uploaded.toJson()});
      } else {
        final message = await ref.read(chatRepositoryProvider).sendMessage(widget.roomId, type: type, file: uploaded);
        ref.read(chatMessagesProvider(widget.roomId).notifier).append(message);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Couldn't send that file.")));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(chatMessagesProvider(widget.roomId));

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 16, 12),
            child: Row(
              children: [
                IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_rounded)),
                if (widget.otherName case final name?) ...[
                  CircleAvatar(radius: 18, child: Text(name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?')),
                  const SizedBox(width: 10),
                  Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: messagesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => const Center(child: Text("Couldn't load this conversation.")),
              data: (state) => ListView.builder(
                controller: _scroll,
                reverse: true,
                padding: const EdgeInsets.all(16),
                itemCount: state.messages.length + (state.olderCursor != null ? 1 : 0),
                itemBuilder: (context, index) {
                  final reversedIndex = state.messages.length - 1 - index;
                  if (reversedIndex < 0) {
                    return Center(
                      child: TextButton(
                        onPressed: () => ref.read(chatMessagesProvider(widget.roomId).notifier).loadOlder(),
                        child: const Text('Load older messages'),
                      ),
                    );
                  }
                  return _MessageBubble(message: state.messages[reversedIndex]);
                },
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                IconButton(
                  onPressed: _uploading ? null : _pickAndSendAttachment,
                  icon: _uploading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.attach_file_rounded),
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(hintText: 'Type a message'),
                    textInputAction: TextInputAction.send,
                    enabled: !_sending,
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _sending ? null : _send,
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
    // In this buyer app, only this buyer ever sends a `buyer`-typed message
    // in a room they're in — no other buyer is ever present to confuse it.
    final sentByMe = message.senderType == 'buyer';
    final alignment = sentByMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bubbleColor = sentByMe ? AppTheme.primaryGreen : const Color(0xFFF2F3F2);
    final textColor = sentByMe ? Colors.white : Colors.black87;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: bubbleColor, borderRadius: BorderRadius.circular(14)),
            child: switch ((message.type, message.file)) {
              ('text', _) => Text(message.body ?? '', style: TextStyle(color: textColor)),
              ('image', final file?) => ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  file.url,
                  fit: BoxFit.cover,
                  height: 180,
                  width: double.infinity,
                  loadingBuilder: (context, child, progress) => progress == null
                      ? child
                      : const SizedBox(height: 180, child: Center(child: CircularProgressIndicator())),
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 180,
                    child: Center(child: Icon(Icons.broken_image_outlined)),
                  ),
                ),
              ),
              (_, final file?) => InkWell(
                onTap: () => launchUrl(Uri.parse(file.url), mode: LaunchMode.externalApplication),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.attach_file_rounded, size: 16, color: textColor),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        message.type,
                        style: TextStyle(color: textColor, decoration: TextDecoration.underline),
                      ),
                    ),
                  ],
                ),
              ),
              _ => const SizedBox.shrink(),
            },
          ),
          const SizedBox(height: 4),
          Text(DateFormat('MMM d / h:mm a').format(message.createdAt), style: const TextStyle(color: Colors.black38, fontSize: 11)),
        ],
      ),
    );
  }
}
