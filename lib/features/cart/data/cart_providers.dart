import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/domain/listing.dart';
import '../domain/cart_item.dart';
import 'cart_repository.dart';
import 'mock_cart_repository.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) => MockCartRepository());

/// The cart's current line items — a plain, synchronous list (not an
/// `AsyncValue`) because it's local state, not something fetched over the
/// network. [CartNotifier]'s methods mutate [CartRepository] and then
/// re-publish its list so every screen watching this provider updates
/// immediately (the cart badge, the Cart tab, a listing's "Add To Cart").
class CartNotifier extends Notifier<List<CartItem>> {
  late final CartRepository _repository;

  @override
  List<CartItem> build() {
    _repository = ref.watch(cartRepositoryProvider);
    return _repository.items;
  }

  void add(Listing listing, {int quantity = 1}) {
    _repository.addListing(listing, quantity: quantity);
    state = _repository.items;
  }

  void remove(String listingId) {
    _repository.removeItem(listingId);
    state = _repository.items;
  }

  void updateQuantity(String listingId, int quantity) {
    _repository.updateQuantity(listingId, quantity);
    state = _repository.items;
  }

  void clear() {
    _repository.clear();
    state = _repository.items;
  }
}

final cartItemsProvider = NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

final cartSubtotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartItemsProvider);
  return items.fold<double>(0, (sum, item) => sum + item.lineTotal);
});

/// Flat BDT 60 per distinct seller in the cart — mirrors production's own
/// delivery-cost rule (`CheckoutController::cost()`), which charges one flat
/// handling fee per unique seller rather than per item or per weight.
const _deliveryCostPerSeller = 60.0;

final deliveryCostProvider = Provider<double>((ref) {
  final items = ref.watch(cartItemsProvider);
  final sellers = items.map((item) => item.sellerName).toSet();
  return sellers.length * _deliveryCostPerSeller;
});

final cartGrandTotalProvider = Provider<double>((ref) {
  return ref.watch(cartSubtotalProvider) + ref.watch(deliveryCostProvider);
});
