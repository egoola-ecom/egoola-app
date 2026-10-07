import 'package:flutter/material.dart';

import '../domain/grand_category.dart';
import '../domain/listing.dart';
import '../domain/promo_banner.dart';
import '../domain/service_category.dart';
import 'catalog_repository.dart';

/// Static stand-in for the real API. The artificial delay mirrors real
/// network latency so loading states are exercised the same way they will
/// be once this is replaced by an `ApiCatalogRepository`.
class MockCatalogRepository implements CatalogRepository {
  static const _networkDelay = Duration(milliseconds: 400);

  @override
  Future<List<ServiceCategory>> fetchCategories(ListingKind kind) async {
    await Future.delayed(_networkDelay);
    return kind == ListingKind.service ? _serviceCategories : _productCategories;
  }

  @override
  Future<List<GrandCategory>> fetchGrandCategories() async {
    await Future.delayed(_networkDelay);
    return _grandCategories;
  }

  @override
  Future<List<PromoBanner>> fetchBanners(ListingKind kind) async {
    await Future.delayed(_networkDelay);
    return kind == ListingKind.service ? _serviceBanners : _productBanners;
  }

  @override
  Future<List<Listing>> fetchListings(ListingKind kind) async {
    await Future.delayed(_networkDelay);
    return _listings.where((listing) => listing.kind == kind).toList();
  }

  @override
  Future<List<Listing>> fetchListingsByCategory(String categoryId) async {
    await Future.delayed(_networkDelay);
    return _listings.where((listing) => listing.categoryId == categoryId).toList();
  }

  @override
  Future<List<Listing>> searchListings(String query) async {
    await Future.delayed(_networkDelay);
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return _listings.where((listing) => listing.title.toLowerCase().contains(q)).toList();
  }

  @override
  Future<Listing?> fetchListingById(String id) async {
    await Future.delayed(_networkDelay);
    for (final listing in _listings) {
      if (listing.id == id) return listing;
    }
    return null;
  }

  @override
  Future<List<String>> fetchDistricts() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _districts;
  }

  static ServiceCategory findCategory(String id) {
    return _allCategories.firstWhere((c) => c.id == id);
  }

  static ListingKind kindOfCategory(String id) {
    return _allServiceCategories.any((c) => c.id == id) ? ListingKind.service : ListingKind.product;
  }

  /// The subcategories directly under [id] — empty for a leaf category.
  static List<ServiceCategory> childrenOf(String id) {
    return _allCategories.where((c) => c.parentId == id).toList();
  }

  static bool hasChildren(String id) => _allCategories.any((c) => c.parentId == id);

  /// The categories shown alongside [id] in the left-hand column of
  /// [CategoryNavigationScreen]'s two-pane picker: its fellow top-level
  /// (grand) categories if [id] is itself top-level, or its fellow children
  /// under the same parent otherwise.
  static List<ServiceCategory> siblingsOf(String id) {
    final category = findCategory(id);
    if (category.parentId == null) {
      return kindOfCategory(id) == ListingKind.service ? _serviceCategories : _productCategories;
    }
    return childrenOf(category.parentId!);
  }

  // ---- Service categories (matches production's 22-item service-category
  // grid exactly — confirmed by reading egoola.com's live grid during the
  // post-cleanup alignment pass; an earlier phase only seeded the first 12) ----
  static const _serviceCategories = [
    ServiceCategory(id: 'repair', name: 'Repair Service', iconKey: 'repair'),
    ServiceCategory(id: 'cleaning', name: 'Cleaning Service', iconKey: 'cleaning'),
    ServiceCategory(id: 'installations', name: 'Installations Service', iconKey: 'installations'),
    ServiceCategory(id: 'design', name: 'Art & Design', iconKey: 'design'),
    ServiceCategory(id: 'rent', name: 'Rent Service', iconKey: 'rent'),
    ServiceCategory(id: 'health', name: 'Health Care', iconKey: 'health'),
    ServiceCategory(id: 'engineering', name: 'Engineering Service', iconKey: 'engineering'),
    ServiceCategory(id: 'legal', name: 'Legal & Law', iconKey: 'legal'),
    ServiceCategory(id: 'tech', name: 'IT & Tech', iconKey: 'tech'),
    ServiceCategory(id: 'online_apps', name: 'Online Applications', iconKey: 'online_apps'),
    ServiceCategory(id: 'consultancy', name: 'Information & Consultancy', iconKey: 'consultancy'),
    ServiceCategory(id: 'writing', name: 'Writing & Translation', iconKey: 'writing'),
    ServiceCategory(id: 'video', name: 'Video & Animation', iconKey: 'video'),
    ServiceCategory(id: 'marketing', name: 'Digital Marketing', iconKey: 'marketing'),
    ServiceCategory(id: 'music', name: 'Music & Audio', iconKey: 'music'),
    ServiceCategory(id: 'beauty', name: 'Beauty & Salon', iconKey: 'beauty'),
    ServiceCategory(id: 'education', name: 'Education & Training', iconKey: 'education'),
    ServiceCategory(id: 'delivery', name: 'Delivery Service', iconKey: 'delivery'),
    ServiceCategory(id: 'job', name: 'Job Service', iconKey: 'job'),
    ServiceCategory(id: 'print', name: 'Print & Press', iconKey: 'print'),
    ServiceCategory(id: 'others', name: 'Others', iconKey: 'others'),
    ServiceCategory(id: 'travel', name: 'Travel Agency', iconKey: 'travel'),
  ];

  // ---- Subcategories for a handful of service categories — enough to
  // exercise production's Grand → Parent two-pane category navigator (see
  // `category_navigation_screen.dart`) without hand-seeding every one of the
  // 22 grand categories' real child lists. The rest are left as leaf
  // categories on purpose, matching how many of production's own grand
  // categories (e.g. "Others", "Travel Agency") have no children either —
  // tapping those should open the listing feed directly. ----
  static const _serviceChildCategories = [
    ServiceCategory(id: 'repair_mobile', name: 'Mobile Phones Repair', iconKey: 'repair', parentId: 'repair'),
    ServiceCategory(id: 'repair_appliance', name: 'Appliance Repair', iconKey: 'repair', parentId: 'repair'),
    ServiceCategory(id: 'repair_electronics', name: 'Electronics Repair', iconKey: 'repair', parentId: 'repair'),
    ServiceCategory(id: 'cleaning_home', name: 'Home Cleaning', iconKey: 'cleaning', parentId: 'cleaning'),
    ServiceCategory(id: 'cleaning_office', name: 'Office Cleaning', iconKey: 'cleaning', parentId: 'cleaning'),
    ServiceCategory(id: 'installations_ac', name: 'AC Installation', iconKey: 'installations', parentId: 'installations'),
    ServiceCategory(id: 'installations_electrical', name: 'Electrical Installation', iconKey: 'installations', parentId: 'installations'),
    ServiceCategory(id: 'design_graphic', name: 'Graphic Design', iconKey: 'design', parentId: 'design'),
    ServiceCategory(id: 'design_web', name: 'Web Design', iconKey: 'design', parentId: 'design'),
    ServiceCategory(id: 'design_logo', name: 'Logo Design', iconKey: 'design', parentId: 'design'),
    ServiceCategory(id: 'health_doctor', name: 'Doctor Consultancy', iconKey: 'health', parentId: 'health'),
    ServiceCategory(id: 'health_nursing', name: 'Home Nursing', iconKey: 'health', parentId: 'health'),
    ServiceCategory(id: 'tech_software', name: 'Software Development', iconKey: 'tech', parentId: 'tech'),
    ServiceCategory(id: 'tech_support', name: 'IT Support', iconKey: 'tech', parentId: 'tech'),
  ];

  static List<ServiceCategory> get _allServiceCategories => [..._serviceCategories, ..._serviceChildCategories];

  static List<ServiceCategory> get _allCategories => [..._allServiceCategories, ..._productCategories];

  // ---- Product categories (matches production's Retail Shop category grid
  // — the shared, generic one of the 5 Products sub-sections; see
  // ProductSectionScreen's doc comment for why this app models all 5
  // sections with one flat catalog instead of a distinct one per section) ----
  static const _productCategories = [
    ServiceCategory(id: 'womens_fashion', name: "Women's & Girl's Fashion", iconKey: 'womens_fashion'),
    ServiceCategory(id: 'health_beauty', name: 'Health & Beauty', iconKey: 'health_beauty'),
    ServiceCategory(id: 'watches_bags', name: 'Watches, Bags, Jewellery', iconKey: 'watches_bags'),
    ServiceCategory(id: 'mens_fashion', name: "Men's & Boys' Fashion", iconKey: 'mens_fashion'),
    ServiceCategory(id: 'mother_baby', name: 'Mother & Baby', iconKey: 'mother_baby'),
    ServiceCategory(id: 'electronics_devices', name: 'Electronics Devices', iconKey: 'electronics_devices'),
    ServiceCategory(id: 'tv_home', name: 'TV & Home Appliances', iconKey: 'tv_home'),
    ServiceCategory(id: 'electronic_accessories', name: 'Electronic Accessories', iconKey: 'electronic_accessories'),
    ServiceCategory(id: 'groceries', name: 'Groceries', iconKey: 'groceries'),
    ServiceCategory(id: 'home_lifestyle', name: 'Home & Lifestyle', iconKey: 'home_lifestyle'),
    ServiceCategory(id: 'books', name: 'Books', iconKey: 'books'),
    ServiceCategory(id: 'sports_outdoors', name: 'Sports & Outdoors', iconKey: 'sports_outdoors'),
    ServiceCategory(id: 'automotive', name: 'Automotive & Motorbike', iconKey: 'automotive'),
  ];

  // ---- The 5 fixed product-marketplace sections (always visible) ----
  static const _grandCategories = [
    GrandCategory(id: 'used_mall', name: 'Used Mall', iconKey: 'used_mall'),
    GrandCategory(id: 'village_product', name: 'Village Product', iconKey: 'village_product'),
    GrandCategory(id: 'retail_shop', name: 'Retail Shop', iconKey: 'retail_shop'),
    GrandCategory(id: 'wholesale_shop', name: 'Wholesale Shop', iconKey: 'wholesale_shop'),
    GrandCategory(id: 'brand_wall', name: 'Brand Wall', iconKey: 'brand_wall'),
  ];

  static const _serviceBanners = [
    PromoBanner(
      title: 'BEAUTY & SALON\nSERVICE',
      subtitle: 'Always ready to give the best details about beauty salon',
      colors: [Color(0xFFF4A9A1), Color(0xFFF7C3BC)],
    ),
  ];

  static const _productBanners = [
    PromoBanner(
      title: 'Old Goods Buy & Sell',
      subtitle: 'The only right place is Egoola Marketplace',
      colors: [Color(0xFF123524), Color(0xFF1BAE5C)],
    ),
  ];

  static const _districts = [
    'Bagerhat', 'Bandarban', 'Barguna', 'Barisal', 'Bhola', 'Bogra', 'Brahmanbaria', 'Chandpur',
    'Chapai Nababganj', 'Chittagong', 'Chuadanga', 'Comilla', "Cox's Bazar", 'Dhaka', 'Dinajpur',
    'Faridpur', 'Feni', 'Gaibandha', 'Gazipur', 'Gopalganj', 'Habiganj', 'Jamalpur', 'Jessore',
    'Jhalokati', 'Jhenaidah', 'Joypurhat', 'Khagrachhari', 'Khulna', 'Kishoregonj', 'Kurigram',
    'Kushtia', 'Lakshmipur', 'Lalmonirhat', 'Madaripur', 'Magura', 'Manikganj', 'Maulvibazar',
    'Meherpur', 'Munshiganj', 'Mymensingh', 'Naogaon', 'Narail', 'Narayanganj', 'Narsingdi',
    'Natore', 'Netrakona', 'Nilphamari Zila', 'Noakhali', 'Pabna', 'Panchagarh', 'Patuakhali',
    'Pirojpur', 'Rajbari', 'Rajshahi', 'Rangamati', 'Rangpur', 'Satkhira', 'Shariatpur', 'Sherpur',
    'Sirajganj', 'Sunamganj', 'Sylhet', 'Tangail', 'Thakurgaon',
  ];

  static const _listings = [
    // ---- Services ----
    Listing(
      id: 's1',
      title: 'I Will Give You Electrical Service As You Need',
      sellerName: 'Md. Rubel Khan',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=12',
      imageUrl: 'https://picsum.photos/seed/egoola-electrical/400/300',
      galleryImageUrls: ['https://picsum.photos/seed/egoola-electrical-2/400/300'],
      price: 1000,
      rating: 0,
      reviewCount: 0,
      kind: ListingKind.service,
      categoryId: 'repair',
      subCategoryName: 'Electrician Service',
      district: 'Dhaka',
      thana: 'Kamrangirchar',
      description:
          'My name is Md. Rubel Khan, and I am a skilled professional specializing in electrical and '
          'electronics services. With my expertise and experience in the field, I offer a comprehensive '
          'range of services to cater to all your electrical and electronic needs.',
      isFeatured: true,
    ),
    Listing(
      id: 's2',
      title: 'I Will Provide Misuk Or Auto Rickshaw Repair Service',
      sellerName: 'Md Zasim',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=33',
      imageUrl: 'https://picsum.photos/seed/egoola-rickshaw/400/300',
      price: 1000,
      rating: 5.0,
      reviewCount: 1,
      kind: ListingKind.service,
      categoryId: 'repair',
      isTrending: true,
    ),
    Listing(
      id: 's3',
      title: 'I Can Solve Your Sanitary And Plumbing Problems',
      sellerName: 'Md Khalid Hosen',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=51',
      imageUrl: 'https://picsum.photos/seed/egoola-plumbing/400/300',
      price: 125,
      priceUnit: '8 hr',
      rating: 0,
      reviewCount: 0,
      kind: ListingKind.service,
      categoryId: 'repair',
    ),
    Listing(
      id: 's4',
      title: 'Professional Logo & Brand Identity Design',
      sellerName: 'Rafiul Karim',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=14',
      imageUrl: 'https://picsum.photos/seed/egoola-logo/400/300',
      price: 800,
      rating: 4.9,
      reviewCount: 128,
      kind: ListingKind.service,
      categoryId: 'design',
      isFeatured: true,
    ),
    Listing(
      id: 's5',
      title: 'I Will Do Digital Print & Press Design',
      sellerName: 'MD Rifat Hossain',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=15',
      imageUrl: 'https://picsum.photos/seed/egoola-print/400/300',
      price: 500,
      rating: 0,
      reviewCount: 0,
      kind: ListingKind.service,
      categoryId: 'design',
      isTrending: true,
    ),
    Listing(
      id: 's6',
      title: 'Home AC Installation & Servicing',
      sellerName: 'CoolFix BD',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=22',
      imageUrl: 'https://picsum.photos/seed/egoola-ac/400/300',
      price: 1500,
      rating: 4.8,
      reviewCount: 76,
      kind: ListingKind.service,
      categoryId: 'installations',
      isFeatured: true,
    ),
    Listing(
      id: 's7',
      title: 'Deep Home Cleaning — 2 Bedroom Apartment',
      sellerName: 'Sparkle Services',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=25',
      imageUrl: 'https://picsum.photos/seed/egoola-clean/400/300',
      price: 2200,
      rating: 4.7,
      reviewCount: 54,
      kind: ListingKind.service,
      categoryId: 'cleaning',
      isTrending: true,
    ),
    Listing(
      id: 's8',
      title: 'O/A Level Physics & Math Home Tutoring',
      sellerName: 'Nusrat Jahan',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=29',
      imageUrl: 'https://picsum.photos/seed/egoola-tutor/400/300',
      price: 1200,
      priceUnit: '2 hr',
      rating: 5.0,
      reviewCount: 41,
      kind: ListingKind.service,
      categoryId: 'consultancy',
      isFeatured: true,
    ),
    Listing(
      id: 's9',
      title: 'I Teach Basic Computer Skills For Beginners',
      sellerName: 'Md. Suman',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=37',
      imageUrl: 'https://picsum.photos/seed/egoola-computer/400/300',
      price: 1250,
      priceUnit: '2 hr',
      rating: 0,
      reviewCount: 0,
      kind: ListingKind.service,
      categoryId: 'online_apps',
    ),
    Listing(
      id: 's10',
      title: 'Full-Stack Web App Development',
      sellerName: 'Devnex Studio',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=41',
      imageUrl: 'https://picsum.photos/seed/egoola-web/400/300',
      price: 15000,
      rating: 4.9,
      reviewCount: 33,
      kind: ListingKind.service,
      categoryId: 'tech',
      isTrending: true,
    ),
    Listing(
      id: 's11',
      title: 'Need A Laravel Developer To Implement SSLCommerz',
      sellerName: 'MD Rifat Hossain',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=15',
      imageUrl: 'https://picsum.photos/seed/egoola-laravel/400/300',
      price: 5000,
      rating: 0,
      reviewCount: 0,
      kind: ListingKind.service,
      categoryId: 'tech',
    ),
    Listing(
      id: 's12',
      title: 'Bridal Makeup & Styling At Home',
      sellerName: 'Glow Studio',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=44',
      imageUrl: 'https://picsum.photos/seed/egoola-makeup/400/300',
      price: 3500,
      rating: 4.8,
      reviewCount: 89,
      kind: ListingKind.service,
      categoryId: 'health',
      isFeatured: true,
    ),
    Listing(
      id: 's13',
      title: 'Legal Document Drafting & Consultation',
      sellerName: 'Barrister Faisal Ahmed',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=52',
      imageUrl: 'https://picsum.photos/seed/egoola-legal/400/300',
      price: 2500,
      rating: 4.9,
      reviewCount: 22,
      kind: ListingKind.service,
      categoryId: 'legal',
      isTrending: true,
    ),
    Listing(
      id: 's14',
      title: 'Bangla To English Document Translation',
      sellerName: 'Shirin Akter Ranu',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=47',
      imageUrl: 'https://picsum.photos/seed/egoola-translate/400/300',
      price: 300,
      rating: 0,
      reviewCount: 0,
      kind: ListingKind.service,
      categoryId: 'writing',
    ),

    // ---- Products ----
    Listing(
      id: 'p1',
      title: 'Used Laptop — Core i5, 8GB RAM, Good Condition',
      sellerName: 'Pretom Saha',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=5',
      imageUrl: 'https://picsum.photos/seed/egoola-laptop/400/300',
      galleryImageUrls: [
        'https://picsum.photos/seed/egoola-laptop-2/400/300',
        'https://picsum.photos/seed/egoola-laptop-3/400/300',
      ],
      price: 28000,
      rating: 0,
      reviewCount: 0,
      kind: ListingKind.product,
      categoryId: 'electronics_devices',
      subCategoryName: 'Laptops & Computers',
      district: 'Dhaka',
      thana: 'Mirpur',
      description:
          'Core i5 8th generation laptop, 8GB RAM, 256GB SSD. Used for office work only, no major scratches, '
          'battery backup around 3 hours. Charger included.',
      isFeatured: true,
    ),
    Listing(
      id: 'p2',
      title: 'Wooden Dining Table Set — 6 Chairs',
      sellerName: 'Home Craft BD',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=8',
      imageUrl: 'https://picsum.photos/seed/egoola-table/400/300',
      price: 18500,
      rating: 4.6,
      reviewCount: 12,
      kind: ListingKind.product,
      categoryId: 'home_lifestyle',
      isTrending: true,
    ),
    Listing(
      id: 'p3',
      title: 'Yamaha FZS V3 — Single Owner, 2021 Model',
      sellerName: 'Rasel Mia',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=11',
      imageUrl: 'https://picsum.photos/seed/egoola-bike/400/300',
      price: 165000,
      rating: 4.8,
      reviewCount: 6,
      kind: ListingKind.product,
      categoryId: 'automotive',
      isFeatured: true,
    ),
    Listing(
      id: 'p4',
      title: 'Baby Stroller — Lightweight, Foldable',
      sellerName: 'Little Steps BD',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=17',
      imageUrl: 'https://picsum.photos/seed/egoola-stroller/400/300',
      price: 6000,
      rating: 0,
      reviewCount: 0,
      kind: ListingKind.product,
      categoryId: 'mother_baby',
      isTrending: true,
    ),
    Listing(
      id: 'p5',
      title: 'Cricket Bat — English Willow, Grade 1',
      sellerName: 'Sports Corner',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=19',
      imageUrl: 'https://picsum.photos/seed/egoola-bat/400/300',
      price: 4500,
      rating: 4.5,
      reviewCount: 9,
      kind: ListingKind.product,
      categoryId: 'sports_outdoors',
      isFeatured: true,
    ),
    Listing(
      id: 'p6',
      title: 'Office Filing Cabinet — 4 Drawer, Steel',
      sellerName: 'Office Mart',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=23',
      imageUrl: 'https://picsum.photos/seed/egoola-cabinet/400/300',
      price: 9200,
      rating: 0,
      reviewCount: 0,
      kind: ListingKind.product,
      categoryId: 'home_lifestyle',
    ),
    Listing(
      id: 'p7',
      title: 'HSC Physics 1st Paper Guide Book',
      sellerName: 'Bookworm BD',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=27',
      imageUrl: 'https://picsum.photos/seed/egoola-book/400/300',
      price: 350,
      rating: 4.3,
      reviewCount: 18,
      kind: ListingKind.product,
      categoryId: 'books',
      isTrending: true,
    ),
    Listing(
      id: 'p8',
      title: "Women's Handbag — Genuine Leather",
      sellerName: 'Fashion Hub',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=31',
      imageUrl: 'https://picsum.photos/seed/egoola-bag/400/300',
      price: 2200,
      rating: 4.7,
      reviewCount: 15,
      kind: ListingKind.product,
      categoryId: 'watches_bags',
      isFeatured: true,
    ),
    Listing(
      id: 'p9',
      title: 'Electric Kettle — 1.7L Stainless Steel',
      sellerName: 'Home Essentials BD',
      sellerAvatarUrl: 'https://i.pravatar.cc/150?img=35',
      imageUrl: 'https://picsum.photos/seed/egoola-kettle/400/300',
      price: 1800,
      rating: 0,
      reviewCount: 0,
      kind: ListingKind.product,
      categoryId: 'tv_home',
    ),
  ];
}
