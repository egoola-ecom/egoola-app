import '../../../core/constants/env.dart';

/// Where a job is. `draft` is shown as "Paused" and `pending` as "Reopening":
/// that is how the buyer moves through them (pause, then reopen).
enum JobStatus {
  draft('Paused'),
  pending('Reopening'),
  openForBidding('Open for bids'),
  inProgress('In progress'),
  completed('Completed'),
  cancelled('Cancelled'),
  other('Unknown');

  const JobStatus(this.label);

  final String label;

  static JobStatus parse(String? raw) => switch (raw) {
        'draft' => draft,
        'pending' => pending,
        'open_for_bidding' => openForBidding,
        'in_progress' => inProgress,
        'completed' => completed,
        'cancelled' => cancelled,
        _ => other,
      };

  /// The value the API takes for a status move.
  String get wire => switch (this) {
        openForBidding => 'open_for_bidding',
        inProgress => 'in_progress',
        _ => name,
      };

  /// Edit is allowed until the job is hired.
  bool get canEdit => this == openForBidding || this == draft || this == pending;
}

const priceTypes = ['fixed', 'hourly', 'daily', 'weekly', 'monthly'];

String priceTypeLabel(String type) => switch (type) {
      'fixed' => 'Fixed price',
      'hourly' => 'Hourly',
      'daily' => 'Daily',
      'weekly' => 'Weekly',
      'monthly' => 'Monthly',
      _ => type,
    };

/// "BDT 1500 ৳" or "BDT 400 ৳ / hour".
String priceText(double price, String type) {
  final unit = switch (type) {
    'hourly' => 'hour',
    'daily' => 'day',
    'weekly' => 'week',
    'monthly' => 'month',
    _ => null,
  };
  return 'BDT ${price.toStringAsFixed(price == price.roundToDouble() ? 0 : 2)} ৳${unit == null ? '' : ' / $unit'}';
}

double _num(Object? v) => double.tryParse('$v') ?? 0;

/// One budget option of a job (a "sku" on the wire). A job has one per price
/// type and always at least one.
class BudgetTier {
  const BudgetTier({required this.id, required this.priceType, required this.price, required this.isActive, this.description});

  final int id;
  final String priceType;
  final double price;
  final bool isActive;
  final String? description;

  factory BudgetTier.fromJson(Map<String, dynamic> j) => BudgetTier(
        id: j['id'] as int,
        priceType: j['price_type'] as String? ?? 'fixed',
        price: _num(j['price']),
        isActive: j['is_active'] as bool? ?? true,
        description: j['description'] as String?,
      );
}

/// One row of `GET /buyer/jobs/`.
class JobSummary {
  const JobSummary({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.categoryName,
    required this.status,
    required this.bidCount,
    required this.urgent,
    this.budgetPrice,
    this.budgetType,
    this.deliveryDays,
    this.createdAt,
  });

  final int id;
  final String title;
  final int categoryId;
  final String categoryName;
  final JobStatus status;

  /// The cheapest active budget option; `null` when none is active.
  final double? budgetPrice;
  final String? budgetType;

  /// Every bid ever placed, whatever its status.
  final int bidCount;
  final bool urgent;
  final int? deliveryDays;
  final DateTime? createdAt;

  String? get budgetText => budgetPrice == null ? null : priceText(budgetPrice!, budgetType ?? 'fixed');

  factory JobSummary.fromJson(Map<String, dynamic> j) {
    final category = j['category'] as Map<String, dynamic>? ?? const {};
    final budget = j['budget'] as Map<String, dynamic>?;
    return JobSummary(
      id: j['id'] as int,
      title: j['title'] as String? ?? '',
      categoryId: category['id'] as int? ?? 0,
      categoryName: category['name'] as String? ?? '',
      status: JobStatus.parse(j['status'] as String?),
      budgetPrice: budget == null ? null : _num(budget['price']),
      budgetType: budget?['price_type'] as String?,
      bidCount: j['bid_count'] as int? ?? 0,
      urgent: j['urgent'] as bool? ?? false,
      deliveryDays: j['delivery_days'] as int?,
      createdAt: DateTime.tryParse('${j['created_at']}')?.toLocal(),
    );
  }
}

/// The full job (`GET /buyer/jobs/{id}/`, also the create/edit/status response).
class Job extends JobSummary {
  const Job({
    required super.id,
    required super.title,
    required super.categoryId,
    required super.categoryName,
    required super.status,
    required super.bidCount,
    required super.urgent,
    super.budgetPrice,
    super.budgetType,
    super.deliveryDays,
    super.createdAt,
    required this.description,
    required this.tiers,
    this.titleBn,
    this.descriptionBn,
    this.packageIncludes,
    this.availableFrom,
    this.availableTo,
    this.countryId,
    this.stateId,
    this.cityId,
    this.thanaId,
    this.acceptedBidderName,
    this.note,
  });

  final String description;
  final String? titleBn;
  final String? descriptionBn;
  final String? packageIncludes;
  final DateTime? availableFrom;
  final DateTime? availableTo;
  final int? countryId;
  final int? stateId;
  final int? cityId;
  final int? thanaId;
  final List<BudgetTier> tiers;
  final String? acceptedBidderName;
  final String? note;

  List<BudgetTier> get activeTiers => [for (final t in tiers) if (t.isActive) t];

  factory Job.fromJson(Map<String, dynamic> j) {
    final s = JobSummary.fromJson(j);
    final loc = j['location'] as Map<String, dynamic>? ?? const {};
    final accepted = j['accepted_bid'] as Map<String, dynamic>?;
    return Job(
      id: s.id,
      title: s.title,
      categoryId: s.categoryId,
      categoryName: s.categoryName,
      status: s.status,
      bidCount: s.bidCount,
      urgent: s.urgent,
      budgetPrice: s.budgetPrice,
      budgetType: s.budgetType,
      deliveryDays: s.deliveryDays,
      createdAt: s.createdAt,
      description: j['description'] as String? ?? '',
      titleBn: j['title_bn'] as String?,
      descriptionBn: j['description_bn'] as String?,
      packageIncludes: j['package_includes'] as String?,
      availableFrom: DateTime.tryParse('${j['available_from']}'),
      availableTo: DateTime.tryParse('${j['available_to']}'),
      countryId: loc['country'] as int?,
      stateId: loc['state'] as int?,
      cityId: loc['city'] as int?,
      thanaId: loc['thana'] as int?,
      tiers: [for (final t in (j['skus'] as List? ?? const [])) BudgetTier.fromJson(t as Map<String, dynamic>)]
        ..sort((a, b) => a.id.compareTo(b.id)),
      acceptedBidderName: (accepted?['bidder'] as Map<String, dynamic>?)?['name'] as String?,
      note: j['note'] as String?,
    );
  }
}

enum BidStatus {
  pending('Pending'),
  accepted('Accepted'),
  rejected('Rejected'),
  cancelled('Cancelled'),
  other('Unknown');

  const BidStatus(this.label);

  final String label;

  static BidStatus parse(String? raw) => switch (raw) {
        'pending' => pending,
        'accepted' => accepted,
        'rejected' => rejected,
        'cancelled' => cancelled,
        _ => other,
      };
}

/// One price option a seller quoted on a bid.
class BidTier {
  const BidTier({required this.id, required this.priceType, required this.price, required this.duration, required this.total, this.description});

  final int id;
  final String priceType;
  final double price;
  final int duration;
  final double total;
  final String? description;

  factory BidTier.fromJson(Map<String, dynamic> j) => BidTier(
        id: j['id'] as int,
        priceType: j['price_type'] as String? ?? 'fixed',
        price: _num(j['price']),
        duration: j['duration'] as int? ?? 1,
        total: _num(j['total_price']),
        description: j['description'] as String?,
      );
}

/// A seller's bid on the buyer's job.
class JobBid {
  const JobBid({
    required this.id,
    required this.bidderId,
    required this.bidderName,
    required this.bidderAvatar,
    required this.status,
    required this.tiers,
    this.acceptedTierId,
    this.description,
    this.proposedStart,
    this.proposedEnd,
    this.createdAt,
  });

  final int id;
  final int bidderId;
  final String bidderName;
  final String bidderAvatar;
  final BidStatus status;
  final List<BidTier> tiers;
  final int? acceptedTierId;
  final String? description;
  final DateTime? proposedStart;
  final DateTime? proposedEnd;
  final DateTime? createdAt;

  factory JobBid.fromJson(Map<String, dynamic> j) {
    final bidder = j['bidder'] as Map<String, dynamic>? ?? const {};
    final accepted = j['accepted_price_tier'] as Map<String, dynamic>?;
    return JobBid(
      id: j['id'] as int,
      bidderId: bidder['id'] as int? ?? 0,
      bidderName: bidder['name'] as String? ?? '',
      bidderAvatar: Env.absoluteMediaUrl(bidder['profile_pic_url'] as String?) ?? '',
      status: BidStatus.parse(j['status'] as String?),
      tiers: [for (final t in (j['price_tiers'] as List? ?? const [])) BidTier.fromJson(t as Map<String, dynamic>)],
      acceptedTierId: accepted?['id'] as int?,
      description: j['description'] as String?,
      proposedStart: DateTime.tryParse('${j['proposed_start']}'),
      proposedEnd: DateTime.tryParse('${j['proposed_end']}'),
      createdAt: DateTime.tryParse('${j['created_at']}')?.toLocal(),
    );
  }
}

/// What accepting a bid returns: the order created for the hire.
class AcceptResult {
  const AcceptResult({required this.bidderName, required this.orderId, required this.orderStatus, required this.payable});

  final String bidderName;
  final int orderId;
  final String orderStatus;
  final double payable;

  factory AcceptResult.fromJson(Map<String, dynamic> j) {
    final order = j['order'] as Map<String, dynamic>? ?? const {};
    final bid = JobBid.fromJson(j['bid'] as Map<String, dynamic>);
    return AcceptResult(
      bidderName: bid.bidderName,
      orderId: order['id'] as int,
      orderStatus: order['status'] as String? ?? '',
      payable: _num(order['payable']),
    );
  }
}

/// One page of a page-based list.
class PageOf<T> {
  const PageOf({required this.results, required this.count, required this.page, required this.totalPages});

  final List<T> results;
  final int count;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;
}
