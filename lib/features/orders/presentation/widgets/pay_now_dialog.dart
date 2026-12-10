import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/order_providers.dart';
import '../../data/order_repository.dart';

/// "Pay now" on an order whose payment is due/failed/cancelled: pick a
/// gateway (same list checkout itself offers, Cash on Delivery included —
/// the buyer may be switching off a failed off-site attempt) and submit.
/// A gateway that needs the buyer sent off-site hands back a redirect URL
/// (opened in an external browser); Cash on Delivery doesn't — pops `true`
/// so the caller can refresh what it's showing.
Future<bool?> showPayNowDialog(BuildContext context, int orderId) {
  return showDialog<bool>(context: context, builder: (context) => PayNowDialog(orderId: orderId));
}

class PayNowDialog extends ConsumerStatefulWidget {
  const PayNowDialog({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<PayNowDialog> createState() => _PayNowDialogState();
}

class _PayNowDialogState extends ConsumerState<PayNowDialog> {
  int? _gatewayId;
  bool _submitting = false;
  String? _error;

  Future<void> _submit() async {
    final gatewayId = _gatewayId;
    if (gatewayId == null || _submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final redirectUrl = await ref.read(orderRepositoryProvider).payOrder(widget.orderId, gatewayId);
      if (redirectUrl != null) await launchUrl(Uri.parse(redirectUrl), mode: LaunchMode.externalApplication);
      if (mounted) Navigator.pop(context, true);
    } on OrderException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = "Couldn't start the payment. Please try again.");
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gatewaysAsync = ref.watch(paymentGatewaysProvider);
    final gateways = gatewaysAsync.value;
    if (gateways != null && gateways.isNotEmpty && !gateways.any((g) => g.id == _gatewayId)) {
      _gatewayId = gateways.first.id;
    }

    return AlertDialog(
      title: const Text('Pay now'),
      content: SizedBox(
        width: 320,
        child: gatewaysAsync.isLoading && gateways == null
            ? const Padding(padding: EdgeInsets.all(8), child: Text('Loading…'))
            : gatewaysAsync.hasError
                ? const Text("Couldn't load payment methods. Please try again.", style: TextStyle(color: Color(0xFFB42318)))
                : gateways == null || gateways.isEmpty
                    ? const Text('No payment method is available right now. Please try again later.', style: TextStyle(color: Color(0xFFB42318)))
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final g in gateways)
                            RadioListTile<int>(
                              value: g.id,
                              groupValue: _gatewayId,
                              onChanged: (v) => setState(() => _gatewayId = v),
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(g.slug == 'cash-on-delivery' ? '${g.name} — pay when it arrives' : g.name),
                            ),
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(_error!, style: const TextStyle(color: Color(0xFFB42318), fontSize: 13)),
                            ),
                        ],
                      ),
      ),
      actions: [
        TextButton(onPressed: _submitting ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: (_submitting || _gatewayId == null) ? null : _submit,
          child: Text(_submitting ? 'Starting…' : 'Pay now'),
        ),
      ],
    );
  }
}
