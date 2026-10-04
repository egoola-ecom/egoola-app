import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/listing.dart';
import '../domain/service_category.dart';
import 'catalog_repository.dart';
import 'mock_catalog_repository.dart';

/// Swap this single provider for an `ApiCatalogRepository(ref.watch(dioProvider))`
/// once the backend catalog endpoints exist — every screen below only ever
/// depends on [CatalogRepository], never on the mock directly.
final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return MockCatalogRepository();
});

final categoriesProvider = FutureProvider<List<ServiceCategory>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchCategories();
});

final featuredListingsProvider = FutureProvider<List<Listing>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchFeaturedListings();
});

final trendingListingsProvider = FutureProvider<List<Listing>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchTrendingListings();
});
