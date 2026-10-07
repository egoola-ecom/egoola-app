import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/catalog_providers.dart';
import '../data/mock_catalog_repository.dart';
import '../domain/listing.dart';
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
    final listingsAsync = ref.watch(categoryListingsProvider(categoryId));
    final itemLabel = MockCatalogRepository.kindOfCategory(categoryId) == ListingKind.service ? 'Services' : 'Products';

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 40,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const LocationFilterRow(),
          ListingFeed(listingsAsync: listingsAsync, itemLabel: itemLabel),
        ],
      ),
    );
  }
}
