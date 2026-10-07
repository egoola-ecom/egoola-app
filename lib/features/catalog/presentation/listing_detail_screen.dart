import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/detail_screen_skeleton.dart';
import '../../cart/data/cart_providers.dart';
import '../../engagement/data/favourites_providers.dart';
import '../data/catalog_providers.dart';
import '../data/mock_catalog_repository.dart';
import '../domain/listing.dart';
import 'widgets/detail_image_gallery.dart';
import 'widgets/detail_spec_row.dart';

/// A single product's page — one shared screen that adapts to whichever of
/// the 5 product types (Used Mall, Village Product, Retail Shop, Wholesale
/// Shop, Brand Wall) the listing belongs to, since production uses near
/// identical markup for all five and only duplicates it across separate
/// Blade templates. "You may also like" is intentionally left out — on
/// production it's hidden on mobile screens too (a `d-none d-md-block`
/// class), so leaving it out here is matching the real mobile page, not a
/// cut corner.
class ListingDetailScreen extends ConsumerWidget {
  const ListingDetailScreen({super.key, required this.listingId});

  final String listingId;

  void _comingSoon(BuildContext context, String label, String phase) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label arrives in $phase')),
    );
  }

  void _addToCart(BuildContext context, WidgetRef ref, Listing listing) {
    ref.read(cartItemsProvider.notifier).add(listing);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${listing.title} added to cart')),
    );
  }

  void _toggleFavourite(BuildContext context, WidgetRef ref, Listing listing) {
    ref.read(favouritesProvider.notifier).toggle(listing.id);
    final isFavourite = ref.read(favouritesProvider).contains(listing.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isFavourite ? 'Added to Favourites' : 'Removed from Favourites')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listingAsync = ref.watch(listingByIdProvider(listingId));
    final favourites = ref.watch(favouritesProvider);

    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: listingAsync.when(
        data: (listing) {
          if (listing == null) {
            return const Center(child: Text('This product could not be found.'));
          }
          final category = listing.categoryId == null ? null : MockCatalogRepository.findCategory(listing.categoryId!);

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text('Product Information', style: TextStyle(color: Color(0xFF1BAE5C), fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              DetailImageGallery(mainImageUrl: listing.imageUrl, galleryImageUrls: listing.galleryImageUrls),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(listing.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, height: 1.25)),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      color: const Color(0xFFF2F3F2),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Text('Price', style: TextStyle(color: Color(0xFF808080), fontSize: 16)),
                          const SizedBox(width: 16),
                          Text(listing.formattedPrice, style: const TextStyle(color: Colors.redAccent, fontSize: 18, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    DetailSpecRow(
                      leftLabel: 'Category',
                      leftValue: category?.name ?? '—',
                      rightLabel: 'Sub Category',
                      rightValue: listing.subCategoryName ?? '—',
                    ),
                    DetailSpecRow(
                      leftLabel: 'District',
                      leftValue: listing.district,
                      rightLabel: 'Thana',
                      rightValue: listing.thana,
                    ),
                    const DetailSpecRow(
                      leftLabel: 'Payment Terms',
                      leftValue: 'Bkash, Nogod, Visa, Mastercard',
                    ),
                    const SizedBox(height: 8),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Text('Product Description', style: TextStyle(color: Color(0xFF808080), fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(listing.description, style: const TextStyle(height: 1.5)),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _toggleFavourite(context, ref, listing),
                          icon: Icon(
                            favourites.contains(listing.id) ? Icons.star_rounded : Icons.star_border_rounded,
                            size: 18,
                          ),
                          label: const Text('Favourit'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _comingSoon(context, 'Sharing', 'a later phase'),
                          icon: const Icon(Icons.share_outlined, size: 18),
                          label: const Text('Share'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _addToCart(context, ref, listing),
                          icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                          label: const Text('Add To Cart'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              ref.read(cartItemsProvider.notifier).add(listing);
                              // `go`, not `push`: pushing a nested branch
                              // route (here, Cart's 'checkout' child) from a
                              // different branch's context lands on that
                              // branch's root instead of the nested route
                              // when the target branch hasn't been visited
                              // yet this session — a go_router
                              // StatefulShellRoute quirk. `go` forces a full
                              // route-tree resolution instead.
                              context.go('/cart/checkout');
                            },
                            child: const Text('Start Order'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Starting a new chat isn't available yet — open an existing one from Chat History.")),
                            ),
                            icon: const Icon(Icons.mail_outline_rounded, size: 18),
                            label: const Text('Contact Supplier'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const DetailScreenSkeleton(),
        error: (e, s) => const Center(child: Text('Could not load this product.')),
      ),
    );
  }
}
