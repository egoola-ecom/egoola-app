/// A seller's public page (`GET /public/sellers/{id}/`). Only a verified,
/// active seller has one.
class SellerProfile {
  const SellerProfile({
    required this.id,
    required this.name,
    required this.avatarUrl,
    required this.memberSince,
    required this.productCount,
    required this.gigCount,
    this.country,
    this.state,
    this.city,
    this.thana,
    this.business,
    this.contact,
    this.skills,
    this.education,
    this.experience,
  });

  final String id;
  final String name;
  final String avatarUrl;
  final DateTime? memberSince;
  final int productCount;
  final int gigCount;
  final String? country;
  final String? state;
  final String? city;
  final String? thana;

  /// `null` when the seller never filled in a business profile.
  final SellerBusiness? business;

  /// `null` when no public contact details exist; each entry is a present field only.
  final Map<String, String>? contact;
  final String? skills;
  final String? education;
  final String? experience;

  /// "Thana, City, State, Country" — only the parts that exist.
  String get locationText => [thana, city, state, country].whereType<String>().join(', ');
}

class SellerBusiness {
  const SellerBusiness({
    this.businessType,
    this.mainProduct,
    this.description,
    this.establishedYear,
    this.employeesRange,
  });

  final String? businessType;
  final String? mainProduct;
  final String? description;
  final String? establishedYear;
  final String? employeesRange;
}
