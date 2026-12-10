import 'listing.dart';
import 'product_detail.dart';

/// Filters for the public gigs list.
///
/// `country`/`state`/`city`/`thana` are geography row **ids**, not names —
/// see `geography_repository.dart`.
typedef GigQuery = ({
  String? categoryId,
  String search,
  String? sellerId,
  String? priceType,
  int? deliveryDaysMax,
  bool? urgent,
  num? priceMin,
  num? priceMax,
  int? country,
  int? state,
  int? city,
  int? thana,
  String ordering,
});

/// Builds a [GigQuery], defaulting every filter this feature doesn't set to
/// "no filter" — so existing call sites only need to name the fields they
/// actually care about.
GigQuery gigQuery({
  String? categoryId,
  String search = '',
  String? sellerId,
  String? priceType,
  int? deliveryDaysMax,
  bool? urgent,
  num? priceMin,
  num? priceMax,
  int? country,
  int? state,
  int? city,
  int? thana,
  String ordering = 'newest',
}) => (
  categoryId: categoryId,
  search: search,
  sellerId: sellerId,
  priceType: priceType,
  deliveryDaysMax: deliveryDaysMax,
  urgent: urgent,
  priceMin: priceMin,
  priceMax: priceMax,
  country: country,
  state: state,
  city: city,
  thana: thana,
  ordering: ordering,
);

/// One priced package of a gig: a rate for one unit (`hourly`, `daily`,
/// `weekly`, `monthly`, `fixed`).
class GigPackage {
  const GigPackage({
    required this.id,
    required this.priceType,
    required this.price,
    required this.discountedPrice,
    required this.isDiscountActive,
    this.description,
  });

  final String id;
  final String priceType;
  final double price;
  final double discountedPrice;
  final bool isDiscountActive;
  final String? description;
}

/// Short unit label for a `price_type` ("hour", "day"…); `null` for `fixed`.
String? priceUnitLabel(String? priceType) => switch (priceType) {
      'hourly' => 'hour',
      'daily' => 'day',
      'weekly' => 'week',
      'monthly' => 'month',
      _ => null,
    };

/// "3 hours", "1 job" — a gig's length in its price unit. `fixed` is one job
/// whatever the count.
String durationText(int count, String? priceType) {
  final unit = switch (priceType) {
    'hourly' => 'hour',
    'daily' => 'day',
    'weekly' => 'week',
    'monthly' => 'month',
    'fixed' => 'job',
    _ => 'unit',
  };
  return '$count $unit${count == 1 ? '' : 's'}';
}

/// Full public detail of one gig (`GET /public/catalog/gigs/{id}/`).
class GigDetail {
  const GigDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryName,
    required this.seller,
    required this.imageUrls,
    required this.packages,
    this.categoryId,
    this.packageIncludes,
    this.availableFrom,
    this.availableTo,
    this.deliveryDays,
    this.urgent,
    this.city,
    this.thana,
    this.state,
  });

  final String id;
  final String title;
  final String description;
  final String? categoryId;
  final String categoryName;
  final String? packageIncludes;
  final String? availableFrom;
  final String? availableTo;
  final int? deliveryDays;
  final bool? urgent;
  final String? city;
  final String? thana;
  final String? state;
  final ProductSeller seller;
  final List<String> imageUrls;
  final List<GigPackage> packages;

  /// The cheapest package — what lists show as "from ৳X / unit".
  GigPackage? get lowestPackage {
    if (packages.isEmpty) return null;
    return packages.reduce((a, b) => a.discountedPrice <= b.discountedPrice ? a : b);
  }

  Listing toListing() {
    final low = lowestPackage;
    return Listing(
      id: id,
      title: title,
      sellerName: seller.name,
      sellerId: seller.id,
      sellerAvatarUrl: seller.avatarUrl,
      imageUrl: imageUrls.isEmpty ? '' : imageUrls.first,
      price: low?.discountedPrice ?? 0,
      rating: 0,
      reviewCount: 0,
      kind: ListingKind.service,
      categoryId: categoryId,
      subCategoryName: categoryName,
      priceUnit: priceUnitLabel(low?.priceType),
      description: description,
    );
  }
}
