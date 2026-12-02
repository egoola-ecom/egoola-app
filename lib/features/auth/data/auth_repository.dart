import 'package:image_picker/image_picker.dart';

import '../domain/app_user.dart';

/// Everything a registration can carry. Only [name], [phone] and [password]
/// are required; any optional field left `null` is omitted from the request
/// (an empty `email` is not the same thing as no `email`).
class RegisterRequest {
  const RegisterRequest({
    required this.name,
    required this.phone,
    required this.password,
    this.email,
    this.addressLine,
    this.countryId,
    this.stateId,
    this.cityId,
    this.thanaId,
    this.photo,
  });

  final String name;
  final String phone;
  final String password;
  final String? email;
  final String? addressLine;
  final int? countryId;
  final int? stateId;
  final int? cityId;
  final int? thanaId;

  /// When present, the request is sent as multipart.
  final XFile? photo;
}

/// A failed auth call, already split the way the screens need it.
class AuthException implements Exception {
  const AuthException({this.message, this.fieldErrors = const {}});

  /// One banner-level message (login `401`, network trouble…), or `null`
  /// when the server answered with per-field errors only.
  final String? message;

  /// Server field name → its messages, e.g. `{'phone': ['…already exists.']}`.
  final Map<String, List<String>> fieldErrors;

  @override
  String toString() => message ?? fieldErrors.toString();
}

/// Contract for buyer authentication against `/auth/buyer/…`.
abstract class AuthRepository {
  /// The session saved on this device, or `null`.
  Future<AppUser?> restore();

  /// Send exactly one of [phone]/[email]. [persist] keeps the session across
  /// app restarts ("Stay Signed In").
  Future<AppUser> login({String? phone, String? email, required String password, required bool persist});

  /// Registration signs the buyer in too — there is no second login step.
  Future<AppUser> register(RegisterRequest request);

  /// Updates the saved snapshot after a profile edit.
  Future<void> saveUser(AppUser user);

  Future<void> logout();
}
