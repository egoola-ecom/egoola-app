import '../../catalog/domain/listing.dart';
import '../domain/cart_item.dart';

/// Contract for anything that can hold the buyer's cart contents.
///
/// Phase 0 only wired up an empty stub; this is Phase 2's real version —
/// still in-memory (no backend yet), but it now actually tracks what's been
/// added, same shape a future API-backed repository would keep.
abstract class CartRepository {
  List<CartItem> get items;

  /// Adds [listing] to the cart (by [quantity], default 1), or increases its
  /// quantity if it's already there — matching how adding the same product
  /// twice behaves on the real site (one line per product, quantity goes
  /// up). Favourites rows let a buyer pick a quantity before adding, which
  /// is why this takes one.
  void addListing(Listing listing, {int quantity = 1});

  void removeItem(String listingId);

  /// Clamped to a minimum of 1 — the same floor production's own quantity
  /// stepper enforces.
  void updateQuantity(String listingId, int quantity);

  void clear();
}
