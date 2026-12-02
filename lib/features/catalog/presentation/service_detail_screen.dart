import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/detail_screen_skeleton.dart';
import '../../reviews/presentation/widgets/reviews_section.dart';
import '../../auth/presentation/require_sign_in.dart';
import '../../cart/data/cart_providers.dart';
import '../../cart/data/cart_repository.dart';
import '../../engagement/data/favourites_providers.dart';
import '../data/catalog_providers.dart';
import '../domain/gig_detail.dart';
import 'widgets/detail_image_gallery.dart';
import 'widgets/detail_spec_row.dart';

/// A single service's page — image, title, price, seller, category, rating,
/// description, and the "Service Order" call to action. Matches
/// production's single-service page section order; see
/// `doc/description_phase_1.md` for the one layout simplification made here
/// (the floating "Contact Now" button is shown as a normal row instead of
/// an overlapping floating one).
class ServiceDetailScreen extends ConsumerStatefulWidget {
  const ServiceDetailScreen({super.key, required this.listingId});

  final String listingId;

  @override
  ConsumerState<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends ConsumerState<ServiceDetailScreen> {
  String get listingId => widget.listingId;

  /// The package the buyer picked (by id) and for how long, in that package's unit.
  String? _packageId;
  int _duration = 1;
  bool _adding = false;

  Future<void> _addToCart(GigDetail gig, GigPackage package) async {
    if (!requireSignIn(context, ref)) return;
    setState(() => _adding = true);
    try {
      await ref
          .read(cartActionsProvider)
          .addGig(
            listingId: gig.id,
            packageId: package.id,
            // A fixed-price package has no duration: the server still wants one, so send 1.
            duration: package.priceType == 'fixed' ? 1 : _duration,
          );
      if (!mounted) return;
      final seller = gig.seller.id.isEmpty ? '0' : gig.seller.id;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${gig.title} added to cart'),
          action: SnackBarAction(
            label: 'View cart',
            onPressed: () => context.go('/cart/view?type=service&seller=$seller'),
          ),
        ),
      );
    } on CartException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Could not add to cart. Please try again.')));
      }
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gigAsync = ref.watch(gigDetailProvider(listingId));

    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: gigAsync.when(
        data: (gig) {
          if (gig == null) {
            return const Center(child: Text('This service could not be found.'));
          }
          final low = gig.lowestPackage;
          final chosen = gig.packages.where((p) => p.id == _packageId).firstOrNull ?? low;
          final chosenUnit = priceUnitLabel(chosen?.priceType);
          final unit = priceUnitLabel(low?.priceType);

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              DetailImageGallery(
                mainImageUrl: gig.imageUrls.isEmpty ? '' : gig.imageUrls.first,
                galleryImageUrls: gig.imageUrls.length > 1 ? gig.imageUrls.sublist(1) : const [],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(gig.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.25)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: gig.seller.id.isEmpty ? null : () => context.push('/seller/${gig.seller.id}'),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundImage: gig.seller.avatarUrl.isEmpty
                                      ? null
                                      : NetworkImage(gig.seller.avatarUrl),
                                  child: gig.seller.avatarUrl.isEmpty
                                      ? const Icon(Icons.person_outline, size: 18)
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Seller : ${gig.seller.name}',
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Starting a new chat isn't available yet — open an existing one from Chat History.",
                              ),
                            ),
                          ),
                          child: const Text('Contact Now'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        low == null
                            ? 'Price on request'
                            : 'from BDT ${low.discountedPrice.toStringAsFixed(0)} ৳${unit == null ? '' : ' / $unit'}',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const Divider(height: 28),
                    DetailSpecRow(
                      leftLabel: 'Category:',
                      leftValue: gig.categoryName.isEmpty ? '—' : gig.categoryName,
                      rightLabel: 'Delivery:',
                      rightValue: gig.deliveryDays == null ? '—' : '${gig.deliveryDays} day(s)',
                    ),
                    DetailSpecRow(
                      leftLabel: 'District:',
                      leftValue: gig.city ?? gig.state ?? '—',
                      rightLabel: 'Thana:',
                      rightValue: gig.thana ?? '—',
                    ),
                    if (gig.urgent == true || gig.availableFrom != null || gig.availableTo != null)
                      DetailSpecRow(
                        leftLabel: 'Urgent:',
                        leftValue: gig.urgent == true ? 'Yes' : 'No',
                        rightLabel: 'Available:',
                        rightValue: [gig.availableFrom, gig.availableTo].whereType<String>().join(' – '),
                      ),
                    if (gig.packages.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text('Packages', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      for (final package in gig.packages)
                        _PackageRow(
                          package: package,
                          selected: chosen?.id == package.id,
                          onTap: () => setState(() {
                            _packageId = package.id;
                            _duration = 1;
                          }),
                        ),
                      if (chosen != null && chosen.priceType != 'fixed')
                        Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 8),
                          child: Row(
                            children: [
                              Text(
                                'Duration${chosenUnit == null ? '' : ' (${chosenUnit}s)'}',
                                style: const TextStyle(color: Color(0xFF808080), fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                onPressed: _duration > 1 ? () => setState(() => _duration--) : null,
                                icon: const Icon(Icons.remove_circle_outline),
                                tooltip: 'Decrease duration',
                              ),
                              Text('$_duration', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                              IconButton(
                                onPressed: () => setState(() => _duration++),
                                icon: const Icon(Icons.add_circle_outline),
                                tooltip: 'Increase duration',
                              ),
                            ],
                          ),
                        ),
                    ],
                    if (gig.packageIncludes != null && gig.packageIncludes!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text('Package Includes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text(gig.packageIncludes!, style: const TextStyle(height: 1.5)),
                    ],
                    const SizedBox(height: 20),
                    const Text('Service Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(
                      gig.description.isEmpty ? 'No additional description provided by the seller.' : gig.description,
                      style: const TextStyle(height: 1.5),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: chosen == null || _adding ? null : () => _addToCart(gig, chosen),
                          icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                          label: const Text('Add To Cart'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            if (!requireSignIn(context, ref)) return;
                            final saved = await ref.read(favouritesProvider.notifier).toggle(gig.id);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(saved ? 'Added to Favourites' : 'Removed from Favourites')),
                            );
                          },
                          icon: Icon(
                            ref.watch(favouritesProvider).contains(gig.id)
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: 18,
                          ),
                          label: const Text('Favourit'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => context.push('/hire/$listingId'),
                        child: const Padding(padding: EdgeInsets.symmetric(vertical: 4), child: Text('Service Order')),
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
              ReviewsSection(listingId: listingId),
            ],
          );
        },
        loading: () => const DetailScreenSkeleton(),
        error: (e, s) => const Center(child: Text('Could not load this service.')),
      ),
    );
  }
}

class _PackageRow extends StatelessWidget {
  const _PackageRow({required this.package, required this.selected, required this.onTap});

  final GigPackage package;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unit = priceUnitLabel(package.priceType);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? const Color(0xFF1BAE5C) : const Color(0xFFE7EBE9),
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    package.priceType[0].toUpperCase() + package.priceType.substring(1),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (package.isDiscountActive && package.price > package.discountedPrice)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      '${package.price.toStringAsFixed(0)} ৳',
                      style: const TextStyle(color: Colors.black45, decoration: TextDecoration.lineThrough),
                    ),
                  ),
                Text(
                  'BDT ${package.discountedPrice.toStringAsFixed(0)} ৳${unit == null ? '' : ' / $unit'}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            if (package.description != null && package.description!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(package.description!, style: const TextStyle(color: Colors.black54, fontSize: 13)),
            ],
          ],
        ),
      ),
    );
  }
}
