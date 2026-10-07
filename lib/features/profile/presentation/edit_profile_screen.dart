import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/form_field_label.dart';
import '../../auth/data/auth_providers.dart';
import '../../auth/domain/contact_info.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// "Contact Information" — the only block of production's edit-profile page
/// that applies to a buyer; the name/avatar/password fields on that same
/// page only render for an approved seller. See `description_phase_5.md`.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _facebookController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _skypeController;

  @override
  void initState() {
    super.initState();
    final contact = ref.read(authProvider)?.contact ?? const ContactInfo();
    _facebookController = TextEditingController(text: contact.facebook);
    _whatsappController = TextEditingController(text: contact.whatsapp);
    _emailController = TextEditingController(text: contact.email);
    _phoneController = TextEditingController(text: contact.phone);
    _skypeController = TextEditingController(text: contact.skype);
  }

  @override
  void dispose() {
    _facebookController.dispose();
    _whatsappController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _skypeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref.read(authProvider.notifier).updateContactInfo(ContactInfo(
          facebook: _facebookController.text.trim(),
          whatsapp: _whatsappController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          skype: _skypeController.text.trim(),
        ));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile Update Success')));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    if (user == null) {
      return Scaffold(
        appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
        body: const Center(child: Text('Please sign in to continue.')),
      );
    }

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
                  padding: EdgeInsets.only(bottom: 20),
                  child: Text('Contact Information', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
              ),
              const FormFieldLabel('Your User ID'),
              TextFormField(initialValue: user.identifier, enabled: false),
              const SizedBox(height: 16),
              const FormFieldLabel('Your Facebook Address'),
              TextFormField(controller: _facebookController),
              const SizedBox(height: 16),
              const FormFieldLabel('Your Whatsapp Address'),
              TextFormField(controller: _whatsappController),
              const SizedBox(height: 16),
              const FormFieldLabel('Your Email Address'),
              TextFormField(
                controller: _emailController,
                validator: (v) => (v != null && v.isNotEmpty && !_emailPattern.hasMatch(v)) ? 'Please enter a valid email address.' : null,
              ),
              const SizedBox(height: 16),
              const FormFieldLabel('Your Phone Number', required: true),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.trim().length < 11) ? 'Your Phone Number must be at least 11 digits.' : null,
              ),
              const SizedBox(height: 16),
              const FormFieldLabel('Your Skype Address'),
              TextFormField(controller: _skypeController),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(onPressed: _submit, child: const Text('Save')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
