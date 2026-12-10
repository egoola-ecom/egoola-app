import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/env.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../../auth/presentation/require_sign_in.dart';
import '../../../engagement/data/favourites_providers.dart';
import '../../domain/listing.dart';

/// Card for a single [Listing] — matches production's feed card: image,
/// seller avatar + name, title, rating + price, then a Like / Order / Share
/// action row directly on the card.
///
/// Used by Home's feed, the category listing screen, and search results.
class ListingCard extends ConsumerWidget {
  const ListingCard({super.key, required this.listing, this.width, this.onTap});

  final Listing listing;
  final double? width;
  final VoidCallback? onTap;

  void _share(BuildContext context) {
    final path = listing.kind == ListingKind.service ? 'service' : 'product';
    final url = '${Env.buyerWebBaseUrl}/buyer/$path/${listing.id}';
    SharePlus.instance.share(ShareParams(text: '${listing.title}\n$url', subject: listing.title));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isLiked = ref.watch(favouritesProvider).contains(listing.id);

    return SizedBox(
      width: width,
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: AppNetworkImage(url: listing.imageUrl),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: listing.sellerId == null ? null : () => context.push('/seller/${listing.sellerId}'),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 10,
                            backgroundImage: listing.sellerAvatarUrl.isEmpty
                                ? null
                                : NetworkImage(listing.sellerAvatarUrl),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              listing.sellerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5, color: Colors.black87),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      listing.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(fontSize: 13.5),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _StarRow(rating: listing.rating),
                        const SizedBox(width: 4),
                        Text(
                          '${listing.rating.toStringAsFixed(1)} (${listing.reviewCount})',
                          style: const TextStyle(fontSize: 11, color: Colors.black45),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      listing.formattedPrice,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(color: AppTheme.primaryGreen, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Divider(height: 14)),
              Padding(
                padding: const EdgeInsets.only(bottom: 6, left: 2, right: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Flexible(
                      child: _CardAction(
                        icon: isLiked ? Icons.favorite : Icons.favorite_border,
                        label: 'Like',
                        color: isLiked ? Colors.redAccent : Colors.black54,
                        onTap: () {
                          if (requireSignIn(context, ref)) ref.read(favouritesProvider.notifier).toggle(listing.id);
                        },
                      ),
                    ),
                    Flexible(
                      child: _CardAction(icon: Icons.local_mall_outlined, label: 'Order', onTap: onTap),
                    ),
                    Flexible(
                      child: _CardAction(icon: Icons.share_outlined, label: 'Share', onTap: () => _share(context)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < rating.round();
        return Icon(
          filled ? Icons.star_rounded : Icons.star_border_rounded,
          size: 13,
          color: filled ? AppTheme.ratingStarColor : Colors.black26,
        );
      }),
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({required this.icon, required this.label, this.color, this.onTap});

  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.black54;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: c),
            const SizedBox(width: 2),
            Text(label, style: TextStyle(fontSize: 10.5, color: c)),
          ],
        ),
      ),
    );
  }
}

/// Placeholder with the exact same shape as [ListingCard] so a loading
/// grid occupies the same space its loaded content will — swapping one for
/// the other never changes the surrounding layout's size.
class ListingCardSkeleton extends StatelessWidget {
  const ListingCardSkeleton({super.key, this.width});

  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AspectRatio(aspectRatio: 4 / 3, child: SkeletonBox(borderRadius: 0)),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SkeletonBox(width: double.infinity, height: 13),
                  SizedBox(height: 6),
                  SkeletonBox(width: 100, height: 13),
                  SizedBox(height: 10),
                  SkeletonBox(width: 70, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
