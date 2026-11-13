import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../catalog/data/catalog_providers.dart';
import '../../orders/data/order_providers.dart';
import '../../orders/domain/order.dart';
import '../data/cart_providers.dart';

/// "Delivery Address" — a single-page form, matching production's own
/// one-step checkout (no payment-method picker here; that only exists on
/// the Hire flow, see Phase 3). Submitting creates one [Order] per cart
/// line, clears the cart, and shows the success screen.
///
/// Production also shows an order-summary sidebar next to this form — but
/// that column carries the `nonemd` class, which the real site's own CSS
/// hides below 992px (`@media (max-width:991px){ .nonemd{display:none} }`),
/// so it never actually appears on a phone. Leaving it out here matches
/// that real mobile behaviour rather than cutting a corner; the buyer
/// already saw the cart total on the previous screen.
///
/// Production renders "Delivery Address" as a plain centered `<h3>` inside
/// the shared page layout, not a page header bar — which is also why this
/// screen is nested inside the shell (`/cart/checkout`) instead of being a
/// standalone route. Unlike production, this screen still gets a real
/// `AppBar` so there's a back button in addition to the form's own Cancel
/// button.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _address1Controller = TextEditingController();
  final _address2Controller = TextEditingController();
  final _zipController = TextEditingController();
  final _mobileController = TextEditingController();
  String? _district;
  String? _thana;

  @override
  void dispose() {
    _nameController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _zipController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_district == null || _thana == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your District and Thana.')),
      );
      return;
    }

    final items = ref.read(cartItemsProvider);
    final orders = ref.read(ordersProvider.notifier);
    final now = DateTime.now();
    for (final item in items) {
      orders.add(Order(
        id: 'order_${now.microsecondsSinceEpoch}_${item.listingId}',
        kind: OrderKind.goods,
        listingId: item.listingId,
        title: item.title,
        imageUrl: item.imageUrl,
        price: item.price,
        quantity: item.quantity,
        status: OrderStatus.placed,
        placedAt: now,
      ));
    }
    ref.read(cartItemsProvider.notifier).clear();

    context.go('/checkout/success');
  }

  @override
  Widget build(BuildContext context) {
    final districtsAsync = ref.watch(districtsProvider);
    final thanas = _district == null ? const <String>[] : ref.watch(thanasProvider(_district!)).value ?? const <String>[];

    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text('Delivery Address', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
              ),
              const _FieldLabel('Contact Name', required: true),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(hintText: 'Reciver Name ...'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Contact Name is required' : null,
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Address', required: true),
              TextFormField(
                controller: _address1Controller,
                decoration: const InputDecoration(hintText: 'Address ...'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Address is required' : null,
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Address in details'),
              TextFormField(
                controller: _address2Controller,
                decoration: const InputDecoration(hintText: 'e.g. Beside Family Bazar'),
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Country / Region', required: true),
              const _Dropdown<String>(hint: 'Bangladesh', value: 'Bangladesh', items: ['Bangladesh'], onChanged: null),
              const SizedBox(height: 16),
              const _FieldLabel('District', required: true),
              districtsAsync.when(
                data: (districts) => _Dropdown<String>(
                  hint: 'Select District',
                  value: _district,
                  items: districts,
                  onChanged: (v) => setState(() {
                    _district = v;
                    _thana = null;
                  }),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, s) => const Text('Could not load districts.'),
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Thana', required: true),
              _Dropdown<String>(
                hint: 'Select Thana',
                value: _thana,
                items: thanas,
                onChanged: _district == null ? null : (v) => setState(() => _thana = v),
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Zip / Postal code', required: true),
              TextFormField(
                controller: _zipController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Postal / Zip code ...'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Zip / Postal code is required' : null,
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Mobile Phone', required: true),
              TextFormField(
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(hintText: 'Mobile Phone ...'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Mobile Phone is required' : null,
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(onPressed: _submit, child: const Text('Submit')),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(onPressed: () => context.pop(), child: const Text('Cancel')),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label, {this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w700, fontSize: 13),
          children: [
            if (required) const TextSpan(text: '* ', style: TextStyle(color: Colors.redAccent)),
            TextSpan(text: label),
          ],
        ),
      ),
    );
  }
}

class _Dropdown<T> extends StatelessWidget {
  const _Dropdown({required this.hint, required this.value, required this.items, required this.onChanged});

  final String hint;
  final T? value;
  final List<T> items;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      hint: Text(hint, overflow: TextOverflow.ellipsis),
      items: [for (final item in items) DropdownMenuItem(value: item, child: Text('$item', overflow: TextOverflow.ellipsis))],
      onChanged: onChanged,
    );
  }
}
