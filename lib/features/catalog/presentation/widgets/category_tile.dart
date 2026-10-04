import 'package:flutter/material.dart';

import '../../../../core/widgets/skeleton_box.dart';
import '../../domain/service_category.dart';

/// Maps a [ServiceCategory.iconKey] to an actual icon + accent color.
/// Kept in the presentation layer so the domain model stays Flutter-free.
class _CategoryStyle {
  const _CategoryStyle(this.icon, this.tint);
  final IconData icon;
  final Color tint;
}

const _styles = <String, _CategoryStyle>{
  'repair': _CategoryStyle(Icons.build_outlined, Color(0xFF3B82F6)),
  'cleaning': _CategoryStyle(Icons.cleaning_services_outlined, Color(0xFF06B6D4)),
  'design': _CategoryStyle(Icons.brush_outlined, Color(0xFFA855F7)),
  'health': _CategoryStyle(Icons.local_hospital_outlined, Color(0xFFEF4444)),
  'tech': _CategoryStyle(Icons.laptop_mac_outlined, Color(0xFF1BAE5C)),
  'education': _CategoryStyle(Icons.school_outlined, Color(0xFFF59E0B)),
  'beauty': _CategoryStyle(Icons.spa_outlined, Color(0xFFEC4899)),
  'delivery': _CategoryStyle(Icons.local_shipping_outlined, Color(0xFF0EA5E9)),
  'legal': _CategoryStyle(Icons.gavel_outlined, Color(0xFF6366F1)),
  'more': _CategoryStyle(Icons.grid_view_rounded, Color(0xFF64748B)),
};

class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category, this.onTap});

  final ServiceCategory category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = _styles[category.iconKey] ?? _styles['more']!;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: style.tint.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(style.icon, color: style.tint, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            category.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

/// Placeholder with [CategoryTile]'s exact icon-box + label shape, used
/// while [ServiceCategory] data is loading.
class CategoryTileSkeleton extends StatelessWidget {
  const CategoryTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SkeletonBox(width: 56, height: 56, borderRadius: 16),
        SizedBox(height: 8),
        SkeletonBox(width: 48, height: 12, borderRadius: 4),
      ],
    );
  }
}
