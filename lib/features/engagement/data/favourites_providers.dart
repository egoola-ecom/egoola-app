import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/data/catalog_providers.dart';
import '../../catalog/domain/listing.dart';
import 'favourites_repository.dart';
import 'mock_favourites_repository.dart';

final favouritesRepositoryProvider = Provider<FavouritesRepository>((ref) => MockFavouritesRepository());

/// The favourited listing ids, as a plain synchronous set — same reasoning
/// as `cartItemsProvider`: this is local state, not a network fetch.
class FavouritesNotifier extends Notifier<Set<String>> {
  late final FavouritesRepository _repository;

  @override
  Set<String> build() {
    _repository = ref.watch(favouritesRepositoryProvider);
    return _repository.listingIds;
  }

  void toggle(String listingId) {
    _repository.toggle(listingId);
    state = _repository.listingIds;
  }

  bool isFavourite(String listingId) => state.contains(listingId);
}

final favouritesProvider = NotifierProvider<FavouritesNotifier, Set<String>>(FavouritesNotifier.new);

/// The buyer's favourited listings, hydrated from [catalogRepositoryProvider]
/// — the Favourites screen watches this rather than the raw id set.
final favouriteListingsProvider = FutureProvider<List<Listing>>((ref) async {
  final ids = ref.watch(favouritesProvider);
  final repository = ref.watch(catalogRepositoryProvider);
  final listings = await Future.wait(ids.map(repository.fetchListingById));
  return listings.whereType<Listing>().toList();
});
