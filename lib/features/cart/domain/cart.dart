/// A seller as shown on a cart (`null` seller = the shared cart for
/// admin-owned listings).
class CartSeller {
  const CartSeller({required this.id, required this.name, required this.avatarUrl});

  final String id;
  final String name;
  final String avatarUrl;
}

/// One row of `GET /buyer/cart/summary/` — a whole cart in brief.
class CartSummaryRow {
  const CartSummaryRow({
    required this.id,
    required this.type,
    required this.seller,
    required this.itemCount,
    required this.subtotal,
  });

  final String id;

  /// `product` or `service` — gigs and products never share a cart.
  final String type;
  final CartSeller? seller;

  /// Number of lines (not a sum of quantities).
  final int itemCount;
  final double subtotal;

  bool get isService => type == 'service';

  /// The `seller` query value that opens this cart: its id, or `0` for the
  /// admin-owned bucket.
  String get sellerParam => seller?.id ?? '0';
}

class CartSummary {
  const CartSummary({required this.itemCount, required this.carts});

  static const empty = CartSummary(itemCount: 0, carts: []);

  /// Total number of lines across every cart — the header badge.
  final int itemCount;
  final List<CartSummaryRow> carts;
}

/// One line of a cart. Prices are live (today's discounted price), never
/// frozen until checkout.
class CartLine {
  const CartLine({
    required this.id,
    required this.listingId,
    required this.title,
    required this.imageUrl,
    required this.isService,
    required this.skuId,
    required this.unitPrice,
    required this.lineSubtotal,
    required this.available,
    this.qty,
    this.duration,
    this.priceType,
    this.color,
    this.size,
    this.skuCode,
  });

  final String id;
  final String listingId;
  final String title;
  final String imageUrl;
  final bool isService;
  final String skuId;
  final String? skuCode;
  final double unitPrice;
  final double lineSubtotal;

  /// `false` = stale (SKU deactivated, listing no longer approved, or stock
  /// can't cover [qty]). The line stays in the cart, only flagged.
  final bool available;

  /// Products carry [qty]; gigs carry [duration] in [priceType]'s unit.
  final int? qty;
  final int? duration;
  final String? priceType;
  final String? color;
  final String? size;

  /// The line's own quantity, whichever kind it is.
  int get amount => (isService ? duration : qty) ?? 1;

  /// "Red / M" for a variant; empty for a gig or an option-less product.
  String get variantLabel => [color, size].whereType<String>().join(' / ');
}

class Cart {
  const Cart({required this.id, required this.type, required this.seller, required this.items, required this.subtotal});

  final String id;
  final String type;
  final CartSeller? seller;
  final List<CartLine> items;

  /// Sum of every line's live subtotal, computed by the server.
  final double subtotal;
}
