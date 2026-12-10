import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/buyer_address.dart';
import 'address_repository.dart';
import 'full_geography_repository.dart';

final addressRepositoryProvider = Provider<AddressRepository>((ref) => ApiAddressRepository(ref.watch(dioProvider)));

final fullGeographyRepositoryProvider =
    Provider<FullGeographyRepository>((ref) => ApiFullGeographyRepository(ref.watch(dioProvider)));

/// Every country, for the address form's first dropdown.
final countryOptionsProvider = FutureProvider.autoDispose<List<GeoOption>>((ref) {
  return ref.watch(fullGeographyRepositoryProvider).fetchCountries();
});

/// States of [countryId] — empty until a country is picked.
final stateOptionsProvider = FutureProvider.autoDispose.family<List<GeoOption>, int>((ref, countryId) {
  return ref.watch(fullGeographyRepositoryProvider).fetchStates(countryId);
});

/// Cities of a (country, state) pair.
final cityOptionsProvider =
    FutureProvider.autoDispose.family<List<GeoOption>, ({int countryId, int stateId})>((ref, key) {
  return ref.watch(fullGeographyRepositoryProvider).fetchCities(countryId: key.countryId, stateId: key.stateId);
});

/// Thanas of a (country, state, city) triple — often empty, which is normal.
final thanaOptionsProvider =
    FutureProvider.autoDispose.family<List<GeoOption>, ({int countryId, int stateId, int cityId})>((ref, key) {
  return ref
      .watch(fullGeographyRepositoryProvider)
      .fetchThanas(countryId: key.countryId, stateId: key.stateId, cityId: key.cityId);
});

/// The buyer's address book, newest first. Empty for a guest. Invalidate it
/// after any create, edit or delete.
final addressesProvider = FutureProvider.autoDispose<List<BuyerAddress>>((ref) async {
  if (!ref.watch(isLoggedInProvider)) return const [];
  return ref.watch(addressRepositoryProvider).fetchAll();
});
