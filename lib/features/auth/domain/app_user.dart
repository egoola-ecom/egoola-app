import 'contact_info.dart';

/// The signed-in buyer. Pure data model, no Flutter imports — same shape a
/// future `/api/v1/me` response would decode into.
class AppUser {
  const AppUser({
    required this.id,
    required this.identifier,
    required this.password,
    required this.fullName,
    required this.mobileNumber,
    required this.district,
    required this.thana,
    required this.address,
    this.contact = const ContactInfo(),
  });

  /// The phone or email the account was verified with — shown read-only as
  /// "Your User ID" / "Username" throughout production's account screens.
  final String identifier;

  /// Kept only so mock sign-in/change-password can check it against what
  /// the buyer types — a real backend would never hand this back to the
  /// client.
  final String password;

  final String fullName;
  final String mobileNumber;
  final String district;
  final String thana;
  final String address;
  final String id;
  final ContactInfo contact;

  AppUser copyWith({
    String? password,
    String? fullName,
    String? mobileNumber,
    String? district,
    String? thana,
    String? address,
    ContactInfo? contact,
  }) {
    return AppUser(
      id: id,
      identifier: identifier,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      district: district ?? this.district,
      thana: thana ?? this.thana,
      address: address ?? this.address,
      contact: contact ?? this.contact,
    );
  }
}
