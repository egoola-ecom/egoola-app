import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/district_thana_fields.dart';
import '../../../core/widgets/form_field_label.dart';
import '../data/auth_providers.dart';

final _phonePattern = RegExp(r'^01[3-9]\d{8}$');

/// Sign Up — combines production's two separate pages (`/verify` then
/// `/register`, only reachable once verification passes) into one screen
/// with an internal step, rather than two routes: nothing about the labels,
/// order, or copy changes, only how many URLs it takes to get there. See
/// `description_phase_5.md` for why.
///
/// Production never actually sends an SMS/email in a mock build with no
/// backend, so [_sendCode] surfaces the generated code directly in the
/// confirmation message instead — clearly marked "(Demo code: …)" so it
/// reads as a deliberate stand-in, not as copied production text.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  int _step = 0; // 0 = Verification, 1 = Information

  final _identifierController = TextEditingController();
  final _codeController = TextEditingController();
  bool _agreedToTerms = false;
  bool _codeSent = false;

  final _registerFormKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _district;
  String? _thana;

  @override
  void dispose() {
    _identifierController.dispose();
    _codeController.dispose();
    _fullNameController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _sendCode() {
    final identifier = _identifierController.text.trim();
    if (identifier.isEmpty) {
      _toast('Please enter your Phone Number or Email.');
      return;
    }
    if (!_agreedToTerms) {
      _toast("Please agree to Egoola's terms & conditions.");
      return;
    }
    final code = ref.read(authProvider.notifier).sendVerificationCode(identifier);
    final isPhone = _phonePattern.hasMatch(identifier);
    _toast(
      isPhone
          ? 'OTP Send Successfully. OTP will expire in 3 minutes. (Demo code: $code)'
          : 'Please check email for verification code. (Demo code: $code)',
    );
    setState(() => _codeSent = true);
  }

  void _verifyCode() {
    final identifier = _identifierController.text.trim();
    final matches = ref.read(authProvider.notifier).checkVerificationCode(identifier, _codeController.text.trim());
    if (!matches) {
      _toast('The OTP does not match');
      return;
    }
    setState(() => _step = 1);
  }

  void _submitRegistration() {
    if (!(_registerFormKey.currentState?.validate() ?? false)) return;
    if (_district == null || _thana == null) {
      _toast('Please select your District and Thana / PS.');
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      _toast('Passwords must be same!');
      return;
    }

    ref.read(authProvider.notifier).register(
          identifier: _identifierController.text.trim(),
          fullName: _fullNameController.text.trim(),
          mobileNumber: _mobileController.text.trim(),
          district: _district!,
          thana: _thana!,
          address: _addressController.text.trim(),
          password: _passwordController.text,
        );
    // `go`, not `push`/`pop`: this screen was reached via `context.push`
    // from ProfileScreen, so the Profile branch's own stack still has this
    // screen on top of it. Production redirects to its own home page after
    // registering, but since Sign Up lives inside this app's Profile tab
    // rather than as a standalone page, `go`-ing back to the branch's own
    // root is the equivalent terminal state — it also replaces this
    // screen in that branch's stack, so tapping "My Egoola" again shows the
    // now-signed-in profile instead of a stale Sign Up form.
    context.go('/profile');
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
            const Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text('Sign up', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ),
            ),
            _StepIndicator(step: _step),
            const SizedBox(height: 20),
            if (_step == 0) _buildVerifyStep() else _buildRegisterStep(),
          ],
        ),
      ),
    );
  }

  Widget _buildVerifyStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FormFieldLabel('Number / Email', required: true),
        TextFormField(
          controller: _identifierController,
          enabled: !_codeSent,
          decoration: const InputDecoration(hintText: 'Phone Number / Email'),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          value: _agreedToTerms,
          onChanged: _codeSent ? null : (v) => setState(() => _agreedToTerms = v ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: const Text("I agree to Egoola's terms & conditions"),
        ),
        if (!_codeSent) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: _sendCode, child: const Text('Send Code')),
          ),
        ] else ...[
          const SizedBox(height: 16),
          const FormFieldLabel('Verification', required: true),
          TextFormField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(hintText: 'Enter Verification Code'),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(onPressed: _sendCode, child: const Text('Resend Verify Code')),
              TextButton(
                onPressed: () => setState(() {
                  _codeSent = false;
                  _codeController.clear();
                }),
                child: const Text('Change'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: _verifyCode, child: const Text('Verify')),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Already have an Account?'),
            TextButton(onPressed: () => context.push('/profile/sign-in'), child: const Text('Sign In')),
          ],
        ),
      ],
    );
  }

  Widget _buildRegisterStep() {
    return Form(
      key: _registerFormKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: () => setState(() => _step = 0),
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: const Text('Change'),
          ),
          const Text('Buyer Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          const FormFieldLabel('Username'),
          TextFormField(
            initialValue: _identifierController.text.trim(),
            enabled: false,
          ),
          const SizedBox(height: 16),
          const FormFieldLabel('Full name', required: true),
          TextFormField(
            controller: _fullNameController,
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Full name is required' : null,
          ),
          const SizedBox(height: 16),
          const FormFieldLabel('Mobile number', required: true),
          TextFormField(
            controller: _mobileController,
            keyboardType: TextInputType.phone,
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Mobile number is required' : null,
          ),
          const SizedBox(height: 16),
          const FormFieldLabel('Country', required: true),
          const SimpleDropdownField<String>(hint: 'Bangladesh', value: 'Bangladesh', items: ['Bangladesh'], onChanged: null),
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
          const SizedBox(height: 16),
          const FormFieldLabel('Address', required: true),
          TextFormField(
            controller: _addressController,
            maxLines: 2,
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Address is required' : null,
          ),
          const SizedBox(height: 16),
          const FormFieldLabel('Password (min 8 character)', required: true),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            validator: (v) => (v == null || v.length < 8) ? 'Password must be at least 8 characters' : null,
          ),
          const SizedBox(height: 16),
          const FormFieldLabel('Confirm Password', required: true),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: true,
            validator: (v) => (v == null || v.isEmpty) ? 'Please confirm your password' : null,
          ),
          const SizedBox(height: 16),
          const FormFieldLabel('Profile Image'),
          OutlinedButton.icon(
            onPressed: () => _toast("Choosing a photo isn't available in this mock build."),
            icon: const Icon(Icons.add_a_photo_outlined, size: 18),
            label: const Text('Choose Photo'),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: _submitRegistration, child: const Text('Submit')),
          ),
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    TextStyle styleFor(bool active) =>
        TextStyle(fontWeight: active ? FontWeight.w800 : FontWeight.w500, color: active ? Colors.black87 : Colors.black38);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('1 Verification', style: styleFor(step == 0)),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.chevron_right_rounded, size: 18, color: Colors.black26)),
        Text('2 Information', style: styleFor(step == 1)),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.chevron_right_rounded, size: 18, color: Colors.black26)),
        Text('Complete', style: styleFor(false)),
      ],
    );
  }
}
