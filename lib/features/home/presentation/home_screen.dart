import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/data/catalog_providers.dart';
import '../../catalog/domain/marketplace_mode.dart';
import '../../catalog/presentation/widgets/listing_feed.dart';
import '../../catalog/presentation/widgets/location_filter_row.dart';
import 'widgets/app_footer.dart';
import 'widgets/categories_section.dart';
import 'widgets/grand_category_icons_row.dart';
import 'widgets/promo_banner_section.dart';
import 'widgets/search_bar_section.dart';
import 'widgets/top_lists_section.dart';

/// Home — rebuilt to follow the real production mobile page section for
/// section: location filters, promo banner, the 5 grand-category icons,
/// search bar, category grid, Top Seller/Buyer (or New Arrivals/Globals),
/// then the main listings feed and the footer. Every section pulls its data
/// through a Riverpod provider backed by `MockCatalogRepository` for now
/// (see `features/catalog/data`), so wiring up the real API later only
/// means swapping that one provider.
///
/// Always forces [MarketplaceMode.services] on entry: production's root
/// route (`ShobsebaController@service`) unconditionally sets
/// `session(['service' => ...])` on every single visit to `/`, regardless of
/// what the buyer was browsing before — Home never shows Products content.
/// Products live on their own screen now ([ProductSectionScreen]), reached
/// through the grand-category icon row below.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(marketplaceModeProvider.notifier).set(MarketplaceMode.services));
  }

  @override
  Widget build(BuildContext context) {
    const query = (categoryId: null, search: '', sellerId: null);
    final feedAsync = ref.watch(gigFeedProvider(query));
    final feed = feedAsync.value;
    const itemLabel = 'Services';

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const LocationFilterRow(),
          const PromoBannerSection(),
          const GrandCategoryIconsRow(),
          const SearchBarSection(),
          const CategoriesSection(),
          const SizedBox(height: 16),
          const TopListsSection(),
          const SizedBox(height: 8),
          ListingFeed(
            listingsAsync: feedAsync.whenData((f) => f.items),
            itemLabel: itemLabel,
            totalCount: feed?.count,
            onLoadMore: feed != null && feed.hasMore ? ref.read(gigFeedProvider(query).notifier).loadMore : null,
          ),
          const SizedBox(height: 16),
          const AppFooter(),
        ],
      ),
    );
  }
}
