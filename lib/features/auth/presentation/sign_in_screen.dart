import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/form_field_label.dart';
import '../data/auth_providers.dart';
import '../data/auth_repository.dart';
import '../data/return_path.dart';

/// Sign in with a phone number or an email (whichever was typed) plus a
/// password. A failed login shows one generic banner — the server never says
/// whether the account or the password was wrong, and neither do we.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.from});

  /// The page that sent the buyer here; they land back on it after signing in.
  final String? from;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _accountController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _staySignedIn = true;
  bool _submitting = false;
  String? _banner;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void dispose() {
    _accountController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final account = _accountController.text.trim();
    final isEmail = account.contains('@');
    setState(() {
      _submitting = true;
      _banner = null;
      _fieldErrors = const {};
    });
    try {
      await ref.read(authProvider.notifier).login(
            phone: isEmail ? null : account,
            email: isEmail ? account : null,
            password: _passwordController.text,
            staySignedIn: _staySignedIn,
          );
      if (!mounted) return;
      // `go` replaces this screen in the branch's stack, so it doesn't linger.
      context.go(returnPathAfterAuth(widget.from));
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _banner = e.message;
        _fieldErrors = e.fieldErrors;
      });
    }
  }

  String? _errorFor(List<String> keys) {
    for (final key in keys) {
      final messages = _fieldErrors[key];
      if (messages != null && messages.isNotEmpty) return messages.join('\n');
    }
    return null;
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
                  padding: EdgeInsets.only(bottom: 20),
                  child: Text('Sign in', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
              ),
              if (_banner != null) _ErrorBanner(message: _banner!),
              const FormFieldLabel('Account', required: true),
              TextFormField(
                controller: _accountController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.username],
                decoration: InputDecoration(
                  hintText: 'Phone Number or Email',
                  errorText: _errorFor(['phone', 'email', 'non_field_errors']),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Account is required' : null,
              ),
              const SizedBox(height: 16),
              const FormFieldLabel('Password', required: true),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(errorText: _errorFor(['password'])),
                validator: (v) => (v == null || v.isEmpty) ? 'Password is required' : null,
                onFieldSubmitted: (_) => _submit(),
              ),
              CheckboxListTile(
                value: _staySignedIn,
                onChanged: (v) => setState(() => _staySignedIn = v ?? true),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: const Text('Stay Signed In'),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.push('/profile/forgot-password'),
                  child: const Text('Forget Password?'),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Sign In'),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Need an Account?'),
                  TextButton(
                    onPressed: () => context.push(
                      Uri(path: '/profile/sign-up', queryParameters: {if (widget.from != null) 'from': widget.from}).toString(),
                    ),
                    child: const Text('Sign Up'),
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
