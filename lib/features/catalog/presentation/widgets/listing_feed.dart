import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/listing.dart';
import 'listing_card.dart';

enum _SortOption { none, priceLowHigh, priceHighLow, ratingHighLow }

/// The "{N} Services/Products Available" counter, a "Short By" dropdown, and
/// a 2-column grid of [ListingCard]s — the shared feed shape used by Home's
/// main feed, the category listing screen, and search results.
class ListingFeed extends StatefulWidget {
  const ListingFeed({
    super.key,
    required this.listingsAsync,
    required this.itemLabel,
    this.totalCount,
    this.onLoadMore,
    this.showSortDropdown = true,
  });

  final AsyncValue<List<Listing>> listingsAsync;
  final String itemLabel;

  /// Server-side total, when the list is paged (else the loaded length is shown).
  final int? totalCount;

  /// Shown as a "Load more" button when non-null (more pages exist).
  final VoidCallback? onLoadMore;

  /// False when the caller already offers real server-side ordering (see
  /// `CatalogFilterBar`) — the client-side 3-option dropdown would otherwise
  /// double up on it.
  final bool showSortDropdown;

  @override
  State<ListingFeed> createState() => _ListingFeedState();
}

class _ListingFeedState extends State<ListingFeed> {
  _SortOption _sort = _SortOption.none;

  List<Listing> _sorted(List<Listing> listings) {
    final copy = [...listings];
    switch (_sort) {
      case _SortOption.priceLowHigh:
        copy.sort((a, b) => a.price.compareTo(b.price));
      case _SortOption.priceHighLow:
        copy.sort((a, b) => b.price.compareTo(a.price));
      case _SortOption.ratingHighLow:
        copy.sort((a, b) => b.rating.compareTo(a.rating));
      case _SortOption.none:
        break;
    }
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    return widget.listingsAsync.when(
      data: (listings) {
        final sorted = _sorted(listings);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: const TextStyle(fontSize: 14, color: Colors.black87),
                          children: [
                            TextSpan(
                              text: '${widget.totalCount ?? listings.length} ',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            TextSpan(text: '${widget.itemLabel} '),
                            const TextSpan(
                              text: 'Available',
                              style: TextStyle(color: Color(0xFF1BAE5C), fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (widget.showSortDropdown)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Short By ', style: TextStyle(fontSize: 12, color: Colors.black54)),
                          DropdownButtonHideUnderline(
                            child: DropdownButton<_SortOption>(
                              value: _sort,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black87),
                              selectedItemBuilder: (context) => const [
                                Text('Select Short', overflow: TextOverflow.ellipsis),
                                Text('Price: Low-High', overflow: TextOverflow.ellipsis),
                                Text('Price: High-Low', overflow: TextOverflow.ellipsis),
                                Text('Rating', overflow: TextOverflow.ellipsis),
                              ],
                              items: const [
                                DropdownMenuItem(value: _SortOption.none, child: Text('Select Short')),
                                DropdownMenuItem(value: _SortOption.priceLowHigh, child: Text('Price: Low to High')),
                                DropdownMenuItem(value: _SortOption.priceHighLow, child: Text('Price: High to Low')),
                                DropdownMenuItem(value: _SortOption.ratingHighLow, child: Text('Rating')),
                              ],
                              onChanged: (v) => setState(() => _sort = v ?? _SortOption.none),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (sorted.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text('No results found.', style: TextStyle(color: Colors.black45)),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sorted.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.55,
                  ),
                  itemBuilder: (context, index) {
                    final listing = sorted[index];
                    return ListingCard(
                      listing: listing,
                      onTap: () => context.push(
                        listing.kind == ListingKind.service ? '/service/${listing.id}' : '/listing/${listing.id}',
                      ),
                    );
                  },
                ),
              if (widget.onLoadMore != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: OutlinedButton(onPressed: widget.onLoadMore, child: const Text('Load more')),
                  ),
                ),
            ],
          ),
        );
      },
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 6,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.55,
          ),
          itemBuilder: (context, _) => const ListingCardSkeleton(),
        ),
      ),
      error: (e, s) => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: Text('Could not load listings.')),
      ),
    );
  }
}
