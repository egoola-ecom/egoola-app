import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/detail_screen_skeleton.dart';
import '../../reviews/data/review_providers.dart';
import '../../reviews/domain/review.dart';
import '../data/catalog_providers.dart';
import '../data/mock_catalog_repository.dart';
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
    final listingAsync = ref.watch(listingByIdProvider(listingId));
    final reviews = ref.watch(reviewsForListingProvider(listingId));

    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: listingAsync.when(
        data: (listing) {
          if (listing == null) {
            return const Center(child: Text('This service could not be found.'));
          }
          final category = listing.categoryId == null ? null : MockCatalogRepository.findCategory(listing.categoryId!);

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              DetailImageGallery(mainImageUrl: listing.imageUrl, galleryImageUrls: listing.galleryImageUrls),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(listing.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.25)),
                    const SizedBox(height: 4),
                    Text('Posted was: ${listing.postedLabel}', style: const TextStyle(color: Colors.black45, fontSize: 12.5)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        CircleAvatar(radius: 18, backgroundImage: NetworkImage(listing.sellerAvatarUrl)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text('Seller : ${listing.sellerName}', style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        OutlinedButton(
                          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Starting a new chat isn't available yet — open an existing one from Chat History.")),
                          ),
                          child: const Text('Contact Now'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(listing.formattedPrice, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                    ),
                    const Divider(height: 28),
                    DetailSpecRow(
                      leftLabel: 'Category:',
                      leftValue: category?.name ?? '—',
                      rightLabel: 'Sub-Category:',
                      rightValue: listing.subCategoryName ?? '—',
                    ),
                    DetailSpecRow(
                      leftLabel: 'District:',
                      leftValue: listing.district,
                      rightLabel: 'Thana:',
                      rightValue: listing.thana,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ...List.generate(5, (i) {
                          final filled = i < listing.rating.round();
                          return Icon(filled ? Icons.star_rounded : Icons.star_border_rounded, color: const Color(0xFFFFB020), size: 20);
                        }),
                        const SizedBox(width: 8),
                        Text('(${listing.reviewCount} Review)', style: const TextStyle(color: Colors.black54)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Service Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(listing.description, style: const TextStyle(height: 1.5)),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => context.push('/hire/$listingId'),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Text('Service Order'),
                        ),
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
                      for (final review in reviews) ...[
                        _ReviewRow(review: review),
                        const Divider(height: 24),
                      ],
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
            Expanded(child: Text(review.reviewerName, style: const TextStyle(fontWeight: FontWeight.w700))),
            Text(DateFormat('MMM d, yyyy').format(review.createdAt), style: const TextStyle(color: Colors.black45, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: List.generate(5, (i) {
            final filled = i < review.rating.round();
            return Icon(filled ? Icons.star_rounded : Icons.star_border_rounded, color: AppTheme.ratingStarColor, size: 16);
          }),
        ),
        const SizedBox(height: 6),
        Text(review.comment, style: const TextStyle(height: 1.4)),
      ],
    );
  }
}
