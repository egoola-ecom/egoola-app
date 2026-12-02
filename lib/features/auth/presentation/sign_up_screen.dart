import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/widgets/district_thana_fields.dart';
import '../../../core/widgets/form_field_label.dart';
import '../../catalog/data/catalog_providers.dart';
import '../data/auth_providers.dart';
import '../data/auth_repository.dart';
import '../data/return_path.dart';

/// Sign Up: name, phone and password up front; email, location, address and a
/// photo tucked into an optional "More details" section. Registering signs
/// the buyer in straight away — there is no verification step.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key, this.from});

  /// The page that sent the buyer here; they land back on it afterwards.
  final String? from;

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  String? _district;
  String? _thana;
  XFile? _photo;
  bool _agreedToTerms = false;
  bool _submitting = false;
  String? _banner;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
    if (picked != null && mounted) setState(() => _photo = picked);
  }

  /// Resolves the chosen district/thana names to the ids the API wants.
  /// Returns `(country, state, city, thana)`, any of which may be `null`.
  Future<(int?, int?, int?, int?)> _locationIds() async {
    if (_district == null) return (null, null, null, null);
    final districts = await ref.read(districtPlacesProvider.future);
    final city = districts.where((d) => d.name == _district).firstOrNull;
    if (city == null) return (null, null, null, null);
    int? thanaId;
    if (_thana != null) {
      final thanas = await ref.read(thanaPlacesProvider(city.id).future);
      thanaId = thanas.where((t) => t.name == _thana).firstOrNull?.id;
    }
    return (city.countryId, city.stateId, city.id, thanaId);
  }

  Future<void> _submit() async {
    setState(() {
      _banner = null;
      _fieldErrors = const {};
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_agreedToTerms) {
      _toast("Please agree to Egoola's terms & conditions.");
      return;
    }

    setState(() => _submitting = true);
    try {
      final (countryId, stateId, cityId, thanaId) = await _locationIds();
      final email = _emailController.text.trim();
      final address = _addressController.text.trim();
      await ref.read(authProvider.notifier).register(
            RegisterRequest(
              name: _nameController.text.trim(),
              phone: _phoneController.text.trim(),
              password: _passwordController.text,
              // Omitted, not sent empty: an empty email is not "no email".
              email: email.isEmpty ? null : email,
              addressLine: address.isEmpty ? null : address,
              countryId: countryId,
              stateId: stateId,
              cityId: cityId,
              thanaId: thanaId,
              photo: _photo,
            ),
          );
      if (!mounted) return;
      context.go(returnPathAfterAuth(widget.from));
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _banner = e.message;
        _fieldErrors = e.fieldErrors;
      });
      _formKey.currentState?.validate();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _banner = 'Something went wrong. Please try again.';
      });
    }
  }

  String? _serverError(String key) {
    final messages = _fieldErrors[key];
    return messages == null || messages.isEmpty ? null : messages.join('\n');
  }

  @override
  Widget build(BuildContext context) {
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
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text('Sign up', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
              ),
              if (_banner != null) _ErrorBanner(message: _banner!),
              const FormFieldLabel('Full name', required: true),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                decoration: InputDecoration(errorText: _serverError('name')),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Full name is required' : null,
              ),
              const SizedBox(height: 16),
              const FormFieldLabel('Mobile number', required: true),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                decoration: InputDecoration(hintText: 'e.g. 01712345678', errorText: _serverError('phone')),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Mobile number is required' : null,
              ),
              const SizedBox(height: 16),
              const FormFieldLabel('Password (min 8 characters)', required: true),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                autofillHints: const [AutofillHints.newPassword],
                decoration: InputDecoration(errorText: _serverError('password')),
                validator: (v) => (v == null || v.length < 8) ? 'Password must be at least 8 characters' : null,
              ),
              const SizedBox(height: 16),
              const FormFieldLabel('Confirm Password', required: true),
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: true,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Please confirm your password';
                  return v == _passwordController.text ? null : 'Passwords must be same!';
                },
              ),
              const SizedBox(height: 8),
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: EdgeInsets.zero,
                  title: const Text('More details (optional)', style: TextStyle(fontWeight: FontWeight.w700)),
                  children: [
                    const SizedBox(height: 8),
                    const FormFieldLabel('Email'),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: InputDecoration(errorText: _serverError('email')),
                    ),
                    const SizedBox(height: 16),
                    DistrictThanaFields(
                      required: false,
                      district: _district,
                      thana: _thana,
                      onDistrictChanged: (v) => setState(() {
                        _district = v;
                        _thana = null;
                      }),
                      onThanaChanged: (v) => setState(() => _thana = v),
                    ),
                    if (_serverError('city') != null || _serverError('thana') != null || _serverError('state') != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          [_serverError('state'), _serverError('city'), _serverError('thana')].whereType<String>().join('\n'),
                          style: const TextStyle(color: Color(0xFFB42318), fontSize: 12),
                        ),
                      ),
                    const SizedBox(height: 16),
                    const FormFieldLabel('Address'),
                    TextFormField(
                      controller: _addressController,
                      maxLines: 2,
                      decoration: InputDecoration(errorText: _serverError('address_line')),
                    ),
                    const SizedBox(height: 16),
                    const FormFieldLabel('Profile Image'),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: _pickPhoto,
                          icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                          label: Text(_photo == null ? 'Choose Photo' : 'Change Photo'),
                        ),
                        if (_photo != null) ...[
                          const SizedBox(width: 12),
                          Expanded(child: Text(_photo!.name, overflow: TextOverflow.ellipsis)),
                          IconButton(
                            onPressed: () => setState(() => _photo = null),
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                        ],
                      ],
                    ),
                    if (_serverError('profile_pic') != null)
                      Text(_serverError('profile_pic')!, style: const TextStyle(color: Color(0xFFB42318), fontSize: 12)),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              CheckboxListTile(
                value: _agreedToTerms,
                onChanged: (v) => setState(() => _agreedToTerms = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: const Text("I agree to Egoola's terms & conditions"),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Sign Up'),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an Account?'),
                  TextButton(
                    onPressed: () => context.push(
                      Uri(path: '/profile/sign-in', queryParameters: {if (widget.from != null) 'from': widget.from}).toString(),
                    ),
                    child: const Text('Sign In'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEC),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFF5C2C2)),
      ),
      child: Text(message, style: const TextStyle(color: Color(0xFFB42318))),
    );
  }
}
