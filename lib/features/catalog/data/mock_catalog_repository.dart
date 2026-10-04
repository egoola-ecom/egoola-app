import '../domain/listing.dart';
import '../domain/service_category.dart';
import 'catalog_repository.dart';

/// Static stand-in for the real API. The artificial delay mirrors real
/// network latency so loading states are exercised the same way they will
/// be once this is replaced by an `ApiCatalogRepository`.
class MockCatalogRepository implements CatalogRepository {
  static const _networkDelay = Duration(milliseconds: 400);

  @override
  Future<List<ServiceCategory>> fetchCategories() async {
    await Future.delayed(_networkDelay);
    return _categories;
  }

  @override
  Future<List<Listing>> fetchFeaturedListings() async {
    await Future.delayed(_networkDelay);
    return _listings.where((listing) => listing.isFeatured).toList();
  }

  @override
  Future<List<Listing>> fetchTrendingListings() async {
    await Future.delayed(_networkDelay);
    return _listings.where((listing) => listing.isTrending).toList();
  }

  static const _categories = [
    ServiceCategory(id: 'repair', name: 'Repair', iconKey: 'repair'),
    ServiceCategory(id: 'cleaning', name: 'Cleaning', iconKey: 'cleaning'),
    ServiceCategory(id: 'design', name: 'Art & Design', iconKey: 'design'),
    ServiceCategory(id: 'health', name: 'Health Care', iconKey: 'health'),
    ServiceCategory(id: 'tech', name: 'IT & Tech', iconKey: 'tech'),
    ServiceCategory(id: 'education', name: 'Tutoring', iconKey: 'education'),
    ServiceCategory(id: 'beauty', name: 'Beauty & Salon', iconKey: 'beauty'),
    ServiceCategory(id: 'delivery', name: 'Delivery', iconKey: 'delivery'),
    ServiceCategory(id: 'legal', name: 'Legal', iconKey: 'legal'),
    ServiceCategory(id: 'more', name: 'More', iconKey: 'more'),
  ];

  static const _listings = [
    Listing(
      id: 'l1',
      title: 'Professional logo & brand identity design',
      sellerName: 'Rafiul Karim',
      imageUrl: 'https://picsum.photos/seed/egoola-logo/400/300',
      price: 800,
      rating: 4.9,
      reviewCount: 128,
      isFeatured: true,
    ),
    Listing(
      id: 'l2',
      title: 'Home AC installation & servicing',
      sellerName: 'CoolFix BD',
      imageUrl: 'https://picsum.photos/seed/egoola-ac/400/300',
      price: 1500,
      rating: 4.8,
      reviewCount: 76,
      isFeatured: true,
      isTrending: true,
    ),
    Listing(
      id: 'l3',
      title: 'Deep home cleaning — 2 bedroom apartment',
      sellerName: 'Sparkle Services',
      imageUrl: 'https://picsum.photos/seed/egoola-clean/400/300',
      price: 2200,
      rating: 4.7,
      reviewCount: 54,
      isTrending: true,
    ),
    Listing(
      id: 'l4',
      title: 'O/A level Physics & Math home tutoring',
      sellerName: 'Nusrat Jahan',
      imageUrl: 'https://picsum.photos/seed/egoola-tutor/400/300',
      price: 1200,
      rating: 5.0,
      reviewCount: 41,
      isFeatured: true,
    ),
    Listing(
      id: 'l5',
      title: 'Full-stack web app development',
      sellerName: 'Devnex Studio',
      imageUrl: 'https://picsum.photos/seed/egoola-web/400/300',
      price: 15000,
      rating: 4.9,
      reviewCount: 33,
      isTrending: true,
    ),
    Listing(
      id: 'l6',
      title: 'Bridal makeup & styling at home',
      sellerName: 'Glow Studio',
      imageUrl: 'https://picsum.photos/seed/egoola-makeup/400/300',
      price: 3500,
      rating: 4.8,
      reviewCount: 89,
      isFeatured: true,
      isTrending: true,
    ),
    Listing(
      id: 'l7',
      title: 'Same-day courier & parcel delivery',
      sellerName: 'QuickDash',
      imageUrl: 'https://picsum.photos/seed/egoola-delivery/400/300',
      price: 100,
      rating: 4.6,
      reviewCount: 210,
      isTrending: true,
    ),
    Listing(
      id: 'l8',
      title: 'Legal document drafting & consultation',
      sellerName: 'Barrister Faisal Ahmed',
      imageUrl: 'https://picsum.photos/seed/egoola-legal/400/300',
      price: 2500,
      rating: 4.9,
      reviewCount: 22,
      isFeatured: true,
    ),
  ];
}
