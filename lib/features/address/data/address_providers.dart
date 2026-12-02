import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/buyer_address.dart';
import 'address_repository.dart';

final addressRepositoryProvider = Provider<AddressRepository>((ref) => ApiAddressRepository(ref.watch(dioProvider)));

/// The buyer's address book, newest first. Empty for a guest. Invalidate it
/// after any create, edit or delete.
final addressesProvider = FutureProvider.autoDispose<List<BuyerAddress>>((ref) async {
  if (!ref.watch(isLoggedInProvider)) return const [];
  return ref.watch(addressRepositoryProvider).fetchAll();
});
