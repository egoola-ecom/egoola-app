import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../data/address_providers.dart';
import '../data/address_repository.dart';
import '../domain/buyer_address.dart';

/// The buyer's address book: every saved address as a card, with add, edit
/// and delete. Not paged — a buyer has only a handful.
class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, BuyerAddress a) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this address?'),
        content: const Text('It is removed from your address book only. Orders you already placed keep their own copy.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await ref.read(addressRepositoryProvider).delete(a.id);
    } on AddressException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Something went wrong. Please try again.')));
      }
    }
    ref.invalidate(addressesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(addressesProvider);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 40,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text('My addresses', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      body: async.when(
        data: (addresses) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => context.push('/addresses/form'),
                icon: const Icon(Icons.add),
                label: const Text('Add address'),
              ),
            ),
            const SizedBox(height: 12),
            if (addresses.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 48),
                child: EmptyState(icon: Icons.location_on_outlined, message: 'No saved address yet.\nAdd one to use at checkout.'),
              ),
            for (final a in addresses) ...[
              AddressCard(
                address: a,
                trailing: PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'edit') context.push('/addresses/form', extra: a);
                    if (v == 'delete') _delete(context, ref, a);
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
        loading: () => ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            SkeletonBox(width: double.infinity, height: 88, borderRadius: 8),
            SizedBox(height: 10),
            SkeletonBox(width: double.infinity, height: 88, borderRadius: 8),
          ],
        ),
        error: (e, s) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(addressesProvider),
            child: const Text('Could not load your addresses. Tap to retry.'),
          ),
        ),
      ),
    );
  }
}

/// One address as a card: name and phone, the street lines, the place.
class AddressCard extends StatelessWidget {
  const AddressCard({super.key, required this.address, this.trailing, this.selected = false, this.onTap});

  final BuyerAddress address;
  final Widget? trailing;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: selected ? Theme.of(context).colorScheme.primary : const Color(0xFFE7EBE9), width: selected ? 2 : 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${address.name} · ${address.phone}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(address.lines, style: const TextStyle(fontSize: 13)),
                  Text(
                    [address.placeText, address.zip].whereType<String>().where((s) => s.isNotEmpty).join(' — '),
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
