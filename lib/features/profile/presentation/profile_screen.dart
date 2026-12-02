import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/data/auth_providers.dart';

/// The "My Egoola" tab.
///
/// On the real site this is a slide-in side panel (opened by `openNav()`
/// from the bottom nav), not a full page — we show it as a tab instead,
/// which is simpler to build and still reachable from the same button. The
/// row labels and grouping below are copied from that panel's real content
/// (a guest sees Account / Tutorial / Help & Support; nothing here was
/// invented). Now that Phase 5 adds mock accounts, the Account section's
/// content changes with sign-in state — see `description_phase_5.md`.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const _guestItems = [
    (icon: Icons.swap_horiz_rounded, label: 'My Jobs', phaseNote: ''),
    (icon: Icons.login_rounded, label: 'Sign in', phaseNote: ''),
    (icon: Icons.person_add_alt_rounded, label: 'Sign up', phaseNote: ''),
    (icon: Icons.favorite_border_rounded, label: 'Favourite', phaseNote: ''),
  ];

  static const _signedInItems = [
    (icon: Icons.swap_horiz_rounded, label: 'My Jobs', phaseNote: ''),
    (icon: Icons.edit_outlined, label: 'Edit Profile', phaseNote: ''),
    (icon: Icons.lock_outline_rounded, label: 'Change Password', phaseNote: ''),
    (icon: Icons.receipt_long_outlined, label: 'My Orders', phaseNote: ''),
    (icon: Icons.location_on_outlined, label: 'My Addresses', phaseNote: ''),
    (icon: Icons.favorite_border_rounded, label: 'Favourite', phaseNote: ''),
    (icon: Icons.logout_rounded, label: 'Sign Out', phaseNote: ''),
  ];

  static const _otherSections = [
    (
      title: 'Tutorial',
      items: [
        (icon: Icons.how_to_reg_outlined, label: 'How To Create Account', phaseNote: 'a later phase'),
        (icon: Icons.shopping_bag_outlined, label: 'How To Get Service', phaseNote: 'a later phase'),
        (icon: Icons.storefront_outlined, label: 'How To Sell Service', phaseNote: 'a later phase'),
      ],
    ),
    (
      title: 'Help & Support',
      items: [
        (icon: Icons.help_outline_rounded, label: 'Help', phaseNote: 'a later phase'),
        (icon: Icons.info_outline_rounded, label: 'About Us', phaseNote: 'a later phase'),
        (icon: Icons.description_outlined, label: 'Terms & Conditions', phaseNote: 'a later phase'),
      ],
    ),
  ];

  void _comingSoon(BuildContext context, String label, String phaseNote) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label arrives in $phaseNote')),
    );
  }

  void _handleTap(BuildContext context, WidgetRef ref, String label, String phaseNote) {
    switch (label) {
      case 'Favourite':
        // Production sends a guest to Login instead of the Favourites page.
        if (ref.read(isLoggedInProvider)) {
          context.push('/profile/favourites');
        } else {
          context.push('/profile/sign-in');
        }
      case 'My Orders':
        context.push('/profile/orders');
      case 'My Addresses':
        context.push('/addresses');
      case 'My Jobs':
        context.push('/jobs');
      case 'Sign in':
        context.push('/profile/sign-in');
      case 'Sign up':
        context.push('/profile/sign-up');
      case 'Edit Profile':
        context.push('/profile/edit');
      case 'Change Password':
        context.push('/profile/change-password');
      case 'Sign Out':
        ref.read(authProvider.notifier).logout();
      default:
        _comingSoon(context, label, phaseNote);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final accountItems = user == null ? _guestItems : _signedInItems;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(top: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage: (user?.profilePicUrl ?? '').isEmpty ? null : NetworkImage(user!.profilePicUrl!),
                  child: (user?.profilePicUrl ?? '').isEmpty ? const Icon(Icons.person_outline_rounded) : null,
                ),
                const SizedBox(width: 12),
                Text(user?.fullName ?? 'Guest User', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              'Account',
              style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black54, fontSize: 13),
            ),
          ),
          for (final item in accountItems)
            ListTile(
              leading: Icon(item.icon),
              title: Text(item.label),
              onTap: () => _handleTap(context, ref, item.label, item.phaseNote),
            ),
          const Divider(height: 1),
          for (final section in _otherSections) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                section.title,
                style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black54, fontSize: 13),
              ),
            ),
            for (final item in section.items)
              ListTile(
                leading: Icon(item.icon),
                title: Text(item.label),
                onTap: () => _comingSoon(context, item.label, item.phaseNote),
              ),
            const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}
