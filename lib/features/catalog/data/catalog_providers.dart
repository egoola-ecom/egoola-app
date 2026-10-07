import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/grand_category.dart';
import '../domain/listing.dart';
import '../domain/marketplace_mode.dart';
import '../domain/promo_banner.dart';
import '../domain/service_category.dart';
import 'catalog_repository.dart';
import 'mock_catalog_repository.dart';

/// Swap this single provider for an `ApiCatalogRepository(ref.watch(dioProvider))`
/// once the backend catalog endpoints exist — every screen below only ever
/// depends on [CatalogRepository], never on the mock directly.
final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return MockCatalogRepository();
});

/// Which marketplace the buyer is currently browsing (Products or Services).
///
/// There's no visible switch for this on the real site's mobile view (it's
/// desktop-only there) — on mobile, production moves the buyer between the
/// two marketplaces by which link they tap (a grand-category icon jumps
/// into Products; the Home tab always re-opens into Services). This
/// provider is what remembers which one is currently active.
class MarketplaceModeNotifier extends Notifier<MarketplaceMode> {
  @override
  MarketplaceMode build() => MarketplaceMode.services;

  void set(MarketplaceMode mode) => state = mode;
}

final marketplaceModeProvider = NotifierProvider<MarketplaceModeNotifier, MarketplaceMode>(
  MarketplaceModeNotifier.new,
);

ListingKind _kindOf(MarketplaceMode mode) =>
    mode == MarketplaceMode.services ? ListingKind.service : ListingKind.product;

final categoriesProvider = FutureProvider<List<ServiceCategory>>((ref) {
  final mode = ref.watch(marketplaceModeProvider);
  return ref.watch(catalogRepositoryProvider).fetchCategories(_kindOf(mode));
});

final grandCategoriesProvider = FutureProvider<List<GrandCategory>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchGrandCategories();
});

final bannersProvider = FutureProvider<List<PromoBanner>>((ref) {
  final mode = ref.watch(marketplaceModeProvider);
  return ref.watch(catalogRepositoryProvider).fetchBanners(_kindOf(mode));
});

/// The main feed for whichever marketplace is currently active — the
/// "{N} Services/Products Available" grid on Home.
final listingsProvider = FutureProvider<List<Listing>>((ref) {
  final mode = ref.watch(marketplaceModeProvider);
  return ref.watch(catalogRepositoryProvider).fetchListings(_kindOf(mode));
});

/// Home's "Top Seller" / "New Arrivals" strip — reuses [Listing.isFeatured]
/// within the active marketplace rather than a separate data source.
final topLeftListingsProvider = FutureProvider<List<Listing>>((ref) async {
  final listings = await ref.watch(listingsProvider.future);
  return listings.where((l) => l.isFeatured).toList();
});

/// Home's "Top Buyer" / "Globals" strip — reuses [Listing.isTrending].
final topRightListingsProvider = FutureProvider<List<Listing>>((ref) async {
  final listings = await ref.watch(listingsProvider.future);
  return listings.where((l) => l.isTrending).toList();
});

/// The left-column list for [CategoryNavigationScreen]: [categoryId]'s
/// fellow categories at its own level (siblings), derived synchronously from
/// the same static mock data [categoriesProvider] fetches, since it's just a
/// different slice of the same in-memory tree rather than a separate fetch.
final categorySiblingsProvider = Provider.family<List<ServiceCategory>, String>((ref, categoryId) {
  return MockCatalogRepository.siblingsOf(categoryId);
});

/// The right-column list for [CategoryNavigationScreen]: the subcategories
/// directly under [categoryId] — empty once a leaf category is reached.
final categoryChildrenProvider = Provider.family<List<ServiceCategory>, String>((ref, categoryId) {
  return MockCatalogRepository.childrenOf(categoryId);
});

final categoryListingsProvider = FutureProvider.family<List<Listing>, String>((ref, categoryId) {
  return ref.watch(catalogRepositoryProvider).fetchListingsByCategory(categoryId);
});

final searchResultsProvider = FutureProvider.family<List<Listing>, String>((ref, query) {
  return ref.watch(catalogRepositoryProvider).searchListings(query);
});

final listingByIdProvider = FutureProvider.family<Listing?, String>((ref, id) {
  return ref.watch(catalogRepositoryProvider).fetchListingById(id);
});

final districtsProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchDistricts();
});
