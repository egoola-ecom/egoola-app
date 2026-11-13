import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/catalog_providers.dart';
import '../domain/paged_listings.dart';
import 'widgets/listing_feed.dart';
import 'widgets/location_filter_row.dart';

/// Shows every listing inside one category — reached by tapping a category
/// tile on Home. Matches production's category page content exactly: it has
/// no title/heading of its own, just the same location filters and listing
/// feed shape as Home, filtered down to this one category. Production relies
/// on the browser's own back button to leave this page, which the app has no
/// equivalent of, so — unlike production — this screen adds a back button to
/// stay navigable.
class CategoryListingScreen extends ConsumerWidget {
  const CategoryListingScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isProduct = ref.watch(categoryRepositoryProvider).cached(categoryId)?.type != 'service';
    final AsyncValue<PagedListings> feedAsync;
    final VoidCallback loadMore;
    if (isProduct) {
      final query = (categoryId: categoryId, listingType: null, search: '', sellerId: null);
      feedAsync = ref.watch(productFeedProvider(query));
      loadMore = ref.read(productFeedProvider(query).notifier).loadMore;
    } else {
      final query = (categoryId: categoryId, search: '', sellerId: null);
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
          ListingFeed(
            listingsAsync: feedAsync.whenData((f) => f.items),
            itemLabel: itemLabel,
            totalCount: feed?.count,
            onLoadMore: feed != null && feed.hasMore ? loadMore : null,
          ),
        ],
      ),
    );
  }
}
