import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/job.dart';
import 'job_repository.dart';

final jobRepositoryProvider = Provider<JobRepository>((ref) => ApiJobRepository(ref.watch(dioProvider)));

/// A job's full detail, fetched fresh each time its screen opens.
final jobDetailProvider = FutureProvider.autoDispose.family<Job, int>((ref, id) {
  return ref.watch(jobRepositoryProvider).fetchJob(id);
});

/// The list filter: a [status] (`''` = any) and a [search] text.
typedef JobFilter = ({String status, String search});

/// The buyer's jobs for one filter, page by page.
class JobFeedNotifier extends AsyncNotifier<PageOf<JobSummary>> {
  JobFeedNotifier(this.filter);

  final JobFilter filter;
  bool _loadingMore = false;

  @override
  Future<PageOf<JobSummary>> build() async {
    if (!ref.watch(isLoggedInProvider)) return const PageOf(results: [], count: 0, page: 1, totalPages: 1);
    return ref.watch(jobRepositoryProvider).fetchJobs(status: filter.status, search: filter.search);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await ref.read(jobRepositoryProvider).fetchJobs(status: filter.status, search: filter.search, page: current.page + 1);
      state = AsyncData(PageOf(results: [...current.results, ...next.results], count: next.count, page: next.page, totalPages: next.totalPages));
    } catch (_) {
      // Keep what is shown; the buyer can tap "Load more" again.
    } finally {
      _loadingMore = false;
    }
  }
}

final jobFeedProvider = AsyncNotifierProvider.autoDispose.family<JobFeedNotifier, PageOf<JobSummary>, JobFilter>(
  JobFeedNotifier.new,
);

/// Which bids to list: one job's, optionally one [status] (`''` = any).
typedef BidKey = ({int jobId, String status});

/// Bids on one job, page by page.
class BidFeedNotifier extends AsyncNotifier<PageOf<JobBid>> {
  BidFeedNotifier(this.key);

  final BidKey key;
  bool _loadingMore = false;

  @override
  Future<PageOf<JobBid>> build() => ref.watch(jobRepositoryProvider).fetchBids(key.jobId, status: key.status);

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await ref.read(jobRepositoryProvider).fetchBids(key.jobId, status: key.status, page: current.page + 1);
      state = AsyncData(PageOf(results: [...current.results, ...next.results], count: next.count, page: next.page, totalPages: next.totalPages));
    } catch (_) {
      // Keep what is shown.
    } finally {
      _loadingMore = false;
    }
  }
}

final bidFeedProvider = AsyncNotifierProvider.autoDispose.family<BidFeedNotifier, PageOf<JobBid>, BidKey>(
  BidFeedNotifier.new,
);
