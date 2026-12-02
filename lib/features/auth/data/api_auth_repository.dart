import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/network/endpoints.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../domain/app_user.dart';
import 'auth_repository.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._dio, this._storage);

  final Dio _dio;
  final SecureStorageService _storage;

  @override
  Future<AppUser?> restore() async {
    final json = await _storage.restore();
    if (json == null) return null;
    try {
      return AppUser.fromJson(Map<String, dynamic>.from(_decode(json)));
    } catch (_) {
      await _storage.clearTokens();
      return null;
    }
  }

  Map<dynamic, dynamic> _decode(String json) => jsonDecode(json) as Map<dynamic, dynamic>;

  @override
  Future<AppUser> login({String? phone, String? email, required String password, required bool persist}) {
    return _authenticate(
      () => _dio.post<Map<String, dynamic>>(
        Endpoints.auth.loginBuyer,
        data: {
          'phone': ?phone,
          'email': ?email,
          'password': password,
        },
      ),
      persist: persist,
    );
  }

  @override
  Future<AppUser> register(RegisterRequest r) {
    final fields = <String, dynamic>{
      'name': r.name,
      'phone': r.phone,
      'password': r.password,
      if (r.email != null) 'email': r.email,
      if (r.addressLine != null) 'address_line': r.addressLine,
      if (r.countryId != null) 'country': r.countryId,
      if (r.stateId != null) 'state': r.stateId,
      if (r.cityId != null) 'city': r.cityId,
      if (r.thanaId != null) 'thana': r.thanaId,
    };
    return _authenticate(
      () async {
        final Object body;
        if (r.photo != null) {
          // A photo needs multipart; without one it stays plain JSON.
          body = FormData.fromMap({
            ...fields,
            'profile_pic': MultipartFile.fromBytes(await r.photo!.readAsBytes(), filename: r.photo!.name),
          });
        } else {
          body = fields;
        }
        return _dio.post<Map<String, dynamic>>(Endpoints.auth.registerBuyer, data: body);
      },
      persist: true,
    );
  }

  Future<AppUser> _authenticate(Future<Response<Map<String, dynamic>>> Function() call, {required bool persist}) async {
    try {
      final data = (await call()).data!;
      final user = AppUser.fromJson(data);
      await _storage.saveSession(
        accessToken: data['access'] as String,
        refreshToken: data['refresh'] as String,
        userJson: user.toJsonString(),
        persist: persist,
      );
      return user;
    } on DioException catch (e) {
      throw _toAuthException(e);
    }
  }

  @override
  Future<void> saveUser(AppUser user) => _storage.saveUser(user.toJsonString());

  @override
  Future<void> logout() => _storage.clearTokens();

  AuthException _toAuthException(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;
    if (data is Map && status != null) {
      // `{"detail": "…"}` is a banner message; any other key is a field error.
      final detail = data['detail'];
      if (detail is String) return AuthException(message: detail);
      final fields = <String, List<String>>{};
      data.forEach((key, value) {
        fields['$key'] = value is List ? [for (final m in value) '$m'] : ['$value'];
      });
      if (fields.isNotEmpty) return AuthException(fieldErrors: fields);
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const AuthException(message: 'Could not reach the server. Check your connection and try again.');
    }
    return const AuthException(message: 'Something went wrong. Please try again.');
  }
}
