import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/endpoints.dart';
import '../domain/buyer_profile.dart';

/// A failed profile call: per-field messages and/or one banner message.
class ProfileException implements Exception {
  const ProfileException({this.fields = const {}, this.message});

  final Map<String, String> fields;
  final String? message;

  @override
  String toString() => message ?? fields.toString();
}

abstract class ProfileRepository {
  Future<BuyerProfile> fetch();

  /// Sends only the keys in [patch].
  Future<BuyerProfile> update(Map<String, dynamic> patch);

  Future<BuyerProfile> setAvatar(XFile image);

  Future<BuyerProfile> removeAvatar();

  Future<void> changePassword({required String current, required String next});
}

class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this._dio);

  final Dio _dio;

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  @override
  Future<BuyerProfile> fetch() => _guard(() async {
        final r = await _dio.get<Map<String, dynamic>>(Endpoints.buyer.me.root);
        return BuyerProfile.fromJson(r.data!);
      });

  @override
  Future<BuyerProfile> update(Map<String, dynamic> patch) => _guard(() async {
        final r = await _dio.patch<Map<String, dynamic>>(Endpoints.buyer.me.root, data: patch);
        return BuyerProfile.fromJson(r.data!);
      });

  @override
  Future<BuyerProfile> setAvatar(XFile image) => _guard(() async {
        final form = FormData.fromMap({
          'image': MultipartFile.fromBytes(await image.readAsBytes(), filename: image.name),
        });
        final r = await _dio.post<Map<String, dynamic>>(Endpoints.buyer.me.avatar, data: form);
        return BuyerProfile.fromJson(r.data!);
      });

  @override
  Future<BuyerProfile> removeAvatar() => _guard(() async {
        final r = await _dio.delete<Map<String, dynamic>>(Endpoints.buyer.me.avatar);
        return BuyerProfile.fromJson(r.data!);
      });

  @override
  Future<void> changePassword({required String current, required String next}) => _guard(() async {
        await _dio.post<void>(
          Endpoints.buyer.me.changePassword,
          data: {'current_password': current, 'new_password': next},
        );
      });

  ProfileException _toException(DioException e) {
    final data = e.response?.data;
    final status = e.response?.statusCode;
    if (data is Map && status != null) {
      final detail = data['detail'];
      if (detail is String) return ProfileException(message: detail);
      final fields = <String, String>{};
      data.forEach((k, v) => fields['$k'] = v is List ? v.join(' ') : '$v');
      if (fields.isNotEmpty) return ProfileException(fields: fields);
    }
    if (data is String && data.isNotEmpty && status == 400) return ProfileException(message: data);
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const ProfileException(message: 'Could not reach the server. Check your connection and try again.');
    }
    return const ProfileException(message: 'Something went wrong. Please try again.');
  }
}
