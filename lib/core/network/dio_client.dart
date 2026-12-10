import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/auth_providers.dart';
import '../constants/env.dart';
import '../storage/secure_storage_service.dart';
import 'endpoints.dart';

/// Attaches the buyer's JWT access token to every outgoing request and, on a
/// `401`, tries one refresh-and-retry before giving up (per the auth brief):
/// refresh tokens rotate, so the new pair is saved each time. If the refresh
/// itself fails, the session is cleared and [onSessionExpired] runs.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage, this._dio, this._onSessionExpired);

  final SecureStorageService _storage;
  final Dio _dio;
  final void Function() _onSessionExpired;

  /// One refresh at a time — concurrent 401s wait on the same call.
  Completer<bool>? _refreshing;

  static const _retriedKey = 'auth_retried';

  bool _isAuthCall(RequestOptions o) => o.path.startsWith('/auth/');

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.accessToken;
    if (token != null && !_isAuthCall(options)) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    final unauthorized = err.response?.statusCode == 401;
    if (!unauthorized || _isAuthCall(request) || request.extra[_retriedKey] == true) {
      return handler.next(err);
    }
    // No session (a guest hitting a protected call): nothing to refresh.
    if (await _storage.refreshToken == null) return handler.next(err);

    final refreshed = await _refresh();
    if (!refreshed) {
      await _storage.clearTokens();
      _onSessionExpired();
      return handler.next(err);
    }

    try {
      final token = await _storage.accessToken;
      request.extra[_retriedKey] = true;
      request.headers['Authorization'] = 'Bearer $token';
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<bool> _refresh() {
    final inFlight = _refreshing;
    if (inFlight != null) return inFlight.future;
    final completer = _refreshing = Completer<bool>();
    () async {
      try {
        final refresh = await _storage.refreshToken;
        if (refresh == null) return completer.complete(false);
        // A bare client: this call must not run through this interceptor.
        final response = await Dio(BaseOptions(baseUrl: Env.apiBaseUrl)).post<Map<String, dynamic>>(
          Endpoints.auth.refresh,
          data: {'refresh': refresh},
        );
        final data = response.data!;
        await _storage.saveTokens(
          accessToken: data['access'] as String,
          refreshToken: (data['refresh'] as String?) ?? refresh,
        );
        completer.complete(true);
      } catch (_) {
        completer.complete(false);
      } finally {
        _refreshing = null;
      }
    }();
    return completer.future;
  }
}

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  dio.interceptors.add(
    AuthInterceptor(ref.read(secureStorageProvider), dio, () => ref.read(authProvider.notifier).sessionExpired()),
  );
  return dio;
});

/// egoola-chat-service (NestJS) — a separate backend, same JWT. A token
/// refresh (if one is ever needed) still goes to egoola-server, same as
/// [dioProvider]'s own `AuthInterceptor._refresh` — only the request this
/// client actually sends goes to the chat service.
final chatDioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.chatApiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  dio.interceptors.add(
    AuthInterceptor(ref.read(secureStorageProvider), dio, () => ref.read(authProvider.notifier).sessionExpired()),
  );
  return dio;
});
