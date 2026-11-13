import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/detail_screen_skeleton.dart';
import '../../reviews/data/review_providers.dart';
import '../../reviews/domain/review.dart';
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
class ServiceDetailScreen extends ConsumerWidget {
  const ServiceDetailScreen({super.key, required this.listingId});

  final String listingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gigAsync = ref.watch(gigDetailProvider(listingId));
    final reviews = ref.watch(reviewsForListingProvider(listingId));

    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: gigAsync.when(
        data: (gig) {
          if (gig == null) {
            return const Center(child: Text('This service could not be found.'));
          }
          final low = gig.lowestPackage;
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
                      for (final package in gig.packages) _PackageRow(package: package),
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
              Container(
                color: const Color(0xFFF6F8F7),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Reviews', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 16),
                    if (reviews.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Text('No Reviews Found', style: TextStyle(color: Colors.black45)),
                        ),
                      )
                    else
                      for (final review in reviews) ...[_ReviewRow(review: review), const Divider(height: 24)],
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const DetailScreenSkeleton(),
        error: (e, s) => const Center(child: Text('Could not load this service.')),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(review.reviewerName, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            Text(
              DateFormat('MMM d, yyyy').format(review.createdAt),
              style: const TextStyle(color: Colors.black45, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: List.generate(5, (i) {
            final filled = i < review.rating.round();
            return Icon(
              filled ? Icons.star_rounded : Icons.star_border_rounded,
              color: AppTheme.ratingStarColor,
              size: 16,
            );
          }),
        ),
        const SizedBox(height: 6),
        Text(review.comment, style: const TextStyle(height: 1.4)),
      ],
    );
  }
}

class _PackageRow extends StatelessWidget {
  const _PackageRow({required this.package});

  final GigPackage package;

  @override
  Widget build(BuildContext context) {
    final unit = priceUnitLabel(package.priceType);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE7EBE9)),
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
    );
  }
}
