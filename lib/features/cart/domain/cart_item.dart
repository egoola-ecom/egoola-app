/// One line item in the buyer's cart — a snapshot of the [Listing] it was
/// added from, plus how many the buyer wants.
class CartItem {
  const CartItem({
    required this.listingId,
    required this.title,
    required this.imageUrl,
    required this.price,
    required this.sellerName,
    required this.quantity,
  });

  /// Also doubles as this line's identity — a listing can only appear once
  /// in the cart; adding it again increases [quantity] instead.
  final String listingId;
  final String title;
  final String imageUrl;
  final double price;

  /// Kept so checkout can mirror production's delivery-cost rule: one flat
  /// fee per distinct seller in the cart, not per item.
  final String sellerName;
  final int quantity;

  double get lineTotal => price * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
        listingId: listingId,
        title: title,
        imageUrl: imageUrl,
        price: price,
        sellerName: sellerName,
        quantity: quantity ?? this.quantity,
      );
}
