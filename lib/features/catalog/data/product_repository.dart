import 'package:dio/dio.dart';

import '../../../core/constants/env.dart';
import '../domain/listing.dart';
import '../domain/paged_listings.dart';
import '../domain/product_detail.dart';
import '../../../core/network/endpoints.dart';

/// Contract for the public products list (`GET /public/catalog/products/`).
abstract class ProductRepository {
  Future<PagedListings> fetchPage(ProductQuery query, {required int page});

  /// `null` when the product does not exist or is not visible (404).
  Future<ProductDetail?> fetchDetail(String id);
}

class ApiProductRepository implements ProductRepository {
  ApiProductRepository(this._dio);

  final Dio _dio;
  static const _pageSize = 20;

  @override
  Future<PagedListings> fetchPage(ProductQuery query, {required int page}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      Endpoints.public.products.list,
      queryParameters: {
        'page': page,
        'page_size': _pageSize,
        if (query.categoryId != null) 'category': query.categoryId,
        if (query.listingType != null) 'listing_type': query.listingType,
        if (query.search.isNotEmpty) 'search': query.search,
        if (query.sellerId != null) 'seller': query.sellerId,
        if (query.inStock != null) 'in_stock': query.inStock,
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
      items: [for (final row in data['results'] as List) productRowToListing(row as Map<String, dynamic>)],
      count: data['count'] as int,
      page: data['page'] as int,
      totalPages: data['total_pages'] as int,
    );
  }

  @override
  Future<ProductDetail?> fetchDetail(String id) async {
    final Map<String, dynamic> j;
    try {
      final response = await _dio.get<Map<String, dynamic>>(Endpoints.public.products.detail(id));
      j = response.data!;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404 || e.response?.statusCode == 400) return null;
      rethrow;
    }

    final seller = j['seller'] as Map<String, dynamic>?;
    final category = j['category'] as Map<String, dynamic>?;
    final brand = j['brand'] as Map<String, dynamic>?;
    final location = (j['location'] as Map<String, dynamic>?) ?? const {};
    final measurement = j['measurement'] as Map<String, dynamic>?;
    String? place(String key) => (location[key] as Map<String, dynamic>?)?['name'] as String?;

    final images = <String>[
      ?Env.absoluteMediaUrl(j['image_url'] as String?),
      for (final m in (j['media'] as List? ?? const []))
        if ((m as Map<String, dynamic>)['media_type'] == 'image') ?Env.absoluteMediaUrl(m['media_url'] as String?),
    ];

    final attrs = j['attributes'];
    return ProductDetail(
      id: '${j['id']}',
      title: j['title'] as String,
      description: (j['description'] as String?) ?? '',
      categoryId: category == null ? null : '${category['id']}',
      categoryName: (category?['name'] as String?) ?? '',
      listingType: j['listing_type'] as String?,
      brandName: brand?['name'] as String?,
      model: j['model'] as String?,
      origin: j['origin'] as String?,
      warranty: j['warranty'] as String?,
      conditionNote: j['condition_note'] as String?,
      minOrderQty: j['min_order_qty'] as int?,
      measurementSymbol: measurement?['symbol'] as String?,
      country: place('country'),
      state: place('state'),
      city: place('city'),
      thana: place('thana'),
      seller: ProductSeller(
        id: '${seller?['id'] ?? ''}',
        name: (seller?['name'] as String?) ?? '',
        avatarUrl: Env.absoluteMediaUrl(seller?['profile_pic_url'] as String?) ?? '',
      ),
      imageUrls: images,
      price: double.tryParse('${j['price']}') ?? 0,
      discountedPrice: double.tryParse('${j['discounted_price']}') ?? 0,
      inStock: j['in_stock'] as bool? ?? true,
      skus: [
        for (final raw in (j['skus'] as List? ?? const []))
          _sku(raw as Map<String, dynamic>),
      ],
      priceTiers: [
        for (final raw in (j['price_tiers'] as List? ?? const []))
          PriceTier(
            minQty: (raw as Map<String, dynamic>)['min_qty'] as int,
            maxQty: raw['max_qty'] as int?,
            price: double.tryParse('${raw['discounted_price'] ?? raw['price']}') ?? 0,
          ),
      ],
      attributes: attrs is Map<String, dynamic>
          ? {for (final e in attrs.entries) if (e.value != null) e.key: '${e.value}'}
          : const {},
    );
  }

  ProductSku _sku(Map<String, dynamic> raw) => ProductSku(
        id: '${raw['id']}',
        price: double.tryParse('${raw['price']}') ?? 0,
        discountedPrice: double.tryParse('${raw['discounted_price']}') ?? 0,
        isDiscountActive: raw['is_discount_active'] as bool? ?? false,
        inStock: raw['in_stock'] as bool? ?? true,
        availableQty: raw['available_qty'] as int?,
        options: {
          for (final v in (raw['variants'] as List? ?? const []))
            ((v as Map<String, dynamic>)['attribute'] as Map<String, dynamic>)['name'] as String:
                (v['attribute_value'] as Map<String, dynamic>)['name'] as String,
        },
      );
}

/// One row of the public products list (also the `listing` inside a favourite).
Listing productRowToListing(Map<String, dynamic> json) {
  final seller = json['seller'] as Map<String, dynamic>?;
  final category = json['category'] as Map<String, dynamic>?;
  return Listing(
    id: '${json['id']}',
    title: json['title'] as String,
    sellerName: (seller?['name'] as String?) ?? '',
    sellerId: seller == null ? null : '${seller['id']}',
    sellerAvatarUrl: Env.absoluteMediaUrl(seller?['profile_pic_url'] as String?) ?? '',
    imageUrl: Env.absoluteMediaUrl(json['image_url'] as String?) ?? '',
    // `discounted_price` is what is charged now (equal to `price` when no discount runs).
    price: double.tryParse('${json['discounted_price']}') ?? 0,
    rating: 0,
    reviewCount: 0,
    kind: ListingKind.product,
    categoryId: category == null ? null : '${category['id']}',
    subCategoryName: category?['name'] as String?,
  );
}
