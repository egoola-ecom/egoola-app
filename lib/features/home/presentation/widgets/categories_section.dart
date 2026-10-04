import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/responsive_center.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../catalog/data/catalog_providers.dart';
import '../../../catalog/presentation/widgets/category_tile.dart';

/// A fixed-height, horizontally-scrolling category rail.
///
/// The rail's height is a layout constant, independent of how many
/// categories come back or whether they've loaded yet — scrolling
/// through more/fewer items never changes the space this section
/// occupies, so nothing below it (or above, on the page) ever jumps
/// when the data arrives.
class CategoriesSection extends ConsumerWidget {
  const CategoriesSection({super.key});

  static const double _railHeight = 108;
  static const int _skeletonCount = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ResponsiveCenter(
          padding: EdgeInsets.fromLTRB(20, 28, 20, 12),
          child: SectionHeader(
            title: 'Browse Categories',
            subtitle: 'Everything you need, all in one place',
          ),
        ),
        // `SizedBox` must sit *inside* `ResponsiveCenter` (not the other way
        // around): `Center` loosens the constraints it hands to its child,
        // so a fixed height applied above it would get loosened right back
        // before reaching the scrollable rail below.
        ResponsiveCenter(
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: _railHeight,
            child: categoriesAsync.when(
              data: (categories) => ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: categories.length,
                separatorBuilder: (context, _) => const SizedBox(width: 20),
                itemBuilder: (context, index) => CategoryTile(category: categories[index]),
              ),
              loading: () => ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _skeletonCount,
                separatorBuilder: (context, _) => const SizedBox(width: 20),
                itemBuilder: (context, _) => const CategoryTileSkeleton(),
              ),
              error: (error, stack) => const Center(child: Text('Could not load categories.')),
            ),
          ),
        ),
      ],
    );
  }
}
