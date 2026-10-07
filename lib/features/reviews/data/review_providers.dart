import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/review.dart';
import 'mock_review_repository.dart';
import 'review_repository.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) => MockReviewRepository());

class ReviewsNotifier extends Notifier<List<Review>> {
  late final ReviewRepository _repository;

  @override
  List<Review> build() {
    _repository = ref.watch(reviewRepositoryProvider);
    return _repository.reviews;
  }

  void add(Review review) {
    _repository.add(review);
    state = _repository.reviews;
  }
}

final reviewsProvider = NotifierProvider<ReviewsNotifier, List<Review>>(ReviewsNotifier.new);

/// Reviews for one listing, newest first.
final reviewsForListingProvider = Provider.family<List<Review>, String>((ref, listingId) {
  return ref.watch(reviewsProvider).where((r) => r.listingId == listingId).toList();
});
