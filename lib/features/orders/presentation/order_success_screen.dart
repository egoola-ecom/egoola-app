import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';

/// A generic "it worked" screen shown after checkout or after hiring a
/// service — modelled on the one true dedicated confirmation page found on
/// the real site (the Bkash payment-success page: a green check, a thank-you
/// message, and a "Back To Home" button). Production's plain/manual checkout
/// and hire flows don't have their own confirmation page at all — they just
/// flash a message on top of whatever list screen they redirect to — this
/// shared screen gives both flows a real terminal state instead, with
/// "Back To Home" standing in for "back to that list".
class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded, color: AppTheme.primaryGreen, size: 88),
              const SizedBox(height: 24),
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Back To Home'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
