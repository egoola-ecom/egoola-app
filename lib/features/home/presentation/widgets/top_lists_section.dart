import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../catalog/data/catalog_providers.dart';
import '../../../catalog/domain/listing.dart';
import '../../../catalog/domain/marketplace_mode.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/skeleton_box.dart';

/// The two-column strip below the category grid: "Top Seller" / "Top Buyer"
/// in Services mode, "New Arrivals" / "Globals" in Products mode — each a
/// small horizontally-scrolling set of listings.
class TopListsSection extends ConsumerWidget {
  const TopListsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(marketplaceModeProvider);
    final leftAsync = ref.watch(topLeftListingsProvider);
    final rightAsync = ref.watch(topRightListingsProvider);

    final isServices = mode == MarketplaceMode.services;
    final leftLabel = isServices ? 'Top Seller' : 'New Arrivals';
    final rightLabel = isServices ? 'Top Buyer' : 'Globals';
    final leftIcon = isServices ? Icons.bolt_rounded : Icons.fiber_new_rounded;
    final rightIcon = isServices ? Icons.handshake_rounded : Icons.public_rounded;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _TopListColumn(label: leftLabel, icon: leftIcon, listingsAsync: leftAsync)),
          const SizedBox(width: 12),
          Expanded(child: _TopListColumn(label: rightLabel, icon: rightIcon, listingsAsync: rightAsync)),
        ],
      ),
    );
  }
}

class _TopListColumn extends StatelessWidget {
  const _TopListColumn({required this.label, required this.icon, required this.listingsAsync});

  final String label;
  final IconData icon;
  final AsyncValue<List<Listing>> listingsAsync;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE7EBE9)),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(radius: 11, backgroundColor: const Color(0xFF1BAE5C), child: Icon(icon, size: 13, color: Colors.white)),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 150,
            child: listingsAsync.when(
              data: (listings) => listings.isEmpty
                  ? const Center(child: Text('Nothing yet', style: TextStyle(color: Colors.black38, fontSize: 12)))
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: listings.length,
                      separatorBuilder: (context, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) => SizedBox(
                        width: 110,
                        child: _MiniCard(listing: listings[index]),
                      ),
                    ),
              loading: () => ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 3,
                separatorBuilder: (context, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) => const SizedBox(
                  width: 110,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(aspectRatio: 1, child: SkeletonBox()),
                      SizedBox(height: 4),
                      SkeletonBox(width: double.infinity, height: 11),
                    ],
                  ),
                ),
              ),
              error: (e, s) => const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push(listing.kind == ListingKind.service ? '/service/${listing.id}' : '/listing/${listing.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: AppNetworkImage(url: listing.imageUrl),
            ),
          ),
          const SizedBox(height: 4),
          Text(listing.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5)),
        ],
      ),
    );
  }
}
