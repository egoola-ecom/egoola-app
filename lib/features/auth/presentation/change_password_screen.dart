import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/form_field_label.dart';
import '../../profile/data/profile_providers.dart';
import '../../profile/data/profile_repository.dart';
import '../data/auth_providers.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _submitting = false;
  String? _banner;
  String? _success;
  Map<String, String> _errors = const {};

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _banner = null;
      _success = null;
      _errors = const {};
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      await ref.read(profileRepositoryProvider).changePassword(
            current: _oldPasswordController.text,
            next: _newPasswordController.text,
          );
      if (!mounted) return;
      _oldPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      setState(() => _success = 'Password changed.');
    } on ProfileException catch (e) {
      if (!mounted) return;
      setState(() {
        _errors = e.fields;
        _banner = e.message;
      });
    } catch (_) {
      if (mounted) setState(() => _banner = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 20),
                  child: Text('Change Password', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
              ),
              if (_banner != null) _notice(_banner!, error: true),
              if (_success != null) _notice(_success!, error: false),
              const FormFieldLabel('Current Password', required: true),
              TextFormField(
                controller: _oldPasswordController,
                obscureText: true,
                validator: (v) => (v == null || v.isEmpty) ? 'Enter your current password' : null,
                decoration: InputDecoration(hintText: 'Enter your current password', errorText: _errors['current_password']),
              ),
              const SizedBox(height: 16),
              const FormFieldLabel('New Password', required: true),
              TextFormField(
                controller: _newPasswordController,
                obscureText: true,
                validator: (v) => (v == null || v.isEmpty) ? 'Enter a new password' : null,
                decoration: InputDecoration(hintText: 'Enter new password', errorText: _errors['new_password']),
              ),
              const SizedBox(height: 16),
              const FormFieldLabel('Confirm New Password', required: true),
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: true,
                validator: (v) => v != _newPasswordController.text ? 'Passwords must be the same' : null,
                decoration: const InputDecoration(hintText: 'Confirm new password'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Submit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _notice(String text, {required bool error}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: error ? const Color(0xFFFEF3F2) : const Color(0xFFECFDF3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: TextStyle(color: error ? const Color(0xFFB42318) : const Color(0xFF027A48))),
    );
  }
}
