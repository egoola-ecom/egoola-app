import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/responsive_center.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../catalog/data/catalog_providers.dart';
import '../../../catalog/presentation/widgets/listing_card.dart';

/// Horizontally-scrolling "popular right now" rail — egoola.com's
/// Top Seller / Top Buyer rows, unified into one clearer section.
///
/// The rail height (280) is fixed regardless of loading state or item
/// count, so this section never resizes once the real data replaces the
/// skeleton cards.
class FeaturedSection extends ConsumerWidget {
  const FeaturedSection({super.key});

  static const int _skeletonCount = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listingsAsync = ref.watch(featuredListingsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ResponsiveCenter(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
          child: SectionHeader(
            title: 'Featured Services',
            subtitle: 'Popular with buyers this week',
            actionLabel: 'See all',
            onActionTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Full catalog is coming soon')),
            ),
          ),
        ),
        SizedBox(
          height: 280,
          child: listingsAsync.when(
            data: (listings) => ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: listings.length,
              separatorBuilder: (context, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) => ListingCard(listing: listings[index]),
            ),
            loading: () => ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _skeletonCount,
              separatorBuilder: (context, _) => const SizedBox(width: 12),
              itemBuilder: (context, _) => const ListingCardSkeleton(),
            ),
            error: (error, stack) => const Center(child: Text('Could not load listings.')),
          ),
        ),
      ],
    );
  }
}
