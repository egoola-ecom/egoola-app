import 'package:dio/dio.dart';

import '../../../core/constants/env.dart';
import '../../../core/network/endpoints.dart';
import '../domain/cart.dart';

/// A rejected cart call (stock, wrong field, invisible listing…), already
/// flattened to a message the buyer can read.
class CartException implements Exception {
  const CartException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Contract for the buyer's carts (`/buyer/cart/…`). A buyer has one active
/// cart per (type, seller), never a single global one.
abstract class CartRepository {
  Future<CartSummary> fetchSummary();

  /// One cart: [sellerId]'s, `'0'` for the admin-owned cart, or — when
  /// `null` — the one touched most recently. `null` when none exists.
  Future<Cart?> fetchCart({required String type, String? sellerId});

  /// Products need [qty]; gigs need [duration] (never both).
  Future<void> addItem({required String listingId, required String skuId, int? qty, int? duration});

  /// Replaces (does not add to) the line's value.
  Future<void> updateItem(String itemId, {int? qty, int? duration});

  Future<void> removeItem(String itemId);

  Future<void> clear({required String type, String? sellerId});
}

class ApiCartRepository implements CartRepository {
  ApiCartRepository(this._dio);

  final Dio _dio;

  Map<String, dynamic> _query(String type, String? sellerId) => {'type': type, 'seller': ?sellerId};

  @override
  Future<CartSummary> fetchSummary() async {
    final data = await _guard(() => _dio.get<Map<String, dynamic>>(Endpoints.buyer.cart.summary));
    return CartSummary(
      itemCount: data!['item_count'] as int? ?? 0,
      carts: [
        for (final raw in (data['carts'] as List? ?? const []))
          CartSummaryRow(
            id: '${(raw as Map<String, dynamic>)['id']}',
            type: raw['cart_type'] as String,
            seller: _seller(raw['seller']),
            itemCount: raw['item_count'] as int? ?? 0,
            subtotal: double.tryParse('${raw['subtotal']}') ?? 0,
          ),
      ],
    );
  }

  @override
  Future<Cart?> fetchCart({required String type, String? sellerId}) async {
    // No cart is `null` with `200`, not a 404.
    final data = await _guard(
      () => _dio.get<Map<String, dynamic>>(Endpoints.buyer.cart.root, queryParameters: _query(type, sellerId)),
    );
    if (data == null) return null;
    return Cart(
      id: '${data['id']}',
      type: data['cart_type'] as String,
      seller: _seller(data['seller']),
      items: [for (final raw in (data['items'] as List? ?? const [])) _line(raw as Map<String, dynamic>)],
      subtotal: double.tryParse('${data['subtotal']}') ?? 0,
    );
  }

  @override
  Future<void> addItem({required String listingId, required String skuId, int? qty, int? duration}) async {
    await _guard(
      () => _dio.post<Map<String, dynamic>>(
        Endpoints.buyer.cart.items.list,
        data: {'listing': int.parse(listingId), 'listing_sku': int.parse(skuId), 'qty': ?qty, 'duration': ?duration},
      ),
    );
  }

  @override
  Future<void> updateItem(String itemId, {int? qty, int? duration}) async {
    await _guard(
      () => _dio.patch<Map<String, dynamic>>(
        Endpoints.buyer.cart.items.detail(itemId),
        data: {'qty': ?qty, 'duration': ?duration},
      ),
    );
  }

  @override
  Future<void> removeItem(String itemId) async {
    await _guard(() => _dio.delete<Map<String, dynamic>>(Endpoints.buyer.cart.items.detail(itemId)));
  }

  @override
  Future<void> clear({required String type, String? sellerId}) async {
    await _guard(
      () => _dio.delete<Map<String, dynamic>>(Endpoints.buyer.cart.root, queryParameters: _query(type, sellerId)),
    );
  }

  CartSeller? _seller(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    return CartSeller(
      id: '${raw['id']}',
      name: (raw['name'] as String?) ?? '',
      avatarUrl: Env.absoluteMediaUrl(raw['profile_pic_url'] as String?) ?? '',
    );
  }

  CartLine _line(Map<String, dynamic> raw) {
    final listing = raw['listing'] as Map<String, dynamic>;
    final sku = raw['listing_sku'] as Map<String, dynamic>;
    return CartLine(
      id: '${raw['id']}',
      listingId: '${listing['id']}',
      title: listing['title'] as String,
      imageUrl: Env.absoluteMediaUrl(listing['image_url'] as String?) ?? '',
      isService: listing['catalog_type'] == 'service',
      skuId: '${sku['id']}',
      skuCode: sku['sku'] as String?,
      priceType: sku['price_type'] as String?,
      qty: raw['qty'] as int?,
      duration: raw['duration'] as int?,
      color: raw['color'] as String?,
      size: raw['size'] as String?,
      unitPrice: double.tryParse('${raw['unit_price']}') ?? 0,
      lineSubtotal: double.tryParse('${raw['line_subtotal']}') ?? 0,
      available: raw['available'] as bool? ?? true,
    );
  }

  /// Runs [call], returning its body (or `null` for an empty/`null` body),
  /// and turns a `400 {"field": ["msg"]}` into a [CartException].
  Future<Map<String, dynamic>?> _guard(Future<Response<Map<String, dynamic>>> Function() call) async {
    try {
      final data = (await call()).data;
      return data is Map<String, dynamic> ? data : null;
    } on DioException catch (e) {
      final body = e.response?.data;
      if (e.response?.statusCode == 400 && body is Map) {
        final messages = <String>[
          for (final value in body.values) ...(value is List ? value.map((m) => '$m') : ['$value']),
        ];
        if (messages.isNotEmpty) throw CartException(messages.join('\n'));
      }
      if (e.response?.statusCode == 404 && body is Map && body['detail'] is String) {
        throw CartException(body['detail'] as String);
      }
      rethrow;
    }
  }
}
