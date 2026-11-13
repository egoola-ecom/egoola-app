import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../catalog/data/catalog_providers.dart';
import '../../orders/data/order_providers.dart';
import '../../orders/domain/order.dart';

/// "Hire The Seller" — production shows this as a read-only recap of the
/// bid the buyer is accepting (title, dates, price, description all
/// disabled) followed by a "Select Your Payment Method" step, where tapping
/// a payment tile *is* the submit action (no separate confirm button).
///
/// This app's mock services are seller-posted fixed-price gigs rather than
/// buyer-posted projects with multiple competing bids, so there's no
/// existing bid to recap here — the recap instead mirrors the gig's own
/// listed terms. See `description_phase_3.md` for the full reasoning.
///
/// Production renders "Hire The Seller" as a plain centered `<h3>` inside the
/// shared page layout (not a page header bar), which is also why this screen
/// is nested inside the shell (`/hire/:listingId`) instead of being a
/// standalone route. Unlike production, this screen still gets a real
/// `AppBar` so there's a back button — the app has no browser back to fall
/// back on.
class HireScreen extends ConsumerWidget {
  const HireScreen({super.key, required this.listingId});

  final String listingId;

  void _confirmHire(BuildContext context, WidgetRef ref, String title, String imageUrl, double price, String method) {
    ref.read(ordersProvider.notifier).add(Order(
          id: 'order_${DateTime.now().microsecondsSinceEpoch}',
          kind: OrderKind.service,
          listingId: listingId,
          title: title,
          imageUrl: imageUrl,
          price: price,
          quantity: 1,
          status: OrderStatus.placed,
          placedAt: DateTime.now(),
        ));
    context.go('/hire/$listingId/success');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listingAsync = ref.watch(listingByIdProvider(listingId));

    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: listingAsync.when(
        data: (listing) {
          if (listing == null) {
            return const Center(child: Text('This service could not be found.'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text('Hire The Seller', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  ),
                ),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundImage: listing.sellerAvatarUrl.isEmpty ? null : NetworkImage(listing.sellerAvatarUrl),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(listing.sellerName, style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text('Service Provider', style: TextStyle(color: Colors.black54, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F8F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ReadOnlyField(label: 'Service Title', value: listing.title),
                      const SizedBox(height: 12),
                      const _ReadOnlyField(label: 'Hire For', value: 'Fixed Price'),
                      const SizedBox(height: 12),
                      _ReadOnlyField(label: 'Service Budget', value: 'BDT ${listing.price.toStringAsFixed(0)} ৳'),
                      const SizedBox(height: 12),
                      _ReadOnlyField(label: 'Total Amount', value: 'BDT ${listing.price.toStringAsFixed(0)} ৳'),
                      const SizedBox(height: 12),
                      _ReadOnlyField(label: 'Service Description', value: listing.description, maxLines: 4),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Text('Select Your Payment Method', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text(
                  'Tapping a payment method confirms this hire — only Cash on Delivery and Bkash are available, matching production.',
                  style: TextStyle(color: Colors.black54, fontSize: 12.5),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _PaymentTile(
                        icon: Icons.payments_outlined,
                        label: 'Cash on Delivery',
                        onTap: () => _confirmHire(context, ref, listing.title, listing.imageUrl, listing.price, 'Cash on Delivery'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PaymentTile(
                        icon: Icons.account_balance_wallet_outlined,
                        label: 'Bkash',
                        onTap: () => _confirmHire(context, ref, listing.title, listing.imageUrl, listing.price, 'Bkash'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => const Center(child: Text('Could not load this service.')),
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({required this.label, required this.value, this.maxLines = 1});

  final String label;
  final String value;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF808080), fontWeight: FontWeight.w700, fontSize: 12.5)),
        const SizedBox(height: 4),
        Text(value, maxLines: maxLines, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14.5)),
      ],
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFD8DDDA)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primaryGreen, size: 28),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
