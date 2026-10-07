import 'package:flutter/material.dart';

import 'skeleton_box.dart';

/// Placeholder for [ListingDetailScreen]/[ServiceDetailScreen] while their
/// `listingByIdProvider` future resolves — same gallery aspect ratio and
/// text-block rhythm as the real page, so the screen doesn't jump in size
/// once the listing arrives.
class DetailScreenSkeleton extends StatelessWidget {
  const DetailScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const AspectRatio(aspectRatio: 4 / 3, child: SkeletonBox(borderRadius: 0)),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              SkeletonBox(width: double.infinity, height: 18),
              SizedBox(height: 10),
              SkeletonBox(width: 160, height: 14),
              SizedBox(height: 20),
              SkeletonBox(width: double.infinity, height: 44),
              SizedBox(height: 20),
              SkeletonBox(width: double.infinity, height: 14),
              SizedBox(height: 8),
              SkeletonBox(width: double.infinity, height: 14),
              SizedBox(height: 8),
              SkeletonBox(width: 220, height: 14),
              SizedBox(height: 28),
            ],
          ),
        ),
      ],
    );
  }
}
