import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/form_field_label.dart';
import '../data/address_providers.dart';
import '../data/address_repository.dart';
import '../domain/buyer_address.dart';
import 'widgets/geo_cascade_select.dart';

/// Add a delivery address, or edit one when [initial] is given. All four
/// location levels (Country, State, City, Thana — not Bangladesh-only) are
/// required by the server. Pops with the saved [BuyerAddress], so checkout
/// can select it straight away.
class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({super.key, this.initial});

  final BuyerAddress? initial;

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _phone = TextEditingController(text: widget.initial?.phone);
  late final _line1 = TextEditingController(text: widget.initial?.addressLine1);
  late final _line2 = TextEditingController(text: widget.initial?.addressLine2);
  late final _zip = TextEditingController(text: widget.initial?.zip);
  late GeoCascadeValue _geo;
  bool _submitting = false;
  String? _banner;
  Map<String, String> _errors = const {};

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _geo = GeoCascadeValue(
      countryId: initial?.countryId,
      stateId: initial?.stateId,
      cityId: initial?.cityId,
      thanaId: initial?.thanaId,
    );
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _line1, _line2, _zip]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _error(String field) => _errors[field];

  Future<void> _submit() async {
    setState(() {
      _banner = null;
      _errors = const {};
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_geo.countryId == null || _geo.stateId == null || _geo.cityId == null || _geo.thanaId == null) {
      setState(() => _errors = {'thana': 'Select a country, state, city and thana.'});
      return;
    }

    setState(() => _submitting = true);
    try {
      final repo = ref.read(addressRepositoryProvider);
      final initial = widget.initial;
      final BuyerAddress saved;
      if (initial == null) {
        saved = await repo.create({
          'name': _name.text.trim(),
          'phone': _phone.text.trim(),
          'address_line1': _line1.text.trim(),
          if (_line2.text.trim().isNotEmpty) 'address_line2': _line2.text.trim(),
          if (_zip.text.trim().isNotEmpty) 'zip': _zip.text.trim(),
          'country': _geo.countryId,
          'state': _geo.stateId,
          'city': _geo.cityId,
          'thana': _geo.thanaId,
        });
      } else {
        // Only what changed, so every other field stays as it was.
        final patch = <String, dynamic>{
          if (_name.text.trim() != initial.name) 'name': _name.text.trim(),
          if (_phone.text.trim() != initial.phone) 'phone': _phone.text.trim(),
          if (_line1.text.trim() != initial.addressLine1) 'address_line1': _line1.text.trim(),
          if (_line2.text.trim() != (initial.addressLine2 ?? '')) 'address_line2': _line2.text.trim(),
          if (_zip.text.trim() != (initial.zip ?? '')) 'zip': _zip.text.trim(),
          if (_geo.countryId != initial.countryId) 'country': _geo.countryId,
          if (_geo.stateId != initial.stateId) 'state': _geo.stateId,
          if (_geo.cityId != initial.cityId) 'city': _geo.cityId,
          if (_geo.thanaId != initial.thanaId) 'thana': _geo.thanaId,
        };
        if (patch.isEmpty) {
          if (mounted) context.pop(initial);
          return;
        }
        saved = await repo.update(initial.id, patch);
      }
      ref.invalidate(addressesProvider);
      if (mounted) context.pop(saved);
    } on AddressException catch (e) {
      if (!mounted) return;
      setState(() {
        _errors = e.fields;
        _banner = e.message ?? (e.fields.isNotEmpty ? 'Please fix the highlighted fields and try again.' : null);
      });
    } catch (_) {
      if (mounted) setState(() => _banner = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String? _required(String? v, String what) => (v == null || v.trim().isEmpty) ? 'Enter $what' : null;

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    final geoErrors = <String, String>{
      for (final key in ['country', 'state', 'city', 'thana'])
        if (_error(key) != null) key: _error(key)!,
    };

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 40,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: Text(editing ? 'Edit address' : 'Add address', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_banner != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFFEF3F2), borderRadius: BorderRadius.circular(8)),
                  child: Text(_banner!, style: const TextStyle(color: Color(0xFFB42318))),
                ),
              const FormFieldLabel('Recipient name', required: true),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                validator: (v) => _required(v, 'the recipient name'),
                decoration: InputDecoration(hintText: 'Who will receive the order?', errorText: _error('name')),
              ),
              const SizedBox(height: 16),
              const FormFieldLabel('Phone', required: true),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                validator: (v) => _required(v, 'a phone number'),
                decoration: InputDecoration(hintText: '+8801XXXXXXXXX', errorText: _error('phone')),
              ),
              const SizedBox(height: 16),
              const FormFieldLabel('Address line 1', required: true),
              TextFormField(
                controller: _line1,
                validator: (v) => _required(v, 'the address'),
                decoration: InputDecoration(hintText: 'House, road', errorText: _error('address_line1')),
              ),
              const SizedBox(height: 16),
              const FormFieldLabel('Address line 2'),
              TextFormField(
                controller: _line2,
                decoration: InputDecoration(hintText: 'Flat, floor, landmark', errorText: _error('address_line2')),
              ),
              const SizedBox(height: 16),
              GeoCascadeSelect(
                value: _geo,
                errors: geoErrors,
                onChanged: (v) => setState(() => _geo = v),
              ),
              const FormFieldLabel('Zip code'),
              TextFormField(
                controller: _zip,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.postalCode],
                decoration: InputDecoration(errorText: _error('zip')),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: Text(_submitting ? 'Saving…' : (editing ? 'Save changes' : 'Save address')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
