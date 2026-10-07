import '../domain/review.dart';
import 'review_repository.dart';

/// Starts empty — a buyer's own reviews aren't shared/public seed data, the
/// leave-a-review dialog is what populates it.
class MockReviewRepository implements ReviewRepository {
  final List<Review> _reviews = [];

  @override
  List<Review> get reviews => List.unmodifiable(_reviews.reversed);

  @override
  void add(Review review) => _reviews.add(review);

  @override
  List<Review> reviewsFor(String listingId) => reviews.where((r) => r.listingId == listingId).toList();
}
