import '../../../core/constants/env.dart';

/// The signed-in buyer's own profile (`GET /buyer/me/`).
class BuyerProfile {
  const BuyerProfile({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.profilePicUrl,
    this.description,
    this.addressLine,
    this.countryId,
    this.stateId,
    this.cityId,
    this.thanaId,
    this.skills,
    this.experiences,
    this.interests,
    this.educations,
    this.walletBalance,
    this.emailVerified = false,
    this.phoneVerified = false,
  });

  final int id;
  final String name;
  final String phone;
  final String? email;
  final String? profilePicUrl;
  final String? description;
  final String? addressLine;
  final int? countryId;
  final int? stateId;
  final int? cityId;
  final int? thanaId;

  /// Free-form JSON on the server: usually a list of strings, but anything
  /// goes, so keep the raw value and let [freeFormLines] decide.
  final Object? skills;
  final Object? experiences;
  final Object? interests;
  final Object? educations;
  final String? walletBalance;
  final bool emailVerified;
  final bool phoneVerified;

  factory BuyerProfile.fromJson(Map<String, dynamic> j) => BuyerProfile(
        id: j['id'] as int,
        name: (j['name'] as String?) ?? '',
        phone: (j['phone'] as String?) ?? '',
        email: j['email'] as String?,
        profilePicUrl: Env.absoluteMediaUrl(j['profile_pic_url'] as String?),
        description: j['description'] as String?,
        addressLine: j['address_line'] as String?,
        countryId: j['country'] as int?,
        stateId: j['state'] as int?,
        cityId: j['city'] as int?,
        thanaId: j['thana'] as int?,
        skills: j['skills'],
        experiences: j['experiences'],
        interests: j['interests'],
        educations: j['educations'],
        walletBalance: j['wallet_balance']?.toString(),
        emailVerified: j['email_verified_at'] != null,
        phoneVerified: j['phone_verified_at'] != null,
      );
}

/// One entry per line for the editable text box, or `null` when the stored
/// value is not a plain list of strings (or a string) and so cannot be edited
/// as text without losing data.
String? freeFormLines(Object? value) {
  if (value == null) return '';
  if (value is String) return value;
  if (value is List && value.every((e) => e is String)) return value.join('\n');
  return null;
}

/// Text box content back to the list the server stores.
List<String> parseFreeFormLines(String text) => [
      for (final line in text.split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ];
