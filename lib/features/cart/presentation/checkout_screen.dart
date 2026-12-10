import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/widgets/empty_state.dart';
import '../../address/data/address_providers.dart';
import '../../address/domain/buyer_address.dart';
import '../../address/presentation/addresses_screen.dart';
import '../../orders/data/order_providers.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/domain/order.dart';
import '../data/cart_providers.dart';
import '../../catalog/domain/gig_detail.dart';
import '../domain/cart.dart';

/// Checkout for one cart: pick a saved address (or add one), see the payment
/// method, confirm. One call turns the cart into an order; the server decides
/// whether the cart can be checked out and its message is shown as it is.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.type, this.sellerId});

  final String type;
  final String? sellerId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  int? _addressId;
  int? _gatewayId;
  bool _placing = false;
  String? _error;

  CartKey get _key => (type: widget.type, sellerId: widget.sellerId);

  Future<void> _addAddress() async {
    final saved = await context.push<BuyerAddress>('/addresses/form');
    if (saved != null && mounted) {
      ref.invalidate(addressesProvider);
      setState(() => _addressId = saved.id);
    }
  }

  Future<void> _confirm(Cart cart, int addressId, int gatewayId) async {
    setState(() {
      _placing = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(orderRepositoryProvider)
          .checkout(cartId: int.parse(cart.id), addressId: addressId, gatewayId: gatewayId);
      ref.invalidate(cartSummaryProvider);
      ref.invalidate(cartDetailProvider);
      ref.invalidate(orderFeedProvider);
      if (!mounted) return;
      // bKash (or any gateway needing the buyer sent off-site) hands back a
      // redirect_url here — Cash on Delivery doesn't, straight to the order.
      if (result.redirectUrl case final url?) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      }
      if (mounted) context.pushReplacement('/orders/${result.order.id}');
    } on OrderException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartAsync = ref.watch(cartDetailProvider(_key));
    final addressesAsync = ref.watch(addressesProvider);
    final gatewaysAsync = ref.watch(paymentGatewaysProvider);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 40,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text('Checkout', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      body: cartAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(cartDetailProvider(_key)),
            child: const Text("We couldn't load checkout. Tap to retry."),
          ),
        ),
        data: (cart) {
          if (cart == null || cart.items.isEmpty) {
            return const EmptyState(
              icon: Icons.shopping_cart_outlined,
              message: 'There is nothing to check out here.\nThis cart is empty, or it was already checked out.',
            );
          }
          final addresses = addressesAsync.value ?? const <BuyerAddress>[];
          final selected = addresses.any((a) => a.id == _addressId) ? _addressId : (addresses.isEmpty ? null : addresses.first.id);
          final gateways = gatewaysAsync.value ?? const <PaymentGateway>[];
          final selectedGateway = gateways.any((g) => g.id == _gatewayId) ? _gatewayId : (gateways.isEmpty ? null : gateways.first.id);
          final stale = cart.items.where((l) => !l.available).length;
          final ready = selected != null && selectedGateway != null && stale == 0 && !_placing;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      children: [
                        const Expanded(child: Text('Delivery address', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                        if (addresses.isNotEmpty) TextButton(onPressed: _addAddress, child: const Text('Add new')),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (addressesAsync.isLoading && addresses.isEmpty)
                      const LinearProgressIndicator()
                    else if (addressesAsync.hasError && addresses.isEmpty)
                      TextButton(
                        onPressed: () => ref.invalidate(addressesProvider),
                        child: const Text('Could not load your addresses. Tap to retry.'),
                      )
                    else if (addresses.isEmpty) ...[
                      const Text('You have no saved address yet. Add one to continue.', style: TextStyle(color: Colors.black54)),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(onPressed: _addAddress, icon: const Icon(Icons.add), label: const Text('Add address')),
                    ] else
                      for (final a in addresses) ...[
                        AddressCard(address: a, selected: a.id == selected, onTap: () => setState(() => _addressId = a.id)),
                        const SizedBox(height: 8),
                      ],
                    const SizedBox(height: 16),
                    const Text('Payment', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 8),
                    if (gatewaysAsync.isLoading)
                      const LinearProgressIndicator()
                    else if (gateways.isEmpty)
                      const Text('No payment method is available right now. Please try again later.', style: TextStyle(color: Color(0xFFB42318)))
                    else if (gateways.length == 1)
                      Text(
                        gateways.first.slug == 'cash-on-delivery' ? '${gateways.first.name} — pay when it arrives' : gateways.first.name,
                        style: const TextStyle(fontSize: 14),
                      )
                    else
                      for (final g in gateways)
                        RadioListTile<int>(
                          value: g.id,
                          groupValue: selectedGateway,
                          onChanged: (v) => setState(() => _gatewayId = v),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(g.slug == 'cash-on-delivery' ? '${g.name} — pay when it arrives' : g.name),
                        ),
                    const SizedBox(height: 16),
                    const Text('Summary', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(cart.seller == null ? 'Sold by Egoola' : 'Seller: ${cart.seller!.name}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                    const SizedBox(height: 8),
                    for (final l in cart.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Expanded(child: Text('${l.title} × ${l.isService ? durationText(l.amount, l.priceType) : l.amount}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
                            Text('BDT ${l.lineSubtotal.toStringAsFixed(0)} ৳', style: const TextStyle(fontSize: 13)),
                          ],
                        ),
                      ),
                    const Divider(),
                    Row(
                      children: [
                        const Expanded(child: Text('Subtotal')),
                        Text('BDT ${cart.subtotal.toStringAsFixed(0)} ৳', style: const TextStyle(fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text('Delivery and any discount are worked out when you confirm.', style: TextStyle(color: Colors.black54, fontSize: 12)),
                    if (stale > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          '${stale == 1 ? 'One item is' : '$stale items are'} no longer available. Remove ${stale == 1 ? 'it' : 'them'} from your cart first.',
                          style: const TextStyle(color: Color(0xFFB42318), fontSize: 13),
                        ),
                      ),
                    if (_error != null)
                      Container(
                        margin: const EdgeInsets.only(top: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: const Color(0xFFFEF3F2), borderRadius: BorderRadius.circular(8)),
                        child: Text(_error!, style: const TextStyle(color: Color(0xFFB42318))),
                      ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFE7EBE9)))),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: ready ? () => _confirm(cart, selected, selectedGateway) : null,
                      child: Text(_placing ? 'Placing order…' : 'Confirm order'),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
