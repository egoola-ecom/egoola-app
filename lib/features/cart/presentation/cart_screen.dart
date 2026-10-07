import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/empty_state.dart';
import '../data/cart_providers.dart';
import 'widgets/cart_item_tile.dart';

/// The Cart tab — a flat list of line items (image, title, price, a +/-
/// quantity stepper, line total, remove) with a totals bar pinned to the
/// bottom holding the grand total and the "Check Out" button, matching
/// production's cart table + "Cart Total Information" footer row.
///
/// This screen lives inside [AppShell]'s `Expanded(child: navigationShell)`
/// rather than as a standalone route, so the totals bar is a plain widget
/// at the bottom of a [Column] rather than `Scaffold.bottomNavigationBar` —
/// a `bottomNavigationBar` sizes itself against its *own* Scaffold, and
/// nesting one inside another Scaffold's constrained body produces exactly
/// the kind of broken layout (content not pinned to the real bottom edge)
/// this screen used to have before being rewritten this way.
///
/// One thing production does that this screen doesn't: its quantity stepper
/// only updates the total after a separate "Update Cart" submit. Here the
/// total recalculates the moment you tap +/-, which is strictly simpler for
/// the buyer and doesn't change the page's shape, so there's no separate
/// "Update Cart" button.
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartItemsProvider);
    final subtotal = ref.watch(cartSubtotalProvider);

    if (items.isEmpty) {
      return const Scaffold(
        body: EmptyState(
          icon: Icons.shopping_cart_outlined,
          message: 'Woops ...!\nProduct Cart is Empty.',
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(top: 8, bottom: 8),
              itemCount: items.length,
              separatorBuilder: (context, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                final notifier = ref.read(cartItemsProvider.notifier);
                return CartItemTile(
                  item: item,
                  onIncrement: () => notifier.updateQuantity(item.listingId, item.quantity + 1),
                  onDecrement: () => notifier.updateQuantity(item.listingId, item.quantity - 1),
                  onRemove: () => notifier.remove(item.listingId),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE7EBE9))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Cart Total', style: TextStyle(color: Colors.black54, fontSize: 12)),
                        Text('BDT ${subtotal.toStringAsFixed(0)} ৳', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => context.push('/cart/checkout'),
                    child: const Text('Check Out'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
