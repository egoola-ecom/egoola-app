import '../../catalog/domain/listing.dart';
import '../domain/cart_item.dart';
import 'cart_repository.dart';

/// Holds the cart in a plain in-memory list — there's no backend yet, so
/// "persistence" just means this object stays alive for the app's session.
class MockCartRepository implements CartRepository {
  final List<CartItem> _items = [];

  @override
  List<CartItem> get items => List.unmodifiable(_items);

  @override
  void addListing(Listing listing, {int quantity = 1}) {
    final index = _items.indexWhere((item) => item.listingId == listing.id);
    if (index == -1) {
      _items.add(CartItem(
        listingId: listing.id,
        title: listing.title,
        imageUrl: listing.imageUrl,
        price: listing.price,
        sellerName: listing.sellerName,
        quantity: quantity,
      ));
    } else {
      _items[index] = _items[index].copyWith(quantity: _items[index].quantity + quantity);
    }
  }

  @override
  void removeItem(String listingId) {
    _items.removeWhere((item) => item.listingId == listingId);
  }

  @override
  void updateQuantity(String listingId, int quantity) {
    final index = _items.indexWhere((item) => item.listingId == listingId);
    if (index == -1) return;
    _items[index] = _items[index].copyWith(quantity: quantity < 1 ? 1 : quantity);
  }

  @override
  void clear() => _items.clear();
}
