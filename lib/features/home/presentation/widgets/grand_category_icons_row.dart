import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/skeleton_box.dart';
import '../../../catalog/data/catalog_providers.dart';
import '../../../catalog/domain/grand_category.dart';
import '../../../catalog/domain/marketplace_mode.dart';

const _icons = <String, IconData>{
  'used_mall': Icons.shopping_cart_outlined,
  'village_product': Icons.public_outlined,
  'retail_shop': Icons.storefront_outlined,
  'wholesale_shop': Icons.local_shipping_outlined,
  'brand_wall': Icons.handshake_outlined,
};

/// The row of 5 product-marketplace icons (Used Mall, Village Product,
/// Retail Shop, Wholesale Shop, Brand Wall) shown under the banner.
///
/// Unlike the category grid further down, this row is always visible no
/// matter which marketplace mode is active. Tapping one switches into
/// Products mode and opens that sub-section's own screen — matching
/// production, where each of the 5 is a distinct page
/// (`/products/{slug}`), not Home's own content changing in place. There's
/// no separate visible Products/Services switch on mobile (the real one is
/// CSS-hidden below 992px); this row + the Home tab are the only way to
/// move between the two marketplaces.
class GrandCategoryIconsRow extends ConsumerWidget {
  const GrandCategoryIconsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grandCategoriesAsync = ref.watch(grandCategoriesProvider);
    final mode = ref.watch(marketplaceModeProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: grandCategoriesAsync.when(
        data: (categories) => Row(
          children: [
            for (final category in categories)
              Expanded(
                child: _GrandCategoryItem(
                  category: category,
                  isActive: mode == MarketplaceMode.products,
                  onTap: () {
                    ref.read(marketplaceModeProvider.notifier).set(MarketplaceMode.products);
                    context.push('/products/${category.id}', extra: category.name);
                  },
                ),
              ),
          ],
        ),
        loading: () => Row(
          children: List.generate(5, (_) => const Expanded(child: _GrandCategorySkeleton())),
        ),
        error: (e, s) => const SizedBox.shrink(),
      ),
    );
  }
}

class _GrandCategoryItem extends StatelessWidget {
  const _GrandCategoryItem({required this.category, required this.isActive, required this.onTap});

  final GrandCategory category;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? const Color(0xFF1BAE5C) : Colors.black87;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icons[category.iconKey] ?? Icons.category_outlined, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            category.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(fontSize: 9.5, color: color, fontWeight: FontWeight.w600, height: 1.15),
          ),
        ],
      ),
    );
  }
}

class _GrandCategorySkeleton extends StatelessWidget {
  const _GrandCategorySkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SkeletonBox(width: 26, height: 26, borderRadius: 6),
        SizedBox(height: 6),
        SkeletonBox(width: 40, height: 10),
      ],
    );
  }
}
