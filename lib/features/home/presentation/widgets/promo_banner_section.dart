import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../../catalog/data/catalog_providers.dart';
import '../../../catalog/domain/promo_banner.dart';

/// The hero banner carousel under the location filters, loaded from the
/// admin's live banners. Hidden entirely when there are none (or the call
/// fails), so the rest of Home is unaffected.
class PromoBannerSection extends ConsumerWidget {
  const PromoBannerSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bannersAsync = ref.watch(bannersProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: bannersAsync.when(
        data: (banners) => banners.isEmpty ? const SizedBox.shrink() : _BannerCarousel(banners: banners),
        loading: () => const AspectRatio(aspectRatio: 3.5, child: SkeletonBox(borderRadius: 8)),
        error: (e, s) => const SizedBox.shrink(),
      ),
    );
  }
}

class _BannerCarousel extends StatefulWidget {
  const _BannerCarousel({required this.banners});

  final List<PromoBanner> banners;

  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  final _controller = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    if (widget.banners.length > 1) {
      _timer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (!_controller.hasClients) return;
        _controller.animateToPage(
          (_index + 1) % widget.banners.length,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Empty → nothing. `/path` → in-app route if the app has one. Full URL →
  /// the system browser (never the app's own navigation stack).
  Future<void> _open(PromoBanner banner) async {
    final link = banner.linkUrl?.trim();
    if (link == null || link.isEmpty) return;
    if (link.startsWith('/')) {
      final router = GoRouter.of(context);
      final match = router.configuration.findMatch(Uri.parse(link));
      if (!match.isError) router.push(link);
      return;
    }
    final uri = Uri.tryParse(link);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final banners = widget.banners;
    return AspectRatio(
      aspectRatio: 3.5,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: banners.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) {
              final banner = banners[i];
              final hasLink = banner.linkUrl != null && banner.linkUrl!.trim().isNotEmpty;
              return Semantics(
                label: banner.heading.isEmpty ? 'Banner' : banner.heading,
                image: true,
                child: GestureDetector(
                  onTap: hasLink ? () => _open(banner) : null,
                  child: AppNetworkImage(url: banner.imageUrl, borderRadius: BorderRadius.circular(8)),
                ),
              );
            },
          ),
          if (banners.length > 1)
            Positioned(
              bottom: 6,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < banners.length; i++)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _index ? Colors.white : Colors.white54,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
