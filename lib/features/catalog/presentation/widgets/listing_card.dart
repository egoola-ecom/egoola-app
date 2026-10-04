import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../domain/listing.dart';

/// Card for a single [Listing]. Reused by the Featured and Trending
/// sections today, and by the future catalog/search results screen.
class ListingCard extends StatelessWidget {
  const ListingCard({super.key, required this.listing, this.width = 200, this.onTap});

  final Listing listing;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppNetworkImage(url: listing.imageUrl),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _FavoriteButton(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      listing.sellerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 16, color: AppTheme.ratingStarColor),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            '${listing.rating.toStringAsFixed(1)} (${listing.reviewCount})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black45, fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          listing.formattedPrice,
                          style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
                        ),
                      ],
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

/// Placeholder with the exact same shape as [ListingCard] (same image
/// aspect ratio, same text block padding) so a loading rail/grid occupies
/// the same space its loaded content will — swapping one for the other
/// never changes the surrounding layout's size.
class ListingCardSkeleton extends StatelessWidget {
  const ListingCardSkeleton({super.key, this.width = 200});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AspectRatio(
              aspectRatio: 4 / 3,
              child: SkeletonBox(borderRadius: 0),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SkeletonBox(width: double.infinity, height: 14),
                  SizedBox(height: 6),
                  SkeletonBox(width: 100, height: 14),
                  SizedBox(height: 10),
                  SkeletonBox(width: 80, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatefulWidget {
  @override
  State<_FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<_FavoriteButton> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => setState(() => _saved = !_saved),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            _saved ? Icons.favorite : Icons.favorite_border,
            size: 18,
            color: _saved ? Colors.redAccent : Colors.black54,
          ),
        ),
      ),
    );
  }
}
