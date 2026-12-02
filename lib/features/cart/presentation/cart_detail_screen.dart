import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../data/cart_providers.dart';
import '../data/cart_repository.dart';
import 'widgets/cart_line_tile.dart';

/// One cart (a single type + seller): its lines with steppers, a server-side
/// subtotal, "Clear cart" and "Check Out". `sellerId` of `0` is the shared
/// cart for admin-owned listings; `null` means "the one touched most recently".
class CartDetailScreen extends ConsumerStatefulWidget {
  const CartDetailScreen({super.key, required this.type, this.sellerId});

  final String type;
  final String? sellerId;

  @override
  ConsumerState<CartDetailScreen> createState() => _CartDetailScreenState();
}

class _CartDetailScreenState extends ConsumerState<CartDetailScreen> {
  String? _busyLineId;

  CartKey get _key => (type: widget.type, sellerId: widget.sellerId);

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Runs a cart call; the server's `400` (stock, wrong field…) is shown as
  /// the real source of truth.
  Future<void> _run(String? lineId, Future<void> Function() action) async {
    setState(() => _busyLineId = lineId ?? '*');
    try {
      await action();
    } on CartException catch (e) {
      if (mounted) _toast(e.message);
    } catch (_) {
      if (mounted) _toast('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _busyLineId = null);
    }
  }

  Future<void> _confirmClear() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear this cart?'),
        content: const Text('Every item in it will be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear')),
        ],
      ),
    );
    if (yes != true) return;
    await _run(null, () => ref.read(cartActionsProvider).clear(type: widget.type, sellerId: widget.sellerId));
  }

  @override
  Widget build(BuildContext context) {
    final cartAsync = ref.watch(cartDetailProvider(_key));
    final actions = ref.read(cartActionsProvider);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 40,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: Text(
          cartAsync.value?.seller?.name ?? (widget.type == 'service' ? 'Services cart' : 'Products cart'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: cartAsync.when(
        data: (cart) {
          if (cart == null) {
            // No cart at all (never created, or already checked out).
            return const EmptyState(icon: Icons.shopping_cart_outlined, message: 'Woops ...!\nThis cart is empty.');
          }
          if (cart.items.isEmpty) {
            // The cart exists but every line was removed — a different state.
            return const EmptyState(icon: Icons.remove_shopping_cart_outlined, message: 'No items in this cart.');
          }
          final blocked = cart.items.any((l) => !l.available);
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.only(top: 4),
                  itemCount: cart.items.length,
                  separatorBuilder: (context, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final line = cart.items[index];
                    return CartLineTile(
                      line: line,
                      busy: _busyLineId != null,
                      onIncrement: () => _run(line.id, () => actions.setAmount(line, line.amount + 1)),
                      onDecrement: line.amount > 1
                          ? () => _run(line.id, () => actions.setAmount(line, line.amount - 1))
                          : null,
                      onRemove: () => _run(line.id, () => actions.remove(line)),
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
                            Text(
                              'BDT ${cart.subtotal.toStringAsFixed(0)} ৳',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 24)),
                              onPressed: _busyLineId != null ? null : _confirmClear,
                              child: const Text('Clear cart', style: TextStyle(color: Colors.redAccent)),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: blocked ? null : () => context.push('/cart/checkout?type=${widget.type}&seller=${cart.seller?.id ?? '0'}'),
                        child: const Text('Check Out'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            SkeletonBox(width: double.infinity, height: 80, borderRadius: 8),
            SizedBox(height: 10),
            SkeletonBox(width: double.infinity, height: 80, borderRadius: 8),
          ],
        ),
        error: (e, s) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(cartDetailProvider(_key)),
            child: const Text('Could not load this cart. Tap to retry.'),
          ),
        ),
      ),
    );
  }
}
