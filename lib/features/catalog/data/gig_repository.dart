import 'package:dio/dio.dart';

import '../../../core/constants/env.dart';
import '../domain/gig_detail.dart';
import '../domain/listing.dart';
import '../domain/paged_listings.dart';
import '../domain/product_detail.dart';
import '../../../core/network/endpoints.dart';

/// Contract for the public gigs (services) endpoints.
abstract class GigRepository {
  Future<PagedListings> fetchPage(GigQuery query, {required int page});

  /// `null` when the gig does not exist or is not visible (404).
  Future<GigDetail?> fetchDetail(String id);
}

class ApiGigRepository implements GigRepository {
  ApiGigRepository(this._dio);

  final Dio _dio;
  static const _pageSize = 20;

  @override
  Future<PagedListings> fetchPage(GigQuery query, {required int page}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      Endpoints.public.gigs.list,
      queryParameters: {
        'page': page,
        'page_size': _pageSize,
        if (query.categoryId != null) 'category': query.categoryId,
        if (query.search.isNotEmpty) 'search': query.search,
        if (query.sellerId != null) 'seller': query.sellerId,
        if (query.priceType != null) 'price_type': query.priceType,
        if (query.deliveryDaysMax != null) 'delivery_days_max': query.deliveryDaysMax,
        if (query.urgent != null) 'urgent': query.urgent,
        if (query.priceMin != null) 'price_min': query.priceMin,
        if (query.priceMax != null) 'price_max': query.priceMax,
        if (query.country != null) 'country': query.country,
        if (query.state != null) 'state': query.state,
        if (query.city != null) 'city': query.city,
        if (query.thana != null) 'thana': query.thana,
        if (query.ordering != 'newest') 'ordering': query.ordering,
      },
    );
    final data = response.data!;
    return PagedListings(
      items: [for (final row in data['results'] as List) gigRowToListing(row as Map<String, dynamic>)],
      count: data['count'] as int,
      page: data['page'] as int,
      totalPages: data['total_pages'] as int,
    );
  }

  @override
  Future<GigDetail?> fetchDetail(String id) async {
    final Map<String, dynamic> j;
    try {
      final response = await _dio.get<Map<String, dynamic>>(Endpoints.public.gigs.detail(id));
      j = response.data!;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404 || e.response?.statusCode == 400) return null;
      rethrow;
    }

    final seller = j['seller'] as Map<String, dynamic>?;
    final category = j['category'] as Map<String, dynamic>?;
    final location = (j['location'] as Map<String, dynamic>?) ?? const {};
    String? place(String key) => (location[key] as Map<String, dynamic>?)?['name'] as String?;

    return GigDetail(
      id: '${j['id']}',
      title: j['title'] as String,
      description: (j['description'] as String?) ?? '',
      categoryId: category == null ? null : '${category['id']}',
      categoryName: (category?['name'] as String?) ?? '',
      packageIncludes: j['package_includes'] as String?,
      availableFrom: j['available_from'] as String?,
      availableTo: j['available_to'] as String?,
      deliveryDays: j['delivery_days'] as int?,
      urgent: j['urgent'] as bool?,
      state: place('state'),
      city: place('city'),
      thana: place('thana'),
      seller: ProductSeller(
        id: '${seller?['id'] ?? ''}',
        name: (seller?['name'] as String?) ?? '',
        avatarUrl: Env.absoluteMediaUrl(seller?['profile_pic_url'] as String?) ?? '',
      ),
      imageUrls: [
        ?Env.absoluteMediaUrl(j['image_url'] as String?),
        for (final m in (j['media'] as List? ?? const []))
          if ((m as Map<String, dynamic>)['media_type'] == 'image') ?Env.absoluteMediaUrl(m['media_url'] as String?),
      ],
      packages: [
        for (final raw in (j['packages'] as List? ?? const []))
          GigPackage(
            id: '${(raw as Map<String, dynamic>)['id']}',
            priceType: raw['price_type'] as String,
            price: double.tryParse('${raw['price']}') ?? 0,
            discountedPrice: double.tryParse('${raw['discounted_price']}') ?? 0,
            isDiscountActive: raw['is_discount_active'] as bool? ?? false,
            description: raw['description'] as String?,
          ),
      ],
    );
  }
}

/// One row of the public gigs list (also the `listing` inside a favourite).
Listing gigRowToListing(Map<String, dynamic> json) {
  final seller = json['seller'] as Map<String, dynamic>?;
  final category = json['category'] as Map<String, dynamic>?;
  return Listing(
    id: '${json['id']}',
    title: json['title'] as String,
    sellerName: (seller?['name'] as String?) ?? '',
    sellerId: seller == null ? null : '${seller['id']}',
    sellerAvatarUrl: Env.absoluteMediaUrl(seller?['profile_pic_url'] as String?) ?? '',
    imageUrl: Env.absoluteMediaUrl(json['image_url'] as String?) ?? '',
    // Lowest-rate package: "from ৳X / unit".
    price: double.tryParse('${json['discounted_price']}') ?? 0,
    priceUnit: priceUnitLabel(json['price_type'] as String?),
    rating: 0,
    reviewCount: 0,
    kind: ListingKind.service,
    categoryId: category == null ? null : '${category['id']}',
    subCategoryName: category?['name'] as String?,
  );
}
