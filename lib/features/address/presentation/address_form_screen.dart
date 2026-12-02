import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/district_thana_fields.dart';
import '../../../core/widgets/form_field_label.dart';
import '../../catalog/data/catalog_providers.dart';
import '../data/address_providers.dart';
import '../data/address_repository.dart';
import '../domain/buyer_address.dart';

/// Add a delivery address, or edit one when [initial] is given. All four
/// location levels are required by the server; the buyer picks a district and
/// thana and the country and state come from the district. Pops with the saved
/// [BuyerAddress], so checkout can select it straight away.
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
  String? _district;
  String? _thana;
  bool _submitting = false;
  String? _banner;
  Map<String, String> _errors = const {};

  @override
  void initState() {
    super.initState();
    _district = widget.initial?.cityName;
    _thana = widget.initial?.thanaName;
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
    if (_district == null || _thana == null) {
      setState(() => _errors = {'thana': 'Select a district and a thana.'});
      return;
    }

    setState(() => _submitting = true);
    try {
      final districts = await ref.read(districtPlacesProvider.future);
      final city = districts.firstWhere((d) => d.name == _district);
      final thanas = await ref.read(thanaPlacesProvider(city.id).future);
      final thana = thanas.firstWhere((t) => t.name == _thana);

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
          'country': city.countryId,
          'state': city.stateId,
          'city': city.id,
          'thana': thana.id,
        });
      } else {
        // Only what changed, so every other field stays as it was.
        final patch = <String, dynamic>{
          if (_name.text.trim() != initial.name) 'name': _name.text.trim(),
          if (_phone.text.trim() != initial.phone) 'phone': _phone.text.trim(),
          if (_line1.text.trim() != initial.addressLine1) 'address_line1': _line1.text.trim(),
          if (_line2.text.trim() != (initial.addressLine2 ?? '')) 'address_line2': _line2.text.trim(),
          if (_zip.text.trim() != (initial.zip ?? '')) 'zip': _zip.text.trim(),
          if (city.countryId != initial.countryId) 'country': city.countryId,
          if (city.stateId != initial.stateId) 'state': city.stateId,
          if (city.id != initial.cityId) 'city': city.id,
          if (thana.id != initial.thanaId) 'thana': thana.id,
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
    final locationError = [_error('country'), _error('state'), _error('city'), _error('thana')].whereType<String>().join('\n');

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
              DistrictThanaFields(
                district: _district,
                thana: _thana,
                onDistrictChanged: (v) => setState(() {
                  _district = v;
                  _thana = null;
                }),
                onThanaChanged: (v) => setState(() => _thana = v),
              ),
              if (locationError.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(locationError, style: const TextStyle(color: Color(0xFFB42318), fontSize: 12)),
                ),
              const SizedBox(height: 16),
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
