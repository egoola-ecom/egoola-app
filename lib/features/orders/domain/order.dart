/// Whether an order is for a physical good or a hired service.
enum OrderKind { goods, service }

/// The only states actually reachable in a buyer-only, seller-less mock app:
/// a buyer can place an order and can cancel it before it's accepted, but
/// nothing in this app can play the seller's part of accepting, delivering,
/// or completing one — so `accepted`/`completed` only ever appear on seed
/// data, matching how the Projects board seeds a couple of other buyers'
/// posts to avoid an always-empty screen. See `description_phase_4.md`.
enum OrderStatus { placed, accepted, completed, cancelled }

/// A single buyer order — a purchased product or a hired service.
class Order {
  const Order({
    required this.id,
    required this.kind,
    required this.listingId,
    required this.title,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.status,
    required this.placedAt,
    this.reviewRating,
  });

  final String id;
  final OrderKind kind;

  /// So the order row's "View" button can reopen the real listing/service
  /// page — production has no separate order-detail page at all; "View"
  /// just links straight back to the catalog page for that item.
  final String listingId;

  final String title;
  final String imageUrl;

  /// Unit price — multiply by [quantity] for the line total, matching
  /// production's own Price/Qty/Total columns on the product order table.
  final double price;
  final int quantity;
  final OrderStatus status;
  final DateTime placedAt;

  /// Set once the buyer leaves a review — production hides the "Give
  /// Review" button once a review exists for that order and shows the
  /// star rating in its place instead.
  final double? reviewRating;

  double get totalPrice => price * quantity;

  Order copyWith({OrderStatus? status, double? reviewRating}) => Order(
        id: id,
        kind: kind,
        listingId: listingId,
        title: title,
        imageUrl: imageUrl,
        price: price,
        quantity: quantity,
        status: status ?? this.status,
        placedAt: placedAt,
        reviewRating: reviewRating ?? this.reviewRating,
      );
}
