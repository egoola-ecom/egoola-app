import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_providers.dart';
import '../../features/cart/data/cart_providers.dart';
import '../../features/catalog/data/catalog_providers.dart';
import '../../features/catalog/domain/marketplace_mode.dart';
import '../../features/catalog/presentation/widgets/category_drawer.dart';
import '../../features/messaging/data/chat_providers.dart';
import '../../features/notifications/data/notification_providers.dart';
import '../theme/app_theme.dart';

/// The persistent top bar and bottom-nav shell every tab lives inside.
///
/// Production's top bar (the "Egoola" logo + a notification bell) is part
/// of its shared page layout, not something each page draws itself — every
/// single page, from Home to About Us, shows the exact same bar. That's why
/// it lives here on [AppShell] instead of inside each tab's own screen.
///
/// [navigationShell] is go_router's `StatefulShellRoute.indexedStack` body —
/// it already remembers each tab's own navigation stack and scroll
/// position when switching away and back. Of the 5 bottom buttons, 3 are
/// real tabs (indices into [navigationShell]); "Category" and "Post" are
/// not tabs — "Category" opens a bottom sheet on top of whichever tab is
/// currently showing, and "Post" pushes the Post-a-Project form. (On the
/// real site the Category button is actually broken — its tap handler is
/// wired up incorrectly and does nothing. We kept it working here on
/// purpose, since a dead button is a bug worth fixing, not a design to
/// copy.)
///
/// Production's bottom nav always shows Home / Message / Category / Post /
/// My Egoola — Cart isn't there at all; it lives as an icon in the top bar
/// instead, next to the notification bell. Matching that: Cart is still a
/// real [navigationShell] branch (so it keeps its own stack and Checkout
/// nests under it), it's just reached from [_TopBar]'s cart icon instead of
/// a bottom button.
///
/// Production's own "Post" swaps in a *seller's* "create a listing" form
/// depending on marketplace mode — this app has no seller role at all (it's
/// being split into its own separate app), so "Post" here always opens the
/// one posting flow a buyer actually has: Post a Project.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadMessages = ref.watch(unreadMessageCountProvider);

    return Scaffold(
      body: Column(
        children: [
          _TopBar(onCartTap: () => navigationShell.goBranch(2)),
          // [_TopBar] already clears the status bar inset above it; without
          // this, every pushed screen's own `AppBar` sees the *original*
          // top inset (MediaQuery doesn't know it's no longer flush with
          // the top of the display) and pads for it a second time, pushing
          // its content down by a redundant status-bar's worth of empty
          // space.
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: navigationShell,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              _NavButton(
                icon: Icons.home_rounded,
                label: 'Home',
                isSelected: navigationShell.currentIndex == 0,
                onTap: () {
                  // Production's root route forces Services mode and shows
                  // a fresh page on every visit (`ShobsebaController@service`
                  // always sets `session('service')`), so tapping Home
                  // resets this branch to its root too, instead of just
                  // restoring whatever was last pushed on it (e.g. a
                  // Products sub-section) the way `goBranch` alone would.
                  ref.read(marketplaceModeProvider.notifier).set(MarketplaceMode.services);
                  navigationShell.goBranch(0, initialLocation: true);
                },
              ),
              _NavButton(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'Message',
                isSelected: navigationShell.currentIndex == 1,
                badgeCount: unreadMessages,
                onTap: () {
                  // Production sends a guest to Login instead of the
                  // Messages page — `href="/login"` on this icon whenever
                  // no session is active.
                  if (ref.read(isLoggedInProvider)) {
                    navigationShell.goBranch(1);
                  } else {
                    context.push('/profile/sign-in');
                  }
                },
              ),
              _NavButton(
                icon: Icons.grid_view_rounded,
                label: 'Category',
                isSelected: false,
                onTap: () => showCategoryDrawer(context),
              ),
              _NavButton(
                icon: Icons.add_rounded,
                label: 'Post',
                isSelected: false,
                onTap: () => context.push('/profile/projects/post'),
              ),
              _NavButton(
                icon: Icons.person_outline_rounded,
                label: 'My Egoola',
                isSelected: navigationShell.currentIndex == 3,
                onTap: () => navigationShell.goBranch(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.onCartTap});

  final VoidCallback onCartTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadNotifications = ref.watch(unreadNotificationCountProvider);
    final cartCount = ref.watch(cartItemsProvider).length;

    return SafeArea(
      bottom: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: Color(0xFFE7EBE9))),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Placeholder wordmark styled after production's logo (a green
            // leaf mark + "egoola" in two tones) until the real logo asset
            // is provided, at which point this should become an Image.
            const Icon(Icons.eco_rounded, color: AppTheme.primaryGreen, size: 24),
            const SizedBox(width: 4),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'e',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.primaryGreen),
                  ),
                  const TextSpan(
                    text: 'goola',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1B1B1B)),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black87),
                  onPressed: onCartTap,
                ),
                if (cartCount > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: _CountBadge(count: cartCount),
                  ),
              ],
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_none_rounded, color: Colors.black87),
                  onPressed: () {
                    // Matches Messages/Orders/Favourite: production sends a
                    // guest to Login instead of the Notifications page.
                    if (ref.read(isLoggedInProvider)) {
                      context.go('/notifications');
                    } else {
                      context.push('/profile/sign-in');
                    }
                  },
                ),
                if (unreadNotifications > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: _CountBadge(count: unreadNotifications),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
      child: Text(
        '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppTheme.primaryGreen : Colors.black54;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: color, size: 22),
                if (badgeCount > 0)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                      constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
                      child: Text(
                        '$badgeCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
