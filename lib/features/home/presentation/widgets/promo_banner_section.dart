import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/skeleton_box.dart';
import '../../../catalog/data/catalog_providers.dart';
import '../../../catalog/domain/promo_banner.dart';

/// The single promotional banner under the location filters — a mock
/// stand-in for the real site's admin-uploaded banner image/carousel.
class PromoBannerSection extends ConsumerWidget {
  const PromoBannerSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bannersAsync = ref.watch(bannersProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: bannersAsync.when(
        data: (banners) => banners.isEmpty ? const SizedBox.shrink() : _BannerCard(banner: banners.first),
        loading: () => const AspectRatio(aspectRatio: 3.5, child: SkeletonBox(borderRadius: 8)),
        error: (e, s) => const SizedBox.shrink(),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner});

  final PromoBanner banner;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 3.5,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(colors: banner.colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        padding: const EdgeInsets.all(16),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                banner.title,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18, height: 1.2),
              ),
              const SizedBox(height: 6),
              Text(
                banner.subtitle,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
