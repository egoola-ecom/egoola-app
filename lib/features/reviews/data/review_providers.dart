import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../domain/review.dart';
import 'review_repository.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) => ApiReviewRepository(ref.watch(dioProvider)));

/// A listing's public reviews, cursor-paginated; [loadMore] appends the next page.
class ListingReviewsNotifier extends AsyncNotifier<ReviewPage> {
  ListingReviewsNotifier(this.listingId);

  final String listingId;
  bool _loadingMore = false;

  @override
  Future<ReviewPage> build() => ref.watch(reviewRepositoryProvider).fetchPublicReviews(listingId: listingId);

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await ref.read(reviewRepositoryProvider).fetchPublicReviews(listingId: listingId, cursorUrl: current.next);
      state = AsyncData(current.appended(next));
    } catch (_) {
      // Keep what is already shown; the user can tap "Load more" again.
    } finally {
      _loadingMore = false;
    }
  }
}

final listingReviewsProvider = AsyncNotifierProvider.family<ListingReviewsNotifier, ReviewPage, String>(
  ListingReviewsNotifier.new,
);

/// The buyer's own reviews on one order — used to gate the "write a review"
/// UI per item (write-once).
final myReviewsForOrderProvider = FutureProvider.family<List<Review>, int>((ref, orderId) {
  return ref.watch(reviewRepositoryProvider).fetchMyReviews(orderId: orderId);
});

class ReviewActions {
  ReviewActions(this._ref);

  final Ref _ref;

  Future<Review> submit({required int orderId, required String listingId, required String content}) async {
    final review = await _ref.read(reviewRepositoryProvider).create(orderId: orderId, listingId: listingId, content: content);
    _ref.invalidate(myReviewsForOrderProvider(orderId));
    _ref.invalidate(listingReviewsProvider(listingId));
    return review;
  }
}

final reviewActionsProvider = Provider<ReviewActions>((ref) => ReviewActions(ref));
