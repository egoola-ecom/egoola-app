import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../domain/app_user.dart';
import 'api_auth_repository.dart';
import 'auth_repository.dart';
import 'mock_verification_service.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return ApiAuthRepository(ref.watch(dioProvider), ref.watch(secureStorageProvider));
});

final _verificationProvider = Provider<MockVerificationService>((ref) => MockVerificationService());

/// The signed-in buyer, or `null` for a guest.
class AuthNotifier extends Notifier<AppUser?> {
  @override
  AppUser? build() => null;

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  /// Loads the session saved on this device. Call once before the app starts.
  Future<void> restore() async {
    state = await _repository.restore();
  }

  /// Throws [AuthException] on failure.
  Future<void> login({String? phone, String? email, required String password, required bool staySignedIn}) async {
    state = await _repository.login(phone: phone, email: email, password: password, persist: staySignedIn);
  }

  /// Throws [AuthException] on failure. Success leaves the buyer signed in.
  Future<void> register(RegisterRequest request) async {
    state = await _repository.register(request);
  }

  Future<void> logout() async {
    await _repository.logout();
    state = null;
  }

  /// Keeps the signed-in snapshot (header name, avatar) in step with a saved
  /// profile.
  Future<void> applyProfile({String? name, String? address, String? profilePicUrl, bool clearProfilePic = false}) async {
    final user = state;
    if (user == null) return;
    final next = user.copyWith(fullName: name, address: address, profilePicUrl: profilePicUrl, clearProfilePic: clearProfilePic);
    state = next;
    await _repository.saveUser(next);
  }

  /// Called by the network layer when a token refresh fails.
  void sessionExpired() {
    state = null;
  }

  // ---- Not connected to the backend yet (no endpoints) --------------------

  String sendVerificationCode(String identifier) => ref.read(_verificationProvider).sendCode(identifier);

  bool checkVerificationCode(String identifier, String code) => ref.read(_verificationProvider).check(identifier, code);

  void resetPassword(String identifier, String newPassword) => ref.read(_verificationProvider).clear(identifier);
}

final authProvider = NotifierProvider<AuthNotifier, AppUser?>(AuthNotifier.new);

final isLoggedInProvider = Provider<bool>((ref) => ref.watch(authProvider) != null);
