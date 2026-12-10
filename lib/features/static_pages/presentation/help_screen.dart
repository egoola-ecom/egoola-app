import 'package:flutter/material.dart';

/// Mirrors egoola-web's `/buyer/help` FAQ accordion content.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faqs = [
    (
      'How do I sign up for a seller or buyer account on egoola.com?',
      'Signing up for an account on Egoola.com is quick, easy, and completely free! Go to the Sign Up page and '
          'follow the instructions. You can sign up with your phone number or email address or through your '
          'Facebook account.',
    ),
    (
      'How do I log in and log out of my account?',
      'To log in, go to the Sign in page and enter your email or phone number and your Egoola.com password. If '
          'you created your account via Facebook or email, use the matching "Continue with" option. To log out, '
          'simply choose "Sign out".',
    ),
    (
      'How do I set a new password on egoola.com?',
      'Log in to your account, go to Dashboard, select "Settings" and click "Change password". Enter your '
          'current password, type a new password and confirm it, then click "Update password".',
    ),
    (
      'Forgot my password!',
      'Go to the Sign in page and click "Forgot password", enter your phone number or email address, then click '
          '"Send reset OTP". Type a new password and confirm it, then click "Reset password". If you signed up '
          'via Facebook or email you won’t have an Egoola.com password — sign in the same way instead.',
    ),
    (
      'How do I change my account details / information?',
      'Sign in to your account, go to your Dashboard, and tap the Edit icon near your profile picture.',
    ),
    (
      'How do I post a service?',
      'Posting a service is quick and easy — go to your Dashboard, tap "Add Another Service" and follow the '
          'instructions. You’ll need to sign in first. Your service goes live once it has been reviewed.',
    ),
    (
      'How do I post a project?',
      'First switch to buyer mode, then go to your Dashboard and tap "Post My Project", following the '
          'instructions. You’ll need to sign in first. Your project goes live once it has been reviewed.',
    ),
    (
      'How do I edit my service or project?',
      'Go to your Dashboard and select "Active service" (seller) or "Active project" (buyer), then tap "Edit". '
          'After editing, it goes under review again.',
    ),
    (
      'How do I delete my service or project?',
      'Go to "Post service"/"Post project", select "Under review", and tap "Delete" on the one you want to '
          'remove. Once a service or project has been approved you can’t delete it, only deactivate it — and '
          'you can reactivate it again any time.',
    ),
    (
      'How do I deactivate any service or project?',
      'Go to your Dashboard, open "Post service" (or "Post project"), select "Active service"/"Active project", '
          'and tap "Deactivate" on the one you want to hide.',
    ),
    (
      'How do I activate my deactivated service or project?',
      'Go to your Dashboard, open "Post service" (or "Post project"), select "Deactive service"/"Deactive '
          'project", and tap "Active" on the one you want to bring back.',
    ),
    (
      'Why was my service or project rejected?',
      'All services and projects are manually reviewed by the Egoola team. If yours violates our posting rules '
          'it will be rejected, and you’ll be notified why.',
    ),
    (
      'What are the rules for posting a service or project on Egoola.com?',
      'Nothing illegal in Bangladesh, no invalid information, no sensitive content, no unrealistic offers, no '
          'offensive language, and the title/description/images must clearly match the service or project.',
    ),
    (
      'I haven’t received any responses to my service or project!',
      'Check that your listing follows our posting rules. If it does, please contact our support team.',
    ),
    (
      'For more support, email us',
      'info@egoola.com or support@egoola.com',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Text(
              'Get answers to the most frequently asked questions',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          for (final (question, answer) in _faqs)
            ExpansionTile(
              title: Text(question),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(answer)],
            ),
        ],
      ),
    );
  }
}
