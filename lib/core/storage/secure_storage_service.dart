import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Holds the buyer's JWT pair and a snapshot of the signed-in profile.
///
/// Tokens always live in memory for the running session. They are also
/// written to [FlutterSecureStorage] only when the buyer chose to stay
/// signed in, so an unchecked "Stay Signed In" ends with the app process.
class SecureStorageService {
  SecureStorageService(this._storage);

  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'buyer_access_token';
  static const _refreshTokenKey = 'buyer_refresh_token';
  static const _userKey = 'buyer_user';

  String? _access;
  String? _refresh;
  bool _persist = true;

  /// Loads a previously persisted session into memory. Returns the stored
  /// profile JSON, or `null` when nothing (complete) was stored.
  Future<String?> restore() async {
    final access = await _storage.read(key: _accessTokenKey);
    final refresh = await _storage.read(key: _refreshTokenKey);
    final user = await _storage.read(key: _userKey);
    if (access == null || refresh == null || user == null) return null;
    _access = access;
    _refresh = refresh;
    _persist = true;
    return user;
  }

  /// Starts a session after login/registration.
  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required String userJson,
    required bool persist,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
    _persist = persist;
    if (!persist) {
      await _deleteAll();
      return;
    }
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
    await _storage.write(key: _userKey, value: userJson);
  }

  /// Replaces the token pair after a refresh (refresh tokens rotate).
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    _access = accessToken;
    _refresh = refreshToken;
    if (!_persist) return;
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  /// Updates the stored profile snapshot, if this session is persisted.
  Future<void> saveUser(String userJson) async {
    if (_persist) await _storage.write(key: _userKey, value: userJson);
  }

  Future<String?> get accessToken async => _access;

  Future<String?> get refreshToken async => _refresh;

  Future<void> clearTokens() async {
    _access = null;
    _refresh = null;
    await _deleteAll();
  }

  Future<void> _deleteAll() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _userKey);
  }
}

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService(const FlutterSecureStorage());
});
