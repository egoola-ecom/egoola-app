import 'package:dio/dio.dart';

import '../../../core/network/endpoints.dart';
import '../domain/order.dart';

/// A rejected order call, already turned into words the buyer can read.
class OrderException implements Exception {
  const OrderException(this.message, {this.notFound = false});

  final String message;

  /// The order doesn't exist or isn't this buyer's (`404`).
  final bool notFound;

  @override
  String toString() => message;
}

abstract class OrderRepository {
  /// Active payment methods. Never hardcode an id — the database picks it.
  Future<List<PaymentGateway>> fetchGateways();

  /// Checks one cart out into an order with one call. [CheckoutResult.redirectUrl]
  /// is only set when the chosen gateway needs the buyer sent off-site to pay
  /// (e.g. bKash) — null for Cash on Delivery.
  Future<CheckoutResult> checkout({required int cartId, required int addressId, required int gatewayId});

  Future<OrderPage> fetchOrders({String? type, int page = 1, int pageSize = 10});

  Future<OrderDetail> fetchOrder(int id);

  Future<OrderDetail> cancel(int id, {String? reason});

  /// "Pay now" — a brand-new payment attempt on an existing order, whether
  /// it's the same gateway again after a failure or switching to a different
  /// one (e.g. Cash on Delivery). The returned redirect URL is set only when
  /// the chosen gateway needs the buyer sent off-site; null for Cash on
  /// Delivery.
  Future<String?> payOrder(int id, int gatewayId);
}

class CheckoutResult {
  const CheckoutResult({required this.order, required this.redirectUrl});

  final OrderDetail order;
  final String? redirectUrl;
}

class ApiOrderRepository implements OrderRepository {
  ApiOrderRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<PaymentGateway>> fetchGateways() async {
    final response = await _dio.get<List<dynamic>>(Endpoints.public.paymentGateways);
    return [
      for (final raw in response.data ?? const [])
        PaymentGateway(id: (raw as Map<String, dynamic>)['id'] as int, name: raw['name'] as String, slug: raw['slug'] as String? ?? ''),
    ];
  }

  @override
  Future<CheckoutResult> checkout({required int cartId, required int addressId, required int gatewayId}) async {
    final data = await _guard(
      () => _dio.post<Map<String, dynamic>>(
        Endpoints.buyer.orders.list,
        data: {'cart': cartId, 'address': addressId, 'payment_gateway': gatewayId},
      ),
    );
    return CheckoutResult(order: orderDetailFromJson(data), redirectUrl: data['redirect_url'] as String?);
  }

  @override
  Future<String?> payOrder(int id, int gatewayId) async {
    final data = await _guard(
      () => _dio.post<Map<String, dynamic>>(
        '${Endpoints.buyer.orders.detail(id)}pay/',
        data: {'payment_gateway': gatewayId},
      ),
    );
    return data['redirect_url'] as String?;
  }

  @override
  Future<OrderPage> fetchOrders({String? type, int page = 1, int pageSize = 10}) async {
    final data = await _guard(
      () => _dio.get<Map<String, dynamic>>(
        Endpoints.buyer.orders.list,
        queryParameters: {'page': page, 'page_size': pageSize, 'order_type': ?type},
      ),
    );
    return OrderPage(
      results: [for (final raw in (data['results'] as List? ?? const [])) orderSummaryFromJson(raw as Map<String, dynamic>)],
      count: data['count'] as int? ?? 0,
      page: data['page'] as int? ?? page,
      totalPages: data['total_pages'] as int? ?? 1,
    );
  }

  @override
  Future<OrderDetail> fetchOrder(int id) async {
    final data = await _guard(() => _dio.get<Map<String, dynamic>>(Endpoints.buyer.orders.detail(id)));
    return orderDetailFromJson(data);
  }

  @override
  Future<OrderDetail> cancel(int id, {String? reason}) async {
    final trimmed = reason?.trim();
    final data = await _guard(
      () => _dio.patch<Map<String, dynamic>>(
        Endpoints.buyer.orders.detail(id),
        data: {'status': 'cancelled', if (trimmed != null && trimmed.isNotEmpty) 'reason': trimmed},
      ),
    );
    return orderDetailFromJson(data);
  }

  Future<Map<String, dynamic>> _guard(Future<Response<Map<String, dynamic>>> Function() call) async {
    try {
      return (await call()).data ?? const {};
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final body = e.response?.data;
      if (status == 404) throw const OrderException("We couldn't find that order.", notFound: true);
      if (status == 400 && body is Map) {
        final messages = <String>[];
        body.forEach((key, value) {
          final text = value is List ? value.map((m) => '$m').join(' ') : '$value';
          if (text.isNotEmpty) messages.add(_friendly('$key', text));
        });
        if (messages.isNotEmpty) throw OrderException(messages.join('\n'));
      }
      rethrow;
    }
  }

  /// The server answers a cart or address it can't find (not yours, or a cart
  /// already checked out and closed) with a raw `Invalid pk … does not
  /// exist.` Say what it means.
  String _friendly(String field, String message) {
    if (!RegExp('invalid pk|does not exist', caseSensitive: false).hasMatch(message)) return message;
    return switch (field) {
      'cart' => 'This cart was already checked out, or it no longer exists. Check My orders.',
      'address' => 'That address is no longer available. Choose another one.',
      'payment_gateway' => 'That payment method is not available. Reload and try again.',
      _ => message,
    };
  }
}
