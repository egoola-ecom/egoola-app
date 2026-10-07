import 'dart:math';

import '../domain/app_user.dart';
import '../domain/contact_info.dart';
import 'auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  final _random = Random();
  int _nextId = 2;

  /// Seeded so Sign In has something to log into without registering first.
  final List<AppUser> _users = [
    const AppUser(
      id: 'user_1',
      identifier: 'demo@egoola.com',
      password: 'password123',
      fullName: 'Demo Buyer',
      mobileNumber: '01712345678',
      district: 'Dhaka',
      thana: 'Mirpur',
      address: 'House 12, Road 5, Mirpur',
    ),
  ];

  final Map<String, String> _pendingCodes = {};

  AppUser? _currentUser;

  @override
  AppUser? get currentUser => _currentUser;

  @override
  String sendVerificationCode(String identifier) {
    final code = (100000 + _random.nextInt(900000)).toString();
    _pendingCodes[identifier] = code;
    return code;
  }

  @override
  bool checkVerificationCode(String identifier, String code) {
    return _pendingCodes[identifier] == code;
  }

  @override
  AppUser register({
    required String identifier,
    required String fullName,
    required String mobileNumber,
    required String district,
    required String thana,
    required String address,
    required String password,
  }) {
    final user = AppUser(
      id: 'user_${_nextId++}',
      identifier: identifier,
      password: password,
      fullName: fullName,
      mobileNumber: mobileNumber,
      district: district,
      thana: thana,
      address: address,
    );
    _users.add(user);
    _pendingCodes.remove(identifier);
    _currentUser = user;
    return user;
  }

  @override
  AppUser? login(String identifier, String password) {
    for (final user in _users) {
      if (user.identifier == identifier && user.password == password) {
        _currentUser = user;
        return user;
      }
    }
    return null;
  }

  @override
  void logout() => _currentUser = null;

  @override
  void resetPassword(String identifier, String newPassword) {
    final index = _users.indexWhere((user) => user.identifier == identifier);
    if (index == -1) return;
    _users[index] = _users[index].copyWith(password: newPassword);
    _pendingCodes.remove(identifier);
  }

  @override
  bool changePassword(String oldPassword, String newPassword) {
    final user = _currentUser;
    if (user == null || user.password != oldPassword) return false;
    final updated = user.copyWith(password: newPassword);
    _currentUser = updated;
    _replace(updated);
    return true;
  }

  @override
  void updateContactInfo(ContactInfo contact) {
    final user = _currentUser;
    if (user == null) return;
    final updated = user.copyWith(contact: contact);
    _currentUser = updated;
    _replace(updated);
  }

  void _replace(AppUser user) {
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index != -1) _users[index] = user;
  }
}
