import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../../catalog/domain/listing.dart';
import '../data/favourites_providers.dart';

/// "Your Favorite Services / Products" — the buyer's saved listings from
/// `GET /buyer/favourites/`, with All / Products / Services tabs and a
/// "Load more" button. Rows follow production's table layout: thumbnail,
/// title, price and a per-kind action (products open their page to pick a
/// variant before adding to the cart; services go to Order).
///
/// A favourite whose listing went private simply drops out of this list and
/// comes back once it is visible again — nothing to restore.
class FavouritesScreen extends ConsumerStatefulWidget {
  const FavouritesScreen({super.key});

  @override
  ConsumerState<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends ConsumerState<FavouritesScreen> {
  String _tab = 'all';

  static const _tabs = [('all', 'All'), ('product', 'Products'), ('service', 'Services')];

  Future<void> _remove(Listing listing) async {
    await ref.read(favouritesProvider.notifier).toggle(listing.id);
    ref.read(favouriteFeedProvider(_tab).notifier).removeLocal(listing.id);
    // The other tabs hold their own copy; refetch them next time they open.
    for (final t in _tabs) {
      if (t.$1 != _tab) ref.invalidate(favouriteFeedProvider(t.$1));
    }
  }

  @override
  Widget build(BuildContext context) {
    final feedAsync = ref.watch(favouriteFeedProvider(_tab));

    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'Your Favorite Services / Products',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Wrap(
              spacing: 8,
              children: [
                for (final t in _tabs)
                  ChoiceChip(label: Text(t.$2), selected: _tab == t.$1, onSelected: (_) => setState(() => _tab = t.$1)),
              ],
            ),
          ),
          Expanded(
            child: feedAsync.when(
              data: (feed) {
                if (feed.items.isEmpty) {
                  // Never saved anything vs. nothing of this kind.
                  return EmptyState(
                    icon: Icons.star_border_rounded,
                    message: _tab == 'all'
                        ? 'Woops ...!\nFavourit Not Found.'
                        : 'No saved ${_tab == 'product' ? 'products' : 'services'} yet.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: feed.items.length + (feed.hasMore ? 1 : 0),
                  separatorBuilder: (context, index) => const Divider(height: 24),
                  itemBuilder: (context, index) {
                    if (index == feed.items.length) {
                      return Center(
                        child: OutlinedButton(
                          onPressed: ref.read(favouriteFeedProvider(_tab).notifier).loadMore,
                          child: const Text('Load more'),
                        ),
                      );
                    }
                    final listing = feed.items[index];
                    return _FavouriteRow(listing: listing, onDelete: () => _remove(listing));
                  },
                );
              },
              loading: () => const _FavouritesSkeleton(),
              error: (e, s) => const Center(child: Text('Could not load your favourites.')),
            ),
          ),
        ],
      ),
    );
  }
}

/// Same row rhythm as the loaded list (thumbnail + two text lines) so the
/// screen doesn't resize once favourites arrive.
class _FavouritesSkeleton extends StatelessWidget {
  const _FavouritesSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      separatorBuilder: (context, index) => const Divider(height: 24),
      itemBuilder: (context, index) => const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 72, height: 72, borderRadius: 8),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: double.infinity, height: 14),
                SizedBox(height: 8),
                SkeletonBox(width: 90, height: 13),
                SizedBox(height: 10),
                SkeletonBox(width: 120, height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FavouriteRow extends StatelessWidget {
  const _FavouriteRow({required this.listing, required this.onDelete});

  final Listing listing;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isService = listing.kind == ListingKind.service;
    void open() => context.push(isService ? '/service/${listing.id}' : '/listing/${listing.id}');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: open,
          child: AppNetworkImage(url: listing.imageUrl, width: 72, height: 72, borderRadius: BorderRadius.circular(8)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: open,
                child: Text(
                  listing.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isService ? 'from ${listing.formattedPrice}' : listing.formattedPrice,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
              const SizedBox(height: 8),
              isService
                  ? OutlinedButton(onPressed: () => context.push('/hire/${listing.id}'), child: const Text('Order'))
                  : OutlinedButton.icon(
                      onPressed: open,
                      icon: const Icon(Icons.shopping_cart_outlined, size: 18, color: AppTheme.primaryGreen),
                      label: const Text('Add to cart'),
                    ),
            ],
          ),
        ),
        IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
          tooltip: 'Remove',
        ),
      ],
    );
  }
}
