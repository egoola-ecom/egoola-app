import '../domain/grand_category.dart';
import 'catalog_repository.dart';

/// Static stand-in for the real API. The artificial delay mirrors real
/// network latency so loading states are exercised the same way they will
/// be once this is replaced by an `ApiCatalogRepository`.
class MockCatalogRepository implements CatalogRepository {
  static const _networkDelay = Duration(milliseconds: 400);

  @override
  Future<List<GrandCategory>> fetchGrandCategories() async {
    await Future.delayed(_networkDelay);
    return _grandCategories;
  }

  // ---- The 5 fixed product-marketplace sections (always visible) ----
  static const _grandCategories = [
    GrandCategory(id: 'used', name: 'Used Mall', iconKey: 'used_mall'),
    GrandCategory(id: 'village', name: 'Village Product', iconKey: 'village_product'),
    GrandCategory(id: 'retail', name: 'Retail Shop', iconKey: 'retail_shop'),
    GrandCategory(id: 'wholesale', name: 'Wholesale Shop', iconKey: 'wholesale_shop'),
    GrandCategory(id: 'brand', name: 'Brand Wall', iconKey: 'brand_wall'),
  ];

}
