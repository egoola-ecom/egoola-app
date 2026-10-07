import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets/listing_feed.dart';
import '../data/catalog_providers.dart';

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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(searchResultsProvider(_query));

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
            Expanded(
              child: _query.isEmpty
                  ? const Center(
                      child: Text('Search for a service or product', style: TextStyle(color: Colors.black45)),
                    )
                  : SingleChildScrollView(
                      child: ListingFeed(listingsAsync: resultsAsync, itemLabel: 'Results'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
