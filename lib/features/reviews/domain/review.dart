/// One buyer review left on a listing after a completed order — matches
/// production's requirement that a review always ties back to a specific
/// completed Billing/ServiceOrder row, not a freeform "review any product"
/// entry point.
class Review {
  const Review({
    required this.id,
    required this.orderId,
    required this.listingId,
    required this.reviewerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String orderId;
  final String listingId;
  final String reviewerName;
  final double rating;
  final String comment;
  final DateTime createdAt;
}
