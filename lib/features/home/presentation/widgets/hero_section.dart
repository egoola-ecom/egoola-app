import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/responsive_center.dart';

/// Top-of-page hero: brand bar, tagline, search box and primary CTAs.
/// Mirrors the role of egoola.com's header + search, adapted for a phone.
class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  void _comingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature is coming soon')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryGreen, AppTheme.primaryGreen.withValues(alpha: 0.85)],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: ResponsiveCenter(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.storefront_rounded, color: Colors.white, size: 26),
                const SizedBox(width: 8),
                Text(
                  'Egoola',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 22,
                  ),
                ),
                const Spacer(),
                _HeroIconButton(
                  icon: Icons.notifications_none_rounded,
                  onTap: () => _comingSoon(context, 'Notifications'),
                ),
                const SizedBox(width: 8),
                _HeroIconButton(
                  icon: Icons.shopping_bag_outlined,
                  onTap: () => _comingSoon(context, 'Orders'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Find trusted services\n& products near you',
              style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white, fontSize: 26),
            ),
            const SizedBox(height: 18),
            Material(
              borderRadius: BorderRadius.circular(16),
              elevation: 6,
              shadowColor: Colors.black26,
              child: TextField(
                onSubmitted: (_) => _comingSoon(context, 'Search'),
                decoration: InputDecoration(
                  hintText: 'Search services or products',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.tune_rounded),
                    onPressed: () => _comingSoon(context, 'Filters'),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: () => _comingSoon(context, 'Changing location'),
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.place_outlined, color: Colors.white, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Delivering to Dhaka',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                    Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            // A Row of Expanded buttons (rather than a Wrap) guarantees this
            // stays a single line at any viewport width, so the hero's own
            // height never changes — it never has to reflow onto two lines.
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _comingSoon(context, 'Browsing services'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryGreen,
                    ),
                    child: const Text('Browse Services', overflow: TextOverflow.ellipsis),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _comingSoon(context, 'Selling on Egoola'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white, width: 1.4),
                    ),
                    child: const Text('Become a Seller', overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroIconButton extends StatelessWidget {
  const _HeroIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.18),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}
