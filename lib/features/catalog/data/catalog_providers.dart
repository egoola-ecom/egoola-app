import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/grand_category.dart';
import '../domain/listing.dart';
import '../domain/gig_detail.dart';
import '../domain/paged_listings.dart';
export '../domain/gig_detail.dart' show GigQuery, gigQuery;
export '../domain/paged_listings.dart' show ProductQuery, productQuery, PagedListings;
export 'geography_repository.dart' show GeoPlace;
import '../domain/product_detail.dart';
import '../domain/marketplace_mode.dart';
import '../domain/promo_banner.dart';
import '../domain/service_category.dart';
import '../../../core/network/dio_client.dart';
import 'catalog_repository.dart';
import 'banner_repository.dart';
import 'category_repository.dart';
import 'geography_repository.dart';
import 'gig_repository.dart';
import 'product_repository.dart';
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

final marketplaceModeProvider = NotifierProvider<MarketplaceModeNotifier, MarketplaceMode>(MarketplaceModeNotifier.new);

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return ApiCategoryRepository(ref.watch(dioProvider));
});

String _typeOf(MarketplaceMode mode) => mode == MarketplaceMode.services ? 'service' : 'product';

/// Top-level categories of the active marketplace.
final categoriesProvider = FutureProvider<List<ServiceCategory>>((ref) {
  final mode = ref.watch(marketplaceModeProvider);
  return ref.watch(categoryRepositoryProvider).fetchRoots(_typeOf(mode));
});

final grandCategoriesProvider = FutureProvider<List<GrandCategory>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchGrandCategories();
});

final bannerRepositoryProvider = Provider<BannerRepository>((ref) {
  return ApiBannerRepository(ref.watch(dioProvider));
});

/// Live hero banners for Home's carousel (same for both marketplaces).
final bannersProvider = FutureProvider<List<PromoBanner>>((ref) {
  return ref.watch(bannerRepositoryProvider).fetchHeroBanners();
});

/// The main feed for whichever marketplace is currently active — the
/// "{N} Services/Products Available" grid on Home (first page only).
final listingsProvider = FutureProvider<List<Listing>>((ref) async {
  final mode = ref.watch(marketplaceModeProvider);
  if (mode == MarketplaceMode.services) {
    return (await ref.watch(gigFeedProvider(gigQuery()).future)).items;
  }
  return (await ref.watch(productFeedProvider(productQuery()).future)).items;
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
/// fellow categories at its own level — its parent's children, or the
/// top-level list of its type when it has no parent.
final categorySiblingsProvider = FutureProvider.family<List<ServiceCategory>, String>((ref, categoryId) async {
  final repo = ref.watch(categoryRepositoryProvider);
  final category = repo.cached(categoryId);
  if (category == null) return const [];
  final parentId = category.parentId;
  return parentId == null ? repo.fetchRoots(category.type) : repo.fetchChildren(parentId);
});

/// The right-column list for [CategoryNavigationScreen]: the subcategories
/// directly under [categoryId] — empty once a leaf category is reached.
final categoryChildrenProvider = FutureProvider.family<List<ServiceCategory>, String>((ref, categoryId) {
  return ref.watch(categoryRepositoryProvider).fetchChildren(categoryId);
});

/// A listing by id, whichever kind it is — products and gigs share one id
/// space, so try the product endpoint first, then the gig one.
final listingByIdProvider = FutureProvider.family<Listing?, String>((ref, id) async {
  final product = await ref.watch(productRepositoryProvider).fetchDetail(id);
  if (product != null) return product.toListing(product.discountedPrice);
  return (await ref.watch(gigRepositoryProvider).fetchDetail(id))?.toListing();
});

final geographyRepositoryProvider = Provider<GeographyRepository>((ref) {
  return ApiGeographyRepository(ref.watch(dioProvider));
});

final districtPlacesProvider = FutureProvider<List<GeoPlace>>((ref) {
  return ref.watch(geographyRepositoryProvider).fetchDistricts();
});

/// District names (cities of Bangladesh) for every district dropdown.
final districtsProvider = FutureProvider<List<String>>((ref) async {
  final places = await ref.watch(districtPlacesProvider.future);
  return [for (final p in places) p.name];
});

/// Thanas under the district with id [districtId] — empty when it has none.
final thanaPlacesProvider = FutureProvider.family<List<GeoPlace>, int>((ref, districtId) {
  return ref.watch(geographyRepositoryProvider).fetchThanas(districtId);
});

/// Thana names under the district called [districtName] — empty when the
/// district has none (normal, not an error).
final thanasProvider = FutureProvider.family<List<String>, String>((ref, districtName) async {
  final places = await ref.watch(districtPlacesProvider.future);
  final matches = places.where((p) => p.name == districtName);
  if (matches.isEmpty) return const [];
  final thanas = await ref.watch(thanaPlacesProvider(matches.first.id).future);
  return [for (final t in thanas) t.name];
});

/// Every country — the top of the full Country→State→City→Thana cascade used
/// by the catalog filter sheet and the address form (unlike [districtsProvider],
/// which stays Bangladesh-only for Home's quick location filter).
final countriesProvider = FutureProvider<List<GeoPlace>>((ref) {
  return ref.watch(geographyRepositoryProvider).fetchCountries();
});

/// States/divisions under the country with id [countryId].
final statesProvider = FutureProvider.family<List<GeoPlace>, int>((ref, countryId) {
  return ref.watch(geographyRepositoryProvider).fetchStates(countryId);
});

/// Cities under the state with id [stateId].
final citiesOfStateProvider = FutureProvider.family<List<GeoPlace>, int>((ref, stateId) {
  return ref.watch(geographyRepositoryProvider).fetchCitiesOf(stateId);
});



final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ApiProductRepository(ref.watch(dioProvider));
});

/// Pages of the public products list for one [ProductQuery]; [loadMore]
/// appends the next page.
class ProductFeedNotifier extends AsyncNotifier<PagedListings> {
  ProductFeedNotifier(this.query);

  final ProductQuery query;
  bool _loadingMore = false;

  @override
  Future<PagedListings> build() => ref.watch(productRepositoryProvider).fetchPage(query, page: 1);

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await ref.read(productRepositoryProvider).fetchPage(query, page: current.page + 1);
      state = AsyncData(current.appended(next));
    } catch (_) {
      // Keep what is already shown; the user can tap "Load more" again.
    } finally {
      _loadingMore = false;
    }
  }
}

final productFeedProvider = AsyncNotifierProvider.family<ProductFeedNotifier, PagedListings, ProductQuery>(
  ProductFeedNotifier.new,
);

final productDetailProvider = FutureProvider.family<ProductDetail?, String>((ref, id) {
  return ref.watch(productRepositoryProvider).fetchDetail(id);
});

final gigRepositoryProvider = Provider<GigRepository>((ref) {
  return ApiGigRepository(ref.watch(dioProvider));
});

/// Pages of the public gigs list for one [GigQuery]; [loadMore] appends the next page.
class GigFeedNotifier extends AsyncNotifier<PagedListings> {
  GigFeedNotifier(this.query);

  final GigQuery query;
  bool _loadingMore = false;

  @override
  Future<PagedListings> build() => ref.watch(gigRepositoryProvider).fetchPage(query, page: 1);

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await ref.read(gigRepositoryProvider).fetchPage(query, page: current.page + 1);
      state = AsyncData(current.appended(next));
    } catch (_) {
      // Keep what is already shown; the user can tap "Load more" again.
    } finally {
      _loadingMore = false;
    }
  }
}

final gigFeedProvider = AsyncNotifierProvider.family<GigFeedNotifier, PagedListings, GigQuery>(
  GigFeedNotifier.new,
);

final gigDetailProvider = FutureProvider.family<GigDetail?, String>((ref, id) {
  return ref.watch(gigRepositoryProvider).fetchDetail(id);
});
