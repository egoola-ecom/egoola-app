import 'favourites_repository.dart';

class MockFavouritesRepository implements FavouritesRepository {
  final Set<String> _ids = {};

  @override
  Set<String> get listingIds => Set.unmodifiable(_ids);

  @override
  void toggle(String listingId) {
    if (!_ids.remove(listingId)) {
      _ids.add(listingId);
    }
  }

  @override
  bool contains(String listingId) => _ids.contains(listingId);
}
