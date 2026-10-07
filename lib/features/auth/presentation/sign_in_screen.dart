import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/form_field_label.dart';
import '../data/auth_providers.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _accountController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _staySignedIn = true;

  @override
  void dispose() {
    _accountController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final success = ref.read(authProvider.notifier).login(_accountController.text.trim(), _passwordController.text);
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('These credentials do not match our records.')),
      );
      return;
    }
    // See the matching comment in sign_up_screen.dart: `go`-ing back to the
    // Profile branch's own root (rather than Home) also replaces this
    // screen in that branch's stack, so it doesn't linger there stale.
    context.go('/profile');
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
              const FormFieldLabel('Account', required: true),
              TextFormField(
                controller: _accountController,
                decoration: const InputDecoration(hintText: 'Phone Number or Email'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Account is required' : null,
              ),
              const SizedBox(height: 16),
              const FormFieldLabel('Password', required: true),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                validator: (v) => (v == null || v.isEmpty) ? 'Password is required' : null,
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
                child: ElevatedButton(onPressed: _submit, child: const Text('Sign In')),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Need an Account?'),
                  TextButton(onPressed: () => context.push('/profile/sign-up'), child: const Text('Sign Up')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
