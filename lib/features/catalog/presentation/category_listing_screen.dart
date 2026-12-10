import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/catalog_providers.dart';
import 'widgets/catalog_filter_sheet.dart';
import 'widgets/listing_feed.dart';
import 'widgets/location_filter_row.dart';

/// Shows every listing inside one category — reached by tapping a category
/// tile on Home. Matches production's category page content exactly: it has
/// no title/heading of its own, just the same location filters and listing
/// feed shape as Home, filtered down to this one category. Production relies
/// on the browser's own back button to leave this page, which the app has no
/// equivalent of, so — unlike production — this screen adds a back button to
/// stay navigable.
///
/// Also carries the full price/stock/geo [CatalogFilters] + 5-way
/// server-side ordering, matching egoola-web's `BrowseScreen`.
class CategoryListingScreen extends ConsumerStatefulWidget {
  const CategoryListingScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  ConsumerState<CategoryListingScreen> createState() => _CategoryListingScreenState();
}

class _CategoryListingScreenState extends ConsumerState<CategoryListingScreen> {
  CatalogFilters _filters = CatalogFilters.empty;

  @override
  Widget build(BuildContext context) {
    final isProduct = ref.watch(categoryRepositoryProvider).cached(widget.categoryId)?.type != 'service';
    final AsyncValue<PagedListings> feedAsync;
    final VoidCallback loadMore;
    if (isProduct) {
      final query = productQuery(
        categoryId: widget.categoryId,
        inStock: _filters.inStock,
        priceMin: _filters.priceMin,
        priceMax: _filters.priceMax,
        country: _filters.country,
        state: _filters.state,
        city: _filters.city,
        thana: _filters.thana,
        ordering: _filters.ordering,
      );
      feedAsync = ref.watch(productFeedProvider(query));
      loadMore = ref.read(productFeedProvider(query).notifier).loadMore;
    } else {
      final query = gigQuery(
        categoryId: widget.categoryId,
        priceType: _filters.priceType,
        deliveryDaysMax: _filters.deliveryDaysMax,
        urgent: _filters.urgent,
        priceMin: _filters.priceMin,
        priceMax: _filters.priceMax,
        country: _filters.country,
        state: _filters.state,
        city: _filters.city,
        thana: _filters.thana,
        ordering: _filters.ordering,
      );
      feedAsync = ref.watch(gigFeedProvider(query));
      loadMore = ref.read(gigFeedProvider(query).notifier).loadMore;
    }
    final feed = feedAsync.value;
    final itemLabel = isProduct ? 'Products' : 'Services';

    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const LocationFilterRow(),
          CatalogFilterBar(
            isProduct: isProduct,
            values: _filters,
            onChanged: (next) => setState(() => _filters = next),
          ),
          ListingFeed(
            listingsAsync: feedAsync.whenData((f) => f.items),
            itemLabel: itemLabel,
            totalCount: feed?.count,
            onLoadMore: feed != null && feed.hasMore ? loadMore : null,
            showSortDropdown: false,
          ),
        ],
      ),
    );
  }
}
