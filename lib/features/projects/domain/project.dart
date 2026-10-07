enum ProjectPriceType { fixed, hourly }

/// A buyer-posted need, visible on the public "Projects" board
/// (`/services/Projects` in production) for sellers to apply to.
///
/// [postedByMe] distinguishes the current buyer's own posts (created via
/// [ProjectsNotifier.post]) from the handful of seeded mock projects that
/// stand in for other buyers already using the board — the feed in
/// production is a shared, public list, not a personal one.
class Project {
  const Project({
    required this.id,
    required this.title,
    required this.district,
    required this.thana,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.priceType,
    required this.amount,
    this.hours,
    required this.description,
    required this.urgent,
    required this.postedAt,
    required this.postedByMe,
  });

  final String id;
  final String title;
  final String district;
  final String thana;
  final String category;
  final DateTime startDate;
  final DateTime endDate;
  final ProjectPriceType priceType;
  final double amount;
  final int? hours;
  final String description;
  final bool urgent;
  final DateTime postedAt;
  final bool postedByMe;

  double get totalAmount => priceType == ProjectPriceType.hourly ? amount * (hours ?? 0) : amount;
}
