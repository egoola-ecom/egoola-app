import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets/catalog_filter_sheet.dart';
import 'widgets/listing_feed.dart';
import '../data/catalog_providers.dart';
import '../domain/listing.dart';

/// The search results page, reached from Home's search box.
///
/// Production's search box submits a GET form straight to the listing
/// page with a `?search=` query — there's no separate dedicated search
/// screen there, it's the same listing feed, just filtered. We give it its
/// own route for clarity, but the shape (a text field at the top, then the
/// same feed grid) is the same idea.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialQuery);
  late String _query = widget.initialQuery;
  CatalogFilters _filters = CatalogFilters.empty;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final term = _query.trim();
    final pq = productQuery(
      search: term,
      priceMin: _filters.priceMin,
      priceMax: _filters.priceMax,
      country: _filters.country,
      state: _filters.state,
      city: _filters.city,
      thana: _filters.thana,
      ordering: _filters.ordering,
    );
    final gq = gigQuery(
      search: term,
      priceMin: _filters.priceMin,
      priceMax: _filters.priceMax,
      country: _filters.country,
      state: _filters.state,
      city: _filters.city,
      thana: _filters.thana,
      ordering: _filters.ordering,
    );
    final productsAsync = term.isEmpty ? null : ref.watch(productFeedProvider(pq));
    final gigsAsync = term.isEmpty ? null : ref.watch(gigFeedProvider(gq));
    final products = productsAsync?.value;
    final gigs = gigsAsync?.value;
    final AsyncValue<List<Listing>>? resultsAsync = productsAsync == null || gigsAsync == null
        ? null
        : productsAsync.hasError || gigsAsync.hasError
        ? AsyncValue.error(productsAsync.error ?? gigsAsync.error!, StackTrace.empty)
        : products == null || gigs == null
        ? const AsyncValue.loading()
        : AsyncValue.data([...gigs.items, ...products.items]);
    final hasMore = (products?.hasMore ?? false) || (gigs?.hasMore ?? false);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _controller,
                autofocus: widget.initialQuery.isEmpty,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'What are you looking for ...',
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFD8DDDA)),
                  ),
                  prefixIcon: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () => setState(() => _query = _controller.text),
                  ),
                ),
              ),
            ),
            if (_query.isNotEmpty)
              CatalogFilterBar(
                isProduct: null,
                values: _filters,
                onChanged: (next) => setState(() => _filters = next),
              ),
            Expanded(
              child: _query.isEmpty
                  ? const Center(
                      child: Text('Search for a service or product', style: TextStyle(color: Colors.black45)),
                    )
                  : SingleChildScrollView(
                      child: ListingFeed(
                        listingsAsync: resultsAsync!,
                        itemLabel: 'Results',
                        totalCount: products == null || gigs == null ? null : products.count + gigs.count,
                        onLoadMore: hasMore
                            ? () {
                                ref.read(productFeedProvider(pq).notifier).loadMore();
                                ref.read(gigFeedProvider(gq).notifier).loadMore();
                              }
                            : null,
                        showSortDropdown: false,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
