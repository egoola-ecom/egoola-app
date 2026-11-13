import '../domain/listing.dart';
import '../domain/grand_category.dart';

/// Contract for anything that can supply catalog data — the Services and
/// Products marketplaces share this one interface, switched by
/// [ListingKind].
///
/// [MockCatalogRepository] implements this with static data for now. Once
/// `egoola-server`'s catalog endpoints exist, add an `ApiCatalogRepository`
/// that calls `dioProvider` and swap it in `catalog_providers.dart` —
/// nothing in the presentation layer needs to change.
abstract class CatalogRepository {
  Future<List<GrandCategory>> fetchGrandCategories();
}
