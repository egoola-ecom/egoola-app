import 'listing.dart';

/// Filters for the public products list. A record, so two equal queries
/// share one provider instance.
///
/// `country`/`state`/`city`/`thana` are the geography row **ids** the server
/// expects (`/public/geography/…`), not names — see `geography_repository.dart`.
typedef ProductQuery = ({
  String? categoryId,
  String? listingType,
  String search,
  String? sellerId,
  bool? inStock,
  num? priceMin,
  num? priceMax,
  int? country,
  int? state,
  int? city,
  int? thana,
  String ordering,
});

/// Builds a [ProductQuery], defaulting every filter this feature doesn't set
/// to "no filter" — so existing call sites only need to name the fields they
/// actually care about.
ProductQuery productQuery({
  String? categoryId,
  String? listingType,
  String search = '',
  String? sellerId,
  bool? inStock,
  num? priceMin,
  num? priceMax,
  int? country,
  int? state,
  int? city,
  int? thana,
  String ordering = 'newest',
}) => (
  categoryId: categoryId,
  listingType: listingType,
  search: search,
  sellerId: sellerId,
  inStock: inStock,
  priceMin: priceMin,
  priceMax: priceMax,
  country: country,
  state: state,
  city: city,
  thana: thana,
  ordering: ordering,
);

/// The listings loaded so far for one [ProductQuery], plus enough paging
/// info to know whether another page exists.
class PagedListings {
  const PagedListings({required this.items, required this.count, required this.page, required this.totalPages});

  final List<Listing> items;

  /// Total matches on the server (not just the pages loaded).
  final int count;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;

  PagedListings appended(PagedListings next) =>
      PagedListings(items: [...items, ...next.items], count: next.count, page: next.page, totalPages: next.totalPages);
}
