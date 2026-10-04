/// A single service/product listing (a "gig") shown on the landing page.
///
/// Pure data model (no Flutter imports) — the same shape a future
/// `/api/v1/listings/` response would be decoded into.
class Listing {
  const Listing({
    required this.id,
    required this.title,
    required this.sellerName,
    required this.imageUrl,
    required this.price,
    required this.rating,
    required this.reviewCount,
    this.isFeatured = false,
    this.isTrending = false,
  });

  final String id;
  final String title;
  final String sellerName;
  final String imageUrl;
  final double price;
  final double rating;
  final int reviewCount;
  final bool isFeatured;
  final bool isTrending;

  String get formattedPrice => '৳${price.toStringAsFixed(0)}';
}
