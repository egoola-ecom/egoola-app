import 'dart:convert';

import '../../../core/constants/env.dart';

/// The signed-in buyer, as the auth API describes them. Pure data model, no
/// Flutter imports.
class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.phone,
    this.email,
    this.profilePicUrl,
    this.address,
  });

  final String id;
  final String fullName;

  /// The buyer's mobile number — also their login.
  final String phone;
  final String? email;
  final String? profilePicUrl;
  final String? address;

  /// Shown read-only as "Your User ID" / "Username" on account screens.
  String get identifier => phone;

  AppUser copyWith({String? fullName, String? address, String? profilePicUrl, bool clearProfilePic = false}) => AppUser(
        id: id,
        fullName: fullName ?? this.fullName,
        phone: phone,
        email: email,
        profilePicUrl: clearProfilePic ? null : (profilePicUrl ?? this.profilePicUrl),
        address: address ?? this.address,
      );

  /// Builds a user from a login or registration response (the registration
  /// one carries the full profile; login only id, name, phone and email).
  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: '${json['id']}',
        fullName: (json['name'] as String?) ?? '',
        phone: (json['phone'] as String?) ?? '',
        email: json['email'] as String?,
        profilePicUrl: Env.absoluteMediaUrl(json['profile_pic_url'] as String?),
        address: json['address_line'] as String?,
      );

  String toJsonString() => jsonEncode({
        'id': id,
        'name': fullName,
        'phone': phone,
        'email': email,
        'profile_pic_url': profilePicUrl,
        'address_line': address,
      });
}
