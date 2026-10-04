import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/responsive_center.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../catalog/data/catalog_providers.dart';
import '../../../catalog/presentation/widgets/listing_card.dart';

/// A horizontally-scrolling, two-row grid of trending listings.
///
/// Like [FeaturedSection]'s rail, this reserves a fixed-height region
/// (independent of item count) up front, so the loading skeleton and the
/// loaded grid always occupy exactly the same space — nothing on the page
/// shifts when the data arrives, no matter how many items come back.
class TrendingSection extends ConsumerWidget {
  const TrendingSection({super.key});

  static const double _cardWidth = 200;
  static const double _cardHeight = 280;
  static const double _rowSpacing = 16;
  static const double _railHeight = _cardHeight * 2 + _rowSpacing;
  static const int _skeletonCount = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listingsAsync = ref.watch(trendingListingsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ResponsiveCenter(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
          child: SectionHeader(
            title: 'Trending Near You',
            subtitle: 'Recently added and in high demand',
            actionLabel: 'See all',
            onActionTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Full catalog is coming soon')),
            ),
          ),
        ),
        // `SizedBox` must sit *inside* `ResponsiveCenter` (not the other way
        // around): `Center` loosens the constraints it hands to its child,
        // so a fixed height applied above it would get loosened right back
        // before reaching the scrollable grid below.
        ResponsiveCenter(
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: _railHeight,
            child: listingsAsync.when(
              data: (listings) => GridView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: listings.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: _rowSpacing,
                  // For a horizontal scrollDirection, the grid's aspect
                  // ratio is cross-axis (height) over main-axis (width) —
                  // the reverse of the usual "width over height" intuition.
                  childAspectRatio: _cardHeight / _cardWidth,
                ),
                itemBuilder: (context, index) => ListingCard(
                  listing: listings[index],
                  width: _cardWidth,
                ),
              ),
              loading: () => GridView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _skeletonCount,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: _rowSpacing,
                  // For a horizontal scrollDirection, the grid's aspect
                  // ratio is cross-axis (height) over main-axis (width) —
                  // the reverse of the usual "width over height" intuition.
                  childAspectRatio: _cardHeight / _cardWidth,
                ),
                itemBuilder: (context, _) => const ListingCardSkeleton(width: _cardWidth),
              ),
              error: (error, stack) => const Center(child: Text('Could not load listings.')),
            ),
          ),
        ),
      ],
    );
  }
}
