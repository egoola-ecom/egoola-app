import 'package:dio/dio.dart';

import '../../../core/network/endpoints.dart';
import '../domain/buyer_address.dart';

/// A rejected address call. [fields] holds the server's per-field messages
/// (`{"city": ["This city does not belong to the selected state."]}`) so the
/// form can show each under the right input; [message] is anything that has
/// no field.
class AddressException implements Exception {
  const AddressException({this.fields = const {}, this.message});

  final Map<String, String> fields;
  final String? message;

  @override
  String toString() => message ?? fields.values.join('\n');
}

abstract class AddressRepository {
  /// Every saved address, newest first. Not paged.
  Future<List<BuyerAddress>> fetchAll();

  Future<BuyerAddress> create(Map<String, dynamic> body);

  /// Partial: only the keys in [body] change.
  Future<BuyerAddress> update(int id, Map<String, dynamic> body);

  Future<void> delete(int id);
}

class ApiAddressRepository implements AddressRepository {
  ApiAddressRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<BuyerAddress>> fetchAll() async {
    final response = await _dio.get<List<dynamic>>(Endpoints.buyer.addresses.list);
    return [for (final raw in response.data ?? const []) BuyerAddress.fromJson(raw as Map<String, dynamic>)];
  }

  @override
  Future<BuyerAddress> create(Map<String, dynamic> body) async {
    final data = await _guard(() => _dio.post<Map<String, dynamic>>(Endpoints.buyer.addresses.list, data: body));
    return BuyerAddress.fromJson(data);
  }

  @override
  Future<BuyerAddress> update(int id, Map<String, dynamic> body) async {
    final data = await _guard(() => _dio.patch<Map<String, dynamic>>(Endpoints.buyer.addresses.detail('$id'), data: body));
    return BuyerAddress.fromJson(data);
  }

  @override
  Future<void> delete(int id) async {
    await _guard(() => _dio.delete<dynamic>(Endpoints.buyer.addresses.detail('$id')));
  }

  Future<Map<String, dynamic>> _guard(Future<Response<dynamic>> Function() call) async {
    try {
      final data = (await call()).data;
      return data is Map<String, dynamic> ? data : const {};
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final body = e.response?.data;
      if (status == 404) {
        throw const AddressException(message: "We couldn't find that address. It may already be deleted.");
      }
      if (status == 400 && body is Map) {
        final fields = <String, String>{};
        String? general;
        body.forEach((key, value) {
          final text = value is List ? value.map((m) => '$m').join(' ') : '$value';
          if (key == 'detail' || key == 'non_field_errors') {
            general = text;
          } else {
            fields['$key'] = text;
          }
        });
        throw AddressException(fields: fields, message: general);
      }
      rethrow;
    }
  }
}
