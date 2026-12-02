import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/review_providers.dart';
import '../../domain/review.dart';

/// A listing's public reviews (+ replies), shown at the bottom of its
/// product/service detail page. Shared by both so the layout and the
/// "Seller replied" / "Admin replied" tagging stay identical.
class ReviewsSection extends ConsumerWidget {
  const ReviewsSection({super.key, required this.listingId});

  final String listingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(listingReviewsProvider(listingId));

    return Container(
      color: const Color(0xFFF6F8F7),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Reviews', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          async.when(
            data: (page) => page.items.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text('No Reviews Found', style: TextStyle(color: Colors.black45)),
                    ),
                  )
                : Column(
                    children: [
                      for (final review in page.items) ...[_ReviewRow(review: review), const Divider(height: 24)],
                      if (page.hasMore)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: () => ref.read(listingReviewsProvider(listingId).notifier).loadMore(),
                            child: const Text('Load more reviews'),
                          ),
                        ),
                    ],
                  ),
            loading: () => const Center(
              child: Padding(padding: EdgeInsets.symmetric(vertical: 16), child: CircularProgressIndicator()),
            ),
            error: (e, s) => const Text('Could not load reviews.', style: TextStyle(color: Colors.black45)),
          ),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(review.reviewerName, style: const TextStyle(fontWeight: FontWeight.w700))),
            Text(
              DateFormat('MMM d, yyyy').format(review.createdAt),
              style: const TextStyle(color: Colors.black45, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(review.content, style: const TextStyle(height: 1.4)),
        for (final reply in review.replies) _ReplyRow(reply: reply),
      ],
    );
  }
}

class _ReplyRow extends StatelessWidget {
  const _ReplyRow({required this.reply});

  final ReviewReply reply;

  @override
  Widget build(BuildContext context) {
    final label = reply.creatorType == 'admin' ? 'Admin replied' : 'Seller replied';
    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE7EBE9)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Color(0xFF1BAE5C))),
            const SizedBox(height: 4),
            Text(reply.content, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
