import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/cart.dart';
import 'cart_repository.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) => ApiCartRepository(ref.watch(dioProvider)));

/// Every active cart at once, for the header badge and the Cart tab. Empty
/// for a guest. Re-fetched after any add/edit/remove/clear (see
/// [CartActions]) rather than adding up per-cart calls on the client.
final cartSummaryProvider = FutureProvider<CartSummary>((ref) async {
  if (!ref.watch(isLoggedInProvider)) return CartSummary.empty;
  return ref.watch(cartRepositoryProvider).fetchSummary();
});

/// The header badge: total lines across all carts.
final cartCountProvider = Provider<int>((ref) => ref.watch(cartSummaryProvider).value?.itemCount ?? 0);

/// Which cart to open: its [type] and [sellerId] (`'0'` = admin-owned,
/// `null` = most recently touched).
typedef CartKey = ({String type, String? sellerId});

final cartDetailProvider = FutureProvider.autoDispose.family<Cart?, CartKey>((ref, key) {
  return ref.watch(cartRepositoryProvider).fetchCart(type: key.type, sellerId: key.sellerId);
});

/// Cart mutations. Every one refreshes the summary (badge + Cart tab) and
/// whichever cart screen is open, since prices and counts are live.
class CartActions {
  CartActions(this._ref);

  final Ref _ref;

  CartRepository get _repo => _ref.read(cartRepositoryProvider);

  void _refresh() {
    _ref.invalidate(cartSummaryProvider);
    _ref.invalidate(cartDetailProvider);
  }

  Future<void> addProduct({required String listingId, required String skuId, required int qty}) async {
    await _repo.addItem(listingId: listingId, skuId: skuId, qty: qty);
    _refresh();
  }

  Future<void> addGig({required String listingId, required String packageId, required int duration}) async {
    await _repo.addItem(listingId: listingId, skuId: packageId, duration: duration);
    _refresh();
  }

  /// Sends the new absolute value — never a delta.
  Future<void> setAmount(CartLine line, int amount) async {
    await _repo.updateItem(line.id, qty: line.isService ? null : amount, duration: line.isService ? amount : null);
    _refresh();
  }

  Future<void> remove(CartLine line) async {
    await _repo.removeItem(line.id);
    _refresh();
  }

  Future<void> clear({required String type, String? sellerId}) async {
    await _repo.clear(type: type, sellerId: sellerId);
    _refresh();
  }
}

final cartActionsProvider = Provider<CartActions>(CartActions.new);
