import 'package:flutter/material.dart';

import '../../../../core/widgets/skeleton_box.dart';
import '../../domain/service_category.dart';

/// Maps a [ServiceCategory.iconKey] to an actual icon. Kept in the
/// presentation layer so the domain model stays Flutter-free.
///
/// Production draws every category with the same muted outline-icon style
/// (no per-category color), so unlike an earlier version of this widget,
/// every icon here shares one neutral tint instead of a rainbow palette.
const _icons = <String, IconData>{
  'repair': Icons.handyman_outlined,
  'cleaning': Icons.cleaning_services_outlined,
  'installations': Icons.construction_outlined,
  'design': Icons.brush_outlined,
  'rent': Icons.event_outlined,
  'health': Icons.medical_services_outlined,
  'engineering': Icons.engineering_outlined,
  'legal': Icons.balance_outlined,
  'tech': Icons.computer_outlined,
  'online_apps': Icons.apps_outlined,
  'consultancy': Icons.groups_outlined,
  'writing': Icons.edit_note_outlined,
  'video': Icons.videocam_outlined,
  'marketing': Icons.campaign_outlined,
  'music': Icons.music_note_outlined,
  'beauty': Icons.spa_outlined,
  'education': Icons.school_outlined,
  'delivery': Icons.local_shipping_outlined,
  'job': Icons.work_outline_rounded,
  'print': Icons.print_outlined,
  'others': Icons.more_horiz_rounded,
  'travel': Icons.flight_outlined,
  'womens_fashion': Icons.checkroom_outlined,
  'health_beauty': Icons.face_retouching_natural_outlined,
  'watches_bags': Icons.watch_outlined,
  'mens_fashion': Icons.man_outlined,
  'mother_baby': Icons.child_friendly_outlined,
  'electronics_devices': Icons.devices_outlined,
  'tv_home': Icons.tv_outlined,
  'electronic_accessories': Icons.cable_outlined,
  'groceries': Icons.local_grocery_store_outlined,
  'home_lifestyle': Icons.chair_outlined,
  'books': Icons.menu_book_outlined,
  'sports_outdoors': Icons.sports_basketball_outlined,
  'automotive': Icons.two_wheeler_outlined,
};

/// Resolves a [ServiceCategory.iconKey] to an actual icon — shared with
/// [CategoryTile] by anything else that renders a category row (e.g. the
/// category drawer and the subcategory two-pane navigator).
IconData iconForCategory(String iconKey) => _icons[iconKey] ?? Icons.category_outlined;

/// A single cell in the Browse Categories grid: a light gray square with a
/// centered icon and a label underneath — matches production's category
/// grid tiles (plain, same-colored cells, not individually tinted cards).
class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category, this.onTap});

  final ServiceCategory category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final icon = iconForCategory(category.iconKey);
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(4),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF1BAE5C), size: 26),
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
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(4),
      ),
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
