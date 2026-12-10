import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/catalog_providers.dart';
import 'widgets/catalog_filter_sheet.dart';
import 'widgets/listing_feed.dart';
import '../../home/presentation/widgets/categories_section.dart';
import '../../home/presentation/widgets/grand_category_icons_row.dart';

/// One of the 5 Products sub-sections (Used Mall, Village Product, Retail
/// Shop, Wholesale Shop, Brand Wall) — production renders all 5 from the
/// same shared `frontEnd.index.blade.php` template (`ShobsebaController@index`
/// switches on the `$url` segment), so this is one shared screen too,
/// reused across all 5 routes rather than 5 near-identical screens.
///
/// This is a real, separate page in production, not Home re-rendering in
/// place — `GET /` always forces Services mode server-side
/// (`ShobsebaController@service` unconditionally sets `session('service')`
/// on every visit), so switching Home's own content when a Products tile
/// was tapped (an earlier-phase shortcut) didn't match. Entering this
/// screen puts [marketplaceModeProvider] into Products mode (see
/// `GrandCategoryIconsRow`'s onTap), which is also what flips the bottom
/// nav's 4th icon from "Post" to "Cart".
///
/// Known simplification: production's 5 sub-sections each have their own
/// distinct product catalog; this app's mock data models Products as one
/// flat catalog (`ListingKind.product`), so all 5 sections currently show
/// the same category grid and listings. See `description_phase_3.md`.
///
/// Unlike production (which relies on the browser's own back button), this
/// screen is reached by a push with no other way back, so it gets a real
/// `AppBar` with a back button — see `CategoryListingScreen` for the same
/// fix applied to the category page.
class ProductSectionScreen extends ConsumerStatefulWidget {
  const ProductSectionScreen({super.key, required this.sectionId, required this.title});

  final String sectionId;
  final String title;

  @override
  ConsumerState<ProductSectionScreen> createState() => _ProductSectionScreenState();
}

class _ProductSectionScreenState extends ConsumerState<ProductSectionScreen> {
  CatalogFilters _filters = CatalogFilters.empty;

  @override
  Widget build(BuildContext context) {
    // [sectionId] is the section's `listing_type` value (used, village, retail, wholesale, brand).
    final query = productQuery(
      listingType: widget.sectionId,
      inStock: _filters.inStock,
      priceMin: _filters.priceMin,
      priceMax: _filters.priceMax,
      country: _filters.country,
      state: _filters.state,
      city: _filters.city,
      thana: _filters.thana,
      ordering: _filters.ordering,
    );
    final feedAsync = ref.watch(productFeedProvider(query));
    final feed = feedAsync.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const GrandCategoryIconsRow(),
          const CategoriesSection(),
          const SizedBox(height: 8),
          CatalogFilterBar(
            isProduct: true,
            values: _filters,
            onChanged: (next) => setState(() => _filters = next),
          ),
          ListingFeed(
            listingsAsync: feedAsync.whenData((f) => f.items),
            itemLabel: 'Products',
            totalCount: feed?.count,
            onLoadMore: feed != null && feed.hasMore ? ref.read(productFeedProvider(query).notifier).loadMore : null,
            showSortDropdown: false,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
