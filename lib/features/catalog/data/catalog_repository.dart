import '../domain/grand_category.dart';
import '../domain/listing.dart';
import '../domain/promo_banner.dart';
import '../domain/service_category.dart';

/// Contract for anything that can supply catalog data — the Services and
/// Products marketplaces share this one interface, switched by
/// [ListingKind].
///
/// [MockCatalogRepository] implements this with static data for now. Once
/// `egoola-server`'s catalog endpoints exist, add an `ApiCatalogRepository`
/// that calls `dioProvider` and swap it in `catalog_providers.dart` —
/// nothing in the presentation layer needs to change.
abstract class CatalogRepository {
  Future<List<ServiceCategory>> fetchCategories(ListingKind kind);
  Future<List<GrandCategory>> fetchGrandCategories();
  Future<List<PromoBanner>> fetchBanners(ListingKind kind);
  Future<List<Listing>> fetchListings(ListingKind kind);
  Future<List<Listing>> fetchListingsByCategory(String categoryId);
  Future<List<Listing>> searchListings(String query);
  Future<Listing?> fetchListingById(String id);
  Future<List<String>> fetchDistricts();
}
