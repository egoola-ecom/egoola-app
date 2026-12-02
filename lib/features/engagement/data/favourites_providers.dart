import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../auth/data/auth_providers.dart';
import '../../catalog/domain/paged_listings.dart';
import 'favourites_repository.dart';

final favouritesRepositoryProvider = Provider<FavouritesRepository>((ref) {
  return ApiFavouritesRepository(ref.watch(dioProvider));
});

/// The ids of the buyer's saved listings, for the heart icons. Empty for a
/// guest; loaded from the server when a buyer signs in (or the app restores
/// a session) and cleared on sign-out.
class FavouritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    if (ref.watch(isLoggedInProvider)) Future.microtask(_load);
    return {};
  }

  FavouritesRepository get _repository => ref.read(favouritesRepositoryProvider);

  Future<void> _load() async {
    try {
      final loaded = await _repository.fetchAllIds();
      // Merge, so a heart tapped while this was loading is not lost.
      state = {...loaded, ...state};
    } catch (_) {
      // Hearts just start empty; saving still works.
    }
  }

  bool isFavourite(String listingId) => state.contains(listingId);

  /// Optimistic: both directions always succeed from the buyer's point of
  /// view, so the heart flips at once and is put back only if the call fails.
  /// Returns whether the listing is saved afterwards.
  Future<bool> toggle(String listingId) async {
    final adding = !state.contains(listingId);
    final before = state;
    state = adding ? {...state, listingId} : ({...state}..remove(listingId));
    try {
      if (adding) {
        await _repository.save(listingId);
      } else {
        await _repository.remove(listingId);
      }
      return adding;
    } catch (_) {
      state = before;
      return !adding;
    }
  }
}

final favouritesProvider = NotifierProvider<FavouritesNotifier, Set<String>>(FavouritesNotifier.new);

/// Which tab of the Favourites page: `all`, `product` or `service`.
class FavouriteFeedNotifier extends AsyncNotifier<PagedListings> {
  FavouriteFeedNotifier(this.tab);

  final String tab;
  bool _loadingMore = false;

  String? get _type => tab == 'all' ? null : tab;

  @override
  Future<PagedListings> build() => ref.watch(favouritesRepositoryProvider).fetchPage(type: _type, page: 1);

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await ref.read(favouritesRepositoryProvider).fetchPage(type: _type, page: current.page + 1);
      state = AsyncData(current.appended(next));
    } catch (_) {
      // Keep what is shown; the buyer can tap "Load more" again.
    } finally {
      _loadingMore = false;
    }
  }

  /// Drops a row after it was un-saved, without refetching the pages loaded so far.
  void removeLocal(String listingId) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      PagedListings(
        items: [
          for (final l in current.items)
            if (l.id != listingId) l,
        ],
        count: current.count > 0 ? current.count - 1 : 0,
        page: current.page,
        totalPages: current.totalPages,
      ),
    );
  }
}

final favouriteFeedProvider = AsyncNotifierProvider.autoDispose.family<FavouriteFeedNotifier, PagedListings, String>(
  FavouriteFeedNotifier.new,
);
