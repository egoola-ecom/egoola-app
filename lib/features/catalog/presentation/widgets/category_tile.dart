import 'package:flutter/material.dart';

import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../domain/service_category.dart';

/// Leading visual for a category: its server image when it has one,
/// otherwise a neutral fallback icon.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({super.key, required this.category, this.size = 26});

  final ServiceCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = category.imageUrl;
    if (url == null) {
      return Icon(Icons.category_outlined, color: const Color(0xFF1BAE5C), size: size);
    }
    return AppNetworkImage(url: url, width: size, height: size, fit: BoxFit.contain);
  }
}

/// A single cell in the Browse Categories grid: a light gray square with a
/// centered icon and a label underneath — matches production's category
/// grid tiles (plain, same-colored cells, not individually tinted cards).
class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category, this.onTap});

  final ServiceCategory category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: const Color(0xFFF7F7F7), borderRadius: BorderRadius.circular(4)),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CategoryIcon(category: category),
            const SizedBox(height: 6),
            Text(
              category.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.15),
            ),
          ],
        ),
      ),
    );
  }
}

/// Placeholder with [CategoryTile]'s exact cell shape, used while
/// [ServiceCategory] data is loading.
class CategoryTileSkeleton extends StatelessWidget {
  const CategoryTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF7F7F7), borderRadius: BorderRadius.circular(4)),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SkeletonBox(width: 32, height: 32, borderRadius: 8),
          SizedBox(height: 10),
          SkeletonBox(width: 60, height: 12),
        ],
      ),
    );
  }
}
