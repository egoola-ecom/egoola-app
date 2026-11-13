import 'listing.dart';

/// Filters for the public products list. A record, so two equal queries
/// share one provider instance.
typedef ProductQuery = ({String? categoryId, String? listingType, String search, String? sellerId});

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
