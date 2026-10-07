import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/form_field_label.dart';
import '../data/auth_providers.dart';

final _phonePattern = RegExp(r'^01[3-9]\d{8}$');

/// Forgot Password — production branches hard on what's typed into one
/// field: a phone number gets its own OTP → reset-password mini-flow, an
/// email address gets Laravel's stock "we emailed you a link" flash and
/// stops there (there's no real mailbox to click through to in this mock
/// build, so that's also where this screen's email branch ends). Modeled as
/// one screen with an internal step rather than three routes, same reasoning
/// as [SignUpScreen] — see `description_phase_5.md`.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  int _step = 0; // 0 = identifier, 1 = OTP (phone only), 2 = new password (phone only)
  String _identifier = '';

  final _identifierController = TextEditingController();
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _submitIdentifier() {
    final identifier = _identifierController.text.trim();
    if (identifier.isEmpty) {
      _toast('Please enter your Phone number / Email address.');
      return;
    }
    _identifier = identifier;
    if (_phonePattern.hasMatch(identifier)) {
      final code = ref.read(authProvider.notifier).sendVerificationCode(identifier);
      _toast('OTP Send Successfully. OTP will expire in 5 minutes. (Demo code: $code)');
      setState(() => _step = 1);
    } else {
      _toast('We have emailed your password reset link!');
      _identifierController.clear();
    }
  }

  void _submitCode() {
    final matches = ref.read(authProvider.notifier).checkVerificationCode(_identifier, _codeController.text.trim());
    if (!matches) {
      _toast('OTP does not match. Please input correct OTP');
      return;
    }
    setState(() => _step = 2);
  }

  void _submitNewPassword() {
    if (_newPasswordController.text.isEmpty) {
      _toast('New Password is required.');
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      _toast('Passwords must be same!');
      return;
    }
    ref.read(authProvider.notifier).resetPassword(_identifier, _newPasswordController.text);
    context.go('/profile/sign-in');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(_step == 2 ? 'Reset Password' : 'Forget Password', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ),
            ),
            if (_step == 0) _buildIdentifierStep(),
            if (_step == 1) _buildCodeStep(),
            if (_step == 2) _buildNewPasswordStep(),
          ],
        ),
      ),
    );
  }

  Widget _buildIdentifierStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FormFieldLabel('Phone number / Email address', required: true),
        TextFormField(controller: _identifierController),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(onPressed: _submitIdentifier, child: const Text('Reset Password')),
        ),
      ],
    );
  }

  Widget _buildCodeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('We have sent a password recovery OTP code to your number or email.', style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 16),
        const FormFieldLabel('Please enter the OTP', required: true),
        TextFormField(controller: _codeController, keyboardType: TextInputType.number, maxLength: 6),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(onPressed: _submitCode, child: const Text('Submit')),
        ),
      ],
    );
  }

  Widget _buildNewPasswordStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FormFieldLabel('Email/Phone'),
        TextFormField(initialValue: _identifier, enabled: false),
        const SizedBox(height: 16),
        const FormFieldLabel('New Password', required: true),
        TextFormField(controller: _newPasswordController, obscureText: true),
        const SizedBox(height: 16),
        const FormFieldLabel('Confirm New Password', required: true),
        TextFormField(controller: _confirmPasswordController, obscureText: true),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(onPressed: _submitNewPassword, child: const Text('Change Password')),
        ),
      ],
    );
  }
}
