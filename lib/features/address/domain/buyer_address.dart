/// One saved delivery address (`/buyer/addresses/`). The place names come
/// from the server beside each id, so a saved address renders without any
/// geography lookup.
class BuyerAddress {
  const BuyerAddress({
    required this.id,
    required this.name,
    required this.phone,
    required this.addressLine1,
    required this.countryId,
    required this.stateId,
    required this.cityId,
    required this.thanaId,
    this.addressLine2,
    this.zip,
    this.countryName,
    this.stateName,
    this.cityName,
    this.thanaName,
  });

  final int id;
  final String name;
  final String phone;
  final String addressLine1;
  final String? addressLine2;
  final String? zip;
  final int countryId;
  final int stateId;
  final int cityId;
  final int thanaId;
  final String? countryName;
  final String? stateName;
  final String? cityName;
  final String? thanaName;

  /// "Thana, City, State, Country" from whichever names the server sent.
  String get placeText => [thanaName, cityName, stateName, countryName].whereType<String>().where((s) => s.isNotEmpty).join(', ');

  /// "Line 1, Line 2" — line 2 only when there is one.
  String get lines => [addressLine1, addressLine2].whereType<String>().where((s) => s.isNotEmpty).join(', ');

  factory BuyerAddress.fromJson(Map<String, dynamic> json) => BuyerAddress(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        addressLine1: json['address_line1'] as String? ?? '',
        addressLine2: json['address_line2'] as String?,
        zip: json['zip'] as String?,
        countryId: json['country'] as int,
        stateId: json['state'] as int,
        cityId: json['city'] as int,
        thanaId: json['thana'] as int,
        countryName: json['country_name'] as String?,
        stateName: json['state_name'] as String?,
        cityName: json['city_name'] as String?,
        thanaName: json['thana_name'] as String?,
      );
}
