import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/presentation/require_sign_in.dart';
import '../data/chat_providers.dart';
import '../data/chat_repository.dart';

/// "Message seller" entry point for a gig/product/job-bid/seller screen.
/// Gates on sign-in exactly like every other buyer-only action
/// (`requireSignIn`), then a small bottom sheet collects the chat's first
/// message before handing off to `ChatRepository.initiate()` and opening
/// the resulting (new or reused) room — there is no other way to start a
/// chat from the UI, so every caller goes through this one place.
Future<void> showMessageSellerSheet(
  BuildContext context,
  WidgetRef ref, {
  int? sellerId,
  int? listingId,
  int? gigId,
  int? orderId,
  String? sellerName,
}) async {
  if (!requireSignIn(context, ref)) return;
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => _MessageSellerSheet(
      sellerId: sellerId,
      listingId: listingId,
      gigId: gigId,
      orderId: orderId,
      sellerName: sellerName,
    ),
  );
}

class _MessageSellerSheet extends ConsumerStatefulWidget {
  const _MessageSellerSheet({this.sellerId, this.listingId, this.gigId, this.orderId, this.sellerName});

  final int? sellerId;
  final int? listingId;
  final int? gigId;
  final int? orderId;
  final String? sellerName;

  @override
  ConsumerState<_MessageSellerSheet> createState() => _MessageSellerSheetState();
}

class _MessageSellerSheetState extends ConsumerState<_MessageSellerSheet> {
  final _controller = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _controller.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final result = await ref.read(chatRepositoryProvider).initiate(
            sellerId: widget.sellerId,
            listingId: widget.listingId,
            gigId: widget.gigId,
            orderId: widget.orderId,
            body: body,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      context.push('/messages/${result.chat.roomId}', extra: widget.sellerName);
    } on ChatException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _sending = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = "Couldn't send your message. Please try again.";
        _sending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.sellerName != null ? 'Message ${widget.sellerName}' : 'Message seller',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 3,
            maxLines: 5,
            enabled: !_sending,
            decoration: const InputDecoration(hintText: 'Write your message…', border: OutlineInputBorder()),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: _sending ? null : _send,
              child: Text(_sending ? 'Sending…' : 'Send'),
            ),
          ),
        ],
      ),
    );
  }
}
