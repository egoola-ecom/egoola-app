import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_user.dart';
import '../domain/contact_info.dart';
import 'auth_repository.dart';
import 'mock_auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => MockAuthRepository());

/// The signed-in buyer, or `null` for a guest.
class AuthNotifier extends Notifier<AppUser?> {
  late final AuthRepository _repository;

  @override
  AppUser? build() {
    _repository = ref.watch(authRepositoryProvider);
    return _repository.currentUser;
  }

  String sendVerificationCode(String identifier) => _repository.sendVerificationCode(identifier);

  bool checkVerificationCode(String identifier, String code) => _repository.checkVerificationCode(identifier, code);

  AppUser register({
    required String identifier,
    required String fullName,
    required String mobileNumber,
    required String district,
    required String thana,
    required String address,
    required String password,
  }) {
    final user = _repository.register(
      identifier: identifier,
      fullName: fullName,
      mobileNumber: mobileNumber,
      district: district,
      thana: thana,
      address: address,
      password: password,
    );
    state = user;
    return user;
  }

  bool login(String identifier, String password) {
    final user = _repository.login(identifier, password);
    if (user == null) return false;
    state = user;
    return true;
  }

  void logout() {
    _repository.logout();
    state = null;
  }

  void resetPassword(String identifier, String newPassword) => _repository.resetPassword(identifier, newPassword);

  bool changePassword(String oldPassword, String newPassword) {
    final success = _repository.changePassword(oldPassword, newPassword);
    if (success) state = _repository.currentUser;
    return success;
  }

  void updateContactInfo(ContactInfo contact) {
    _repository.updateContactInfo(contact);
    state = _repository.currentUser;
  }
}

final authProvider = NotifierProvider<AuthNotifier, AppUser?>(AuthNotifier.new);

final isLoggedInProvider = Provider<bool>((ref) => ref.watch(authProvider) != null);
