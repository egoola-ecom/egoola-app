import '../domain/listing.dart';
import '../domain/service_category.dart';

/// Contract for anything that can supply landing-page catalog data.
///
/// [MockCatalogRepository] implements this with static data for now. Once
/// `egoola-server`'s catalog endpoints exist, add an `ApiCatalogRepository`
/// that calls `dioProvider` and swap it in `catalog_providers.dart` —
/// nothing in the presentation layer needs to change.
abstract class CatalogRepository {
  Future<List<ServiceCategory>> fetchCategories();
  Future<List<Listing>> fetchFeaturedListings();
  Future<List<Listing>> fetchTrendingListings();
}
