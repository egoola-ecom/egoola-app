import '../../../core/constants/env.dart';
import '../../address/domain/buyer_address.dart';

/// Where an order is, as the server reports it. Unknown values from a newer
/// server are kept as [other] so a screen never crashes on them.
enum OrderStatus {
  pending('Pending'),
  accepted('Accepted'),
  inProgress('In progress'),
  shipped('Shipped'),
  delivered('Delivered'),
  rejected('Rejected'),
  cancelled('Cancelled'),
  other('Unknown');

  const OrderStatus(this.label);

  final String label;

  static OrderStatus parse(String? raw) => switch (raw) {
        'pending' => pending,
        'accepted' => accepted,
        'in_progress' => inProgress,
        'shipped' => shipped,
        'delivered' => delivered,
        'rejected' => rejected,
        'cancelled' => cancelled,
        _ => other,
      };

  /// A buyer may cancel until the seller ships.
  bool get canCancel => this == pending || this == accepted || this == inProgress;
}

/// Where the money stands, separate from [OrderStatus].
enum PaymentStatus {
  due('Due'),
  initiated('Started'),
  paid('Paid'),
  failed('Failed'),
  cancelled('Cancelled'),
  partiallyPaid('Part paid'),
  other('Unknown');

  const PaymentStatus(this.label);

  final String label;

  static PaymentStatus parse(String? raw) => switch (raw) {
        'due' => due,
        'initiated' => initiated,
        'paid' => paid,
        'failed' => failed,
        'cancelled' => cancelled,
        'partially_paid' => partiallyPaid,
        _ => other,
      };
}

/// A payment stuck in one of these, on a gateway that isn't Cash on Delivery,
/// means that attempt never finished or didn't go through — offer "Pay now"
/// rather than making the buyer rebuild their cart.
const _retryablePaymentStatuses = {
  PaymentStatus.due,
  PaymentStatus.initiated,
  PaymentStatus.failed,
  PaymentStatus.cancelled,
};

double _money(Object? v) => double.tryParse('$v') ?? 0;

class OrderSeller {
  const OrderSeller({required this.id, required this.name, required this.avatarUrl});

  final String id;
  final String name;
  final String avatarUrl;
}

/// One row of `GET /buyer/orders/` — an order in brief.
class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.isService,
    required this.seller,
    required this.status,
    required this.paymentStatus,
    required this.payable,
    required this.createdAt,
  });

  final int id;
  final bool isService;

  /// `null` = sold by Egoola itself.
  final OrderSeller? seller;
  final OrderStatus status;
  final PaymentStatus paymentStatus;
  final double payable;
  final DateTime? createdAt;

  /// A buyer may retry payment until the order is cancelled or rejected.
  bool get canPayNow =>
      status != OrderStatus.cancelled && status != OrderStatus.rejected && _retryablePaymentStatuses.contains(paymentStatus);
}

class OrderItem {
  const OrderItem({
    required this.id,
    required this.listingId,
    required this.title,
    required this.price,
    required this.subtotal,
    this.qty,
    this.duration,
    this.priceType,
  });

  final int id;

  /// The listing this line was bought from — what a review ties back to.
  final int listingId;
  final String title;

  /// Unit price frozen at checkout.
  final double price;
  final double subtotal;

  /// A product line has [qty]; a gig line has [duration] in [priceType] units.
  final int? qty;
  final int? duration;
  final String? priceType;
}

/// One move of an order's or a payment's status, newest first as sent.
class StatusChange {
  const StatusChange({required this.id, required this.from, required this.to, this.reason, this.by, this.at});

  final int id;
  final String? from;
  final String to;
  final String? reason;
  final String? by;
  final DateTime? at;
}

class OrderPayment {
  const OrderPayment({required this.status, required this.amount, required this.method, required this.history});

  final PaymentStatus status;
  final double amount;
  final String method;
  final List<StatusChange> history;
}

/// The full order (`GET /buyer/orders/{id}/`, also the checkout response).
class OrderDetail extends OrderSummary {
  const OrderDetail({
    required super.id,
    required super.isService,
    required super.seller,
    required super.status,
    required super.paymentStatus,
    required super.payable,
    required super.createdAt,
    required this.subtotal,
    required this.deliveryCost,
    required this.discount,
    required this.items,
    required this.address,
    required this.payment,
    required this.history,
    this.cancelledReason,
    this.rejectedReason,
  });

  final double subtotal;
  final double deliveryCost;
  final double discount;
  final List<OrderItem> items;

  /// The copy frozen onto the order, not the live address book entry.
  final BuyerAddress? address;
  final OrderPayment? payment;
  final List<StatusChange> history;
  final String? cancelledReason;
  final String? rejectedReason;

  /// The reason to show for a cancelled or rejected order.
  String? get shownReason => switch (status) {
        OrderStatus.cancelled => cancelledReason,
        OrderStatus.rejected => rejectedReason,
        _ => null,
      };
}

/// An active payment method from `/public/orders/payment-gateways/`.
class PaymentGateway {
  const PaymentGateway({required this.id, required this.name, required this.slug});

  final int id;
  final String name;
  final String slug;
}

/// One page of the order list.
class OrderPage {
  const OrderPage({required this.results, required this.count, required this.page, required this.totalPages});

  final List<OrderSummary> results;
  final int count;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;
}

OrderSummary orderSummaryFromJson(Map<String, dynamic> json) => OrderSummary(
      id: json['id'] as int,
      isService: json['order_type'] == 'service',
      seller: _seller(json['seller']),
      status: OrderStatus.parse(json['status'] as String?),
      paymentStatus: PaymentStatus.parse(json['payment_status'] as String?),
      payable: _money(json['payable']),
      createdAt: DateTime.tryParse('${json['created_at']}')?.toLocal(),
    );

OrderDetail orderDetailFromJson(Map<String, dynamic> json) {
  final summary = orderSummaryFromJson(json);
  final payment = json['payment'] as Map<String, dynamic>?;
  final address = json['address'] as Map<String, dynamic>?;
  return OrderDetail(
    id: summary.id,
    isService: summary.isService,
    seller: summary.seller,
    status: summary.status,
    paymentStatus: summary.paymentStatus,
    payable: summary.payable,
    createdAt: summary.createdAt,
    subtotal: _money(json['subtotal']),
    deliveryCost: _money(json['delivery_cost']),
    discount: _money(json['discount']),
    items: [
      for (final raw in (json['items'] as List? ?? const []))
        OrderItem(
          id: (raw as Map<String, dynamic>)['id'] as int,
          listingId: raw['listing'] as int,
          title: raw['title_snapshot'] as String? ?? '',
          price: _money(raw['price_snapshot']),
          subtotal: _money(raw['subtotal']),
          qty: raw['qty'] as int?,
          duration: raw['duration'] as int?,
          priceType: raw['price_type_snapshot'] as String?,
        ),
    ],
    address: address == null ? null : BuyerAddress.fromJson({'id': 0, ...address}),
    payment: payment == null
        ? null
        : OrderPayment(
            status: PaymentStatus.parse(payment['status'] as String?),
            amount: _money(payment['amount']),
            method: payment['method'] as String? ?? '',
            history: _history(payment['status_histories']),
          ),
    history: _history(json['status_histories']),
    cancelledReason: json['cancelled_reason'] as String?,
    rejectedReason: json['rejected_reason'] as String?,
  );
}

OrderSeller? _seller(Object? raw) {
  if (raw is! Map<String, dynamic>) return null;
  return OrderSeller(id: '${raw['id']}', name: raw['name'] as String? ?? '', avatarUrl: Env.absoluteMediaUrl(raw['profile_pic_url'] as String?) ?? '');
}

List<StatusChange> _history(Object? raw) {
  final rows = [
    for (final r in (raw as List? ?? const []))
      StatusChange(
        id: (r as Map<String, dynamic>)['id'] as int? ?? 0,
        from: r['previous_status'] as String?,
        to: r['current_status'] as String? ?? '',
        reason: r['reason'] as String?,
        by: r['creator_name'] as String?,
        at: DateTime.tryParse('${r['created_at']}')?.toLocal(),
      ),
  ];
  // Newest first, whatever order the server used.
  rows.sort((a, b) => (b.at ?? DateTime(0)).compareTo(a.at ?? DateTime(0)));
  return rows;
}
