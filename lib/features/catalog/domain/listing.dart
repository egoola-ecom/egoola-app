/// Whether a [Listing] belongs to the Services marketplace or the Products
/// marketplace — mirrors production's two separate marketplaces.
enum ListingKind { service, product }

/// A single service or product listing (a "gig" or an item for sale).
///
/// Pure data model (no Flutter imports) — the same shape a future
/// `/api/v1/listings/` response would be decoded into.
class Listing {
  const Listing({
    required this.id,
    required this.title,
    required this.sellerName,
    required this.sellerAvatarUrl,
    required this.imageUrl,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.kind,
    this.sellerId,
    this.categoryId,
    this.subCategoryName,
    this.priceUnit,
    this.isFeatured = false,
    this.isTrending = false,
    this.description = 'No additional description provided by the seller.',
    this.district = 'Dhaka',
    this.thana = 'N/A',
    this.postedLabel = '3 years ago',
    this.galleryImageUrls = const [],
  });

  final String id;
  final String title;
  final String sellerName;

  /// Opens the seller's public page; `null` when unknown.
  final String? sellerId;
  final String sellerAvatarUrl;
  final String imageUrl;
  final double price;
  final double rating;
  final int reviewCount;
  final ListingKind kind;
  final String? categoryId;
  final String? subCategoryName;
  final String? priceUnit;
  final bool isFeatured;
  final bool isTrending;
  final String description;
  final String district;
  final String thana;
  final String postedLabel;

  /// Extra photos shown below the main image on the detail screen.
  final List<String> galleryImageUrls;

  String get formattedPrice =>
      priceUnit == null ? 'BDT ${price.toStringAsFixed(0)} ৳' : 'BDT ${price.toStringAsFixed(0)} ৳ / $priceUnit';
}
