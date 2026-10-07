import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/form_field_label.dart';
import '../data/auth_providers.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _submit() {
    if (_newPasswordController.text != _confirmPasswordController.text) {
      _toast('Passwords must be same!');
      return;
    }
    final success = ref.read(authProvider.notifier).changePassword(_oldPasswordController.text, _newPasswordController.text);
    if (!success) {
      _toast('The password you entered is incorrect!');
      return;
    }
    _toast('Password change successfully!');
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: Text('Change Password', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ),
            ),
            const FormFieldLabel('Old Password', required: true),
            TextFormField(
              controller: _oldPasswordController,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Enter your old password'),
            ),
            const SizedBox(height: 16),
            const FormFieldLabel('New Password', required: true),
            TextFormField(
              controller: _newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Enter New password'),
            ),
            const SizedBox(height: 16),
            const FormFieldLabel('Confirm New Password', required: true),
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Confirm New password'),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: _submit, child: const Text('Submit')),
            ),
          ],
        ),
      ),
    );
  }
}
