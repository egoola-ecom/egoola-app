/// Contract for anything that can hold which listing ids the buyer has
/// favourited — mirrors production's `Favourit` table (one row per
/// user+listing), kept in memory here since there's no backend yet.
abstract class FavouritesRepository {
  Set<String> get listingIds;

  /// Adds the id if it isn't favourited yet, removes it if it is — matches
  /// the single heart-icon toggle used everywhere it appears (a listing
  /// card, a listing's detail page).
  void toggle(String listingId);

  bool contains(String listingId);
}
