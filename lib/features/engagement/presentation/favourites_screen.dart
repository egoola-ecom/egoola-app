import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../../cart/data/cart_providers.dart';
import '../../catalog/domain/listing.dart';
import '../data/favourites_providers.dart';

/// "Your Favorite Services / Products" — production renders this as a
/// table (S\L, thumbnail, title/details, price, a quantity stepper, total
/// price, and a Cart/Delete action column per `favourit.blade.php`), not a
/// card grid. Reusing [ListingCard] here in an earlier pass was a guess
/// that didn't match production's real layout — this screen is now a plain
/// list of rows that mirrors those table columns instead.
///
/// The action column isn't the same for every row: reading the Blade file's
/// branches (`@elseif ($item->product_id)` / `used_mall_id` / ... vs
/// `@elseif ($item->service_id)`) shows products get a quantity stepper and
/// a cart-add icon, but services never do — a favourited service instead
/// gets an "Order" link straight to `service-order.create` (this app's
/// Hire screen). There's no shopping-cart concept for services at all in
/// production, so [_FavouriteRow] branches on [Listing.kind] to match.
///
/// The real page renders its title as a plain centered `<h3>` inside the
/// shared layout, not a page header bar — which is also why this screen is
/// nested inside the shell (`/profile/favourites`) instead of being a
/// standalone route. Unlike production, this screen still gets a real
/// `AppBar` so there's a back button.
class FavouritesScreen extends ConsumerStatefulWidget {
  const FavouritesScreen({super.key});

  @override
  ConsumerState<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends ConsumerState<FavouritesScreen> {
  final Map<String, int> _quantities = {};

  int _quantityFor(String listingId) => _quantities[listingId] ?? 1;

  @override
  Widget build(BuildContext context) {
    final listingsAsync = ref.watch(favouriteListingsProvider);

    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: listingsAsync.when(
        data: (listings) {
          if (listings.isEmpty) {
            return const EmptyState(
              icon: Icons.star_border_rounded,
              message: 'Woops ...!\nFavourit Not Found.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: listings.length + 1,
            separatorBuilder: (context, index) => const Divider(height: 24),
            itemBuilder: (context, index) {
              if (index == 0) {
                return const Center(
                  child: Text('Your Favorite Services / Products', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                );
              }
              final listing = listings[index - 1];
              void onTap() => context.push(
                    listing.kind == ListingKind.service ? '/service/${listing.id}' : '/listing/${listing.id}',
                  );
              void onDelete() => ref.read(favouritesProvider.notifier).toggle(listing.id);

              if (listing.kind == ListingKind.service) {
                return _ServiceFavouriteRow(listing: listing, onTap: onTap, onDelete: onDelete);
              }

              final quantity = _quantityFor(listing.id);
              return _ProductFavouriteRow(
                listing: listing,
                quantity: quantity,
                onTap: onTap,
                onIncrement: () => setState(() => _quantities[listing.id] = quantity + 1),
                onDecrement: quantity > 1 ? () => setState(() => _quantities[listing.id] = quantity - 1) : null,
                onAddToCart: () {
                  ref.read(cartItemsProvider.notifier).add(listing, quantity: quantity);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${listing.title} added to cart')),
                  );
                },
                onDelete: onDelete,
              );
            },
          );
        },
        loading: () => const _FavouritesSkeleton(),
        error: (e, s) => const Center(child: Text('Could not load your favourites.')),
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
      itemBuilder: (context, index) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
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

class _FavouriteThumbnail extends StatelessWidget {
  const _FavouriteThumbnail({required this.listing, required this.onTap});

  final Listing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(listing.imageUrl, width: 72, height: 72, fit: BoxFit.cover),
      ),
    );
  }
}

class _ProductFavouriteRow extends StatelessWidget {
  const _ProductFavouriteRow({
    required this.listing,
    required this.quantity,
    required this.onTap,
    required this.onIncrement,
    required this.onDecrement,
    required this.onAddToCart,
    required this.onDelete,
  });

  final Listing listing;
  final int quantity;
  final VoidCallback onTap;
  final VoidCallback onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback onAddToCart;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final totalPrice = listing.price * quantity;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FavouriteThumbnail(listing: listing, onTap: onTap),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onTap,
                child: Text(
                  listing.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
              const SizedBox(height: 4),
              Text('BDT ${listing.price.toStringAsFixed(0)} ৳', style: const TextStyle(color: Colors.black54, fontSize: 13)),
              const SizedBox(height: 8),
              Row(
                children: [
                  _StepperButton(icon: Icons.remove, onTap: onDecrement),
                  SizedBox(width: 28, child: Text('$quantity', textAlign: TextAlign.center)),
                  _StepperButton(icon: Icons.add, onTap: onIncrement),
                  const SizedBox(width: 12),
                  Text('BDT ${totalPrice.toStringAsFixed(0)} ৳', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                ],
              ),
            ],
          ),
        ),
        Column(
          children: [
            IconButton(
              onPressed: onAddToCart,
              icon: const Icon(Icons.shopping_cart_outlined, color: AppTheme.primaryGreen),
              tooltip: 'Add to cart',
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
              tooltip: 'Remove',
            ),
          ],
        ),
      ],
    );
  }
}

/// A favourited service's row — no cart, no quantity: production's
/// `favourit.blade.php` sends a service straight to
/// `service-order.create` (this app's Hire screen) instead.
class _ServiceFavouriteRow extends StatelessWidget {
  const _ServiceFavouriteRow({required this.listing, required this.onTap, required this.onDelete});

  final Listing listing;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FavouriteThumbnail(listing: listing, onTap: onTap),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onTap,
                child: Text(
                  listing.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
              const SizedBox(height: 4),
              Text(listing.formattedPrice, style: const TextStyle(color: Colors.black54, fontSize: 13)),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => context.push('/hire/${listing.id}'),
                child: const Text('Order'),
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

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(border: Border.all(color: const Color(0xFFD8DDDA)), borderRadius: BorderRadius.circular(6)),
        child: Icon(icon, size: 14, color: onTap == null ? Colors.black26 : Colors.black87),
      ),
    );
  }
}
