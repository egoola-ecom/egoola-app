import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_providers.dart';
import '../../features/auth/presentation/change_password_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/sign_up_screen.dart';
import '../../features/cart/presentation/cart_detail_screen.dart';
import '../../features/cart/presentation/cart_screen.dart';
import '../../features/cart/presentation/checkout_screen.dart';
import '../../features/catalog/presentation/category_listing_screen.dart';
import '../../features/catalog/presentation/category_navigation_screen.dart';
import '../../features/catalog/presentation/listing_detail_screen.dart';
import '../../features/catalog/presentation/product_section_screen.dart';
import '../../features/catalog/presentation/search_screen.dart';
import '../../features/catalog/presentation/service_detail_screen.dart';
import '../../features/engagement/presentation/favourites_screen.dart';
import '../../features/hiring/presentation/hire_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/messaging/presentation/conversation_screen.dart';
import '../../features/messaging/presentation/messages_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/address/domain/buyer_address.dart';
import '../../features/address/presentation/address_form_screen.dart';
import '../../features/address/presentation/addresses_screen.dart';
import '../../features/orders/presentation/order_success_screen.dart';
import '../../features/orders/presentation/order_detail_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/seller/presentation/seller_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/jobs/presentation/job_detail_screen.dart';
import '../../features/jobs/presentation/job_form_screen.dart';
import '../../features/jobs/presentation/jobs_screen.dart';
import '../../features/static_pages/presentation/about_us_screen.dart';
import '../../features/static_pages/presentation/help_screen.dart';
import '../../features/static_pages/presentation/privacy_policy_screen.dart';
import '../../features/static_pages/presentation/refund_policy_screen.dart';
import '../../features/static_pages/presentation/terms_screen.dart';
import '../../features/static_pages/presentation/video_guide_screen.dart';
import '../widgets/app_shell.dart';

/// 4 tabs live behind [AppShell]'s bottom nav, each its own branch so
/// switching tabs keeps that tab's own navigation stack and scroll
/// position. "Category" is deliberately not a branch here — see
/// [AppShell]'s doc comment.
///
/// Every screen below — Phase 1's browse/discovery screens (category
/// listing, search, listing detail, service detail, the 5 Products
/// sub-sections) AND Phase 2/3's Checkout, Favourites, Hire, and Projects —
/// is nested inside a shell branch rather than declared as a standalone
/// top-level route. That keeps each one inside a branch's own navigator, so
/// [AppShell]'s top bar and bottom nav stay visible underneath it.
///
/// This was a guess in an earlier phase (Checkout/Favourites/Hire sit
/// behind production's login wall, so they couldn't be checked live) and
/// the guess was wrong: `webapp/resources/views/frontEnd/{checkout,
/// favourit}.blade.php` and `frontEnd/service/hire.blade.php` all
/// `@extends('frontEnd.master')` — the exact same shared layout as the home
/// page — so production keeps its header and bottom nav on all of them.
/// Reading the Blade source directly (no login needed) settled it.
///
/// There's no per-listing "Bid" route anymore either — that was an invented
/// feature from an earlier pass. Reading `SellerBuyerController` and
/// `BidController` showed production's real bidding is a public "Projects"
/// board (buyers post a need, only sellers "Apply"/bid on it) — see the
/// `projects` feature and `description_phase_3.md`.
///
/// The one standalone, chrome-free screen that's correct as-is is
/// [OrderSuccessScreen] — it's modeled on
/// `webapp/resources/views/CheckoutURL/success.blade.php`, Bkash's payment
/// redirect landing page, which is a bare `<html>` document with no
/// `@extends` at all. That's genuinely a different, chrome-free page in
/// production, so it stays a top-level route here too.
/// Buyer-only screens: a guest is sent to sign-in and brought back here
/// afterwards. Browsing, search, the cart tab and the profile root stay open.
const _protectedPrefixes = [
  '/messages',
  '/notifications',
  '/hire',
  '/cart',
  '/checkout',
  '/addresses',
  '/orders',
  '/profile/favourites',
  '/profile/orders',
  '/jobs',
  '/profile/edit',
  '/profile/change-password',
];

final appRouterProvider = Provider<GoRouter>((ref) {
  // Re-run `redirect` whenever the session starts or ends (login, logout, or
  // a failed token refresh).
  final authChanges = ValueNotifier<int>(0);
  ref.listen(authProvider, (_, _) => authChanges.value++);
  ref.onDispose(authChanges.dispose);

  return GoRouter(
    refreshListenable: authChanges,
    redirect: (context, state) {
      final path = state.uri.path;
      final isProtected = _protectedPrefixes.any((p) => path == p || path.startsWith('$p/'));
      if (isProtected && !ref.read(isLoggedInProvider)) {
        return Uri(path: '/profile/sign-in', queryParameters: {'from': state.uri.toString()}).toString();
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/addresses',
        builder: (context, state) => const AddressesScreen(),
        routes: [
          GoRoute(path: 'form', builder: (context, state) => AddressFormScreen(initial: state.extra as BuyerAddress?)),
        ],
      ),
      GoRoute(
        path: '/jobs',
        builder: (context, state) => const JobsScreen(),
        routes: [
          GoRoute(path: 'post', builder: (context, state) => const JobFormScreen()),
          GoRoute(path: ':jobId', builder: (context, state) => JobDetailScreen(jobId: int.parse(state.pathParameters['jobId']!))),
          GoRoute(path: ':jobId/edit', builder: (context, state) => JobFormScreen(jobId: int.parse(state.pathParameters['jobId']!))),
        ],
      ),
      GoRoute(
        path: '/orders/:orderId',
        builder: (context, state) => OrderDetailScreen(orderId: int.parse(state.pathParameters['orderId']!)),
      ),
      GoRoute(
        path: '/hire/:listingId/success',
        builder: (context, state) => const OrderSuccessScreen(
          title: 'Hired Successfully',
          subtitle: 'The seller has been notified about your service order.',
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'category/:categoryId',
                    builder: (context, state) => CategoryListingScreen(categoryId: state.pathParameters['categoryId']!),
                  ),
                  GoRoute(
                    path: 'category-nav/:categoryId',
                    builder: (context, state) => CategoryNavigationScreen(categoryId: state.pathParameters['categoryId']!),
                  ),
                  GoRoute(
                    path: 'search',
                    builder: (context, state) => SearchScreen(initialQuery: state.uri.queryParameters['q'] ?? ''),
                  ),
                  GoRoute(
                    path: 'listing/:listingId',
                    builder: (context, state) => ListingDetailScreen(listingId: state.pathParameters['listingId']!),
                  ),
                  GoRoute(
                    path: 'service/:listingId',
                    builder: (context, state) => ServiceDetailScreen(listingId: state.pathParameters['listingId']!),
                  ),
                  GoRoute(
                    path: 'seller/:sellerId',
                    builder: (context, state) => SellerScreen(sellerId: state.pathParameters['sellerId']!),
                  ),
                  GoRoute(
                    path: 'hire/:listingId',
                    builder: (context, state) => HireScreen(listingId: state.pathParameters['listingId']!),
                  ),
                  GoRoute(
                    path: 'products/:sectionId',
                    builder: (context, state) => ProductSectionScreen(
                      sectionId: state.pathParameters['sectionId']!,
                      title: (state.extra as String?) ?? 'Products',
                    ),
                  ),
                  GoRoute(
                    path: 'notifications',
                    builder: (context, state) => const NotificationsScreen(),
                  ),
                  GoRoute(path: 'about-us', builder: (context, state) => const AboutUsScreen()),
                  GoRoute(path: 'privacy-policy', builder: (context, state) => const PrivacyPolicyScreen()),
                  GoRoute(path: 'refund-policy', builder: (context, state) => const RefundPolicyScreen()),
                  GoRoute(path: 'terms', builder: (context, state) => const TermsScreen()),
                  GoRoute(path: 'help', builder: (context, state) => const HelpScreen()),
                  GoRoute(
                    path: 'get-service',
                    builder: (context, state) => const VideoGuideScreen(
                      title: 'How to Get Service',
                      youtubeUrl: 'https://www.youtube.com/watch?v=RtazkLvcbX0',
                    ),
                  ),
                  GoRoute(
                    path: 'sell-service',
                    builder: (context, state) => const VideoGuideScreen(
                      title: 'How to Sell Service',
                      youtubeUrl: 'https://www.youtube.com/watch?v=DBSKIyuLqGc',
                    ),
                  ),
                  GoRoute(
                    path: 'create-account',
                    builder: (context, state) => const VideoGuideScreen(
                      title: 'How to Create Account',
                      youtubeUrl: 'https://www.youtube.com/watch?v=pieHP_BUUUA',
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/messages',
                builder: (context, state) => const MessagesScreen(),
                routes: [
                  GoRoute(
                    path: ':roomId',
                    builder: (context, state) => ConversationScreen(
                      roomId: state.pathParameters['roomId']!,
                      otherName: state.extra as String?,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cart',
                builder: (context, state) => const CartScreen(),
                routes: [
                  GoRoute(
                    path: 'view',
                    builder: (context, state) => CartDetailScreen(
                      type: state.uri.queryParameters['type'] == 'service' ? 'service' : 'product',
                      sellerId: state.uri.queryParameters['seller'],
                    ),
                  ),
                  GoRoute(
                    path: 'checkout',
                    builder: (context, state) => CheckoutScreen(
                      type: state.uri.queryParameters['type'] == 'service' ? 'service' : 'product',
                      sellerId: state.uri.queryParameters['seller'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(path: 'favourites', builder: (context, state) => const FavouritesScreen()),
                  GoRoute(path: 'orders', builder: (context, state) => const OrdersScreen()),
                  GoRoute(
                    path: 'sign-up',
                    builder: (context, state) => SignUpScreen(from: state.uri.queryParameters['from']),
                  ),
                  GoRoute(
                    path: 'sign-in',
                    builder: (context, state) => SignInScreen(from: state.uri.queryParameters['from']),
                  ),
                  GoRoute(path: 'forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
                  GoRoute(path: 'change-password', builder: (context, state) => const ChangePasswordScreen()),
                  GoRoute(path: 'edit', builder: (context, state) => const EditProfileScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
