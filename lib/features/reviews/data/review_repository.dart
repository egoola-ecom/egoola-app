import '../domain/review.dart';

/// Contract for anything that can supply and store reviews. Synchronous,
/// like Chat/Notifications — this is local state mutated directly by the
/// review dialog, not fetched over a network.
abstract class ReviewRepository {
  List<Review> get reviews;

  void add(Review review);

  List<Review> reviewsFor(String listingId);
}
