import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../data/cart_providers.dart';
import '../domain/cart.dart';

/// The Cart tab: every active cart at once — one row per (type, seller),
/// because a buyer has several carts, never a single global one. Each row
/// opens that cart's own page. Needs a signed-in buyer (the route is
/// guarded), so a guest never lands here.
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(cartSummaryProvider);

    return Scaffold(
      body: summaryAsync.when(
        data: (summary) {
          // A cart whose lines were all removed stays on the server; it is not worth a row here.
          final carts = summary.carts.where((c) => c.itemCount > 0).toList();
          if (carts.isEmpty) {
            return const EmptyState(icon: Icons.shopping_cart_outlined, message: 'Woops ...!\nYour cart is empty.');
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(cartSummaryProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: carts.length + 1,
              separatorBuilder: (context, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Text(
                    'Your carts (${carts.length})',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  );
                }
                return _CartRow(row: carts[index - 1]);
              },
            ),
          );
        },
        loading: () => ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            SkeletonBox(width: double.infinity, height: 72, borderRadius: 8),
            SizedBox(height: 10),
            SkeletonBox(width: double.infinity, height: 72, borderRadius: 8),
          ],
        ),
        error: (e, s) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(cartSummaryProvider),
            child: const Text('Could not load your carts. Tap to retry.'),
          ),
        ),
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({required this.row});

  final CartSummaryRow row;

  @override
  Widget build(BuildContext context) {
    final seller = row.seller;
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: () => context.push(
          Uri(path: '/cart/view', queryParameters: {'type': row.type, 'seller': row.sellerParam}).toString(),
        ),
        leading: CircleAvatar(
          backgroundImage: seller == null || seller.avatarUrl.isEmpty ? null : NetworkImage(seller.avatarUrl),
          child: seller == null || seller.avatarUrl.isEmpty
              ? Icon(row.isService ? Icons.handyman_outlined : Icons.storefront_outlined)
              : null,
        ),
        title: Text(seller?.name ?? 'Egoola', style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
          '${row.isService ? 'Services' : 'Products'} · ${row.itemCount} item${row.itemCount == 1 ? '' : 's'}',
        ),
        trailing: Text('BDT ${row.subtotal.toStringAsFixed(0)} ৳', style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }
}
