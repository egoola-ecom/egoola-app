DateTime _date(Object? v) => DateTime.tryParse('$v')?.toLocal() ?? DateTime.now();

/// A seller's or admin's reply to a [Review] — depth-1 only; `parent` is
/// reserved for a future reply-to-a-reply and is always null today.
class ReviewReply {
  const ReviewReply({
    required this.id,
    required this.content,
    required this.creatorType,
    required this.creatorName,
  });

  final int id;
  final String content;

  /// Who replied: `"admin"` or `"seller"`.
  final String creatorType;
  final String? creatorName;

  static ReviewReply fromJson(Map<String, dynamic> json) => ReviewReply(
        id: json['id'] as int,
        content: json['content'] as String? ?? '',
        creatorType: json['creator_type'] as String? ?? '',
        creatorName: json['creator_name'] as String?,
      );
}

/// One buyer review, always tied to the (order, listing) pair it was left
/// on. There is no `rating` — ratings are a separate, not-yet-built feature.
class Review {
  const Review({
    required this.id,
    required this.orderId,
    required this.listingId,
    required this.listingTitle,
    required this.reviewerName,
    required this.content,
    required this.createdAt,
    required this.replies,
  });

  final int id;
  final int orderId;
  final String listingId;
  final String listingTitle;
  final String reviewerName;
  final String content;
  final DateTime createdAt;
  final List<ReviewReply> replies;

  static Review fromJson(Map<String, dynamic> json) => Review(
        id: json['id'] as int,
        orderId: json['order'] as int,
        listingId: '${json['listing']}',
        listingTitle: json['listing_title'] as String? ?? '',
        reviewerName: json['reviewer_name'] as String? ?? '',
        content: json['content'] as String? ?? '',
        createdAt: _date(json['created_at']),
        replies: [
          for (final r in (json['replies'] as List? ?? const []))
            ReviewReply.fromJson(r as Map<String, dynamic>),
        ],
      );
}

/// One cursor page of the public listing-reviews list, newest first.
class ReviewPage {
  const ReviewPage({required this.items, required this.next});

  final List<Review> items;

  /// The server's own `next` link (an opaque cursor URL); `null` at the end.
  final String? next;

  bool get hasMore => next != null;

  ReviewPage appended(ReviewPage more) => ReviewPage(items: [...items, ...more.items], next: more.next);
}
