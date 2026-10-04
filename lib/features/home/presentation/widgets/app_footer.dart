import 'package:flutter/material.dart';

import '../../../../core/widgets/responsive_center.dart';

class _FooterLinkGroup extends StatelessWidget {
  const _FooterLinkGroup({required this.title, required this.links});

  final String title;
  final List<String> links;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        const SizedBox(height: 10),
        for (final link in links)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              link,
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54, fontSize: 13),
            ),
          ),
      ],
    );
  }
}

/// Landing page footer: brand blurb, quick links and copyright.
class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final year = DateTime.now().year;

    return Container(
      color: const Color(0xFF0F1F17),
      child: ResponsiveCenter(
        padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.storefront_rounded, color: Colors.white, size: 22),
                const SizedBox(width: 8),
                Text(
                  'Egoola',
                  style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'A local marketplace for services and products — easy to find, easy to trust.',
              style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 40,
              runSpacing: 24,
              children: const [
                _FooterLinkGroup(
                  title: 'Company',
                  links: ['About Us', 'Help & Support', 'Careers'],
                ),
                _FooterLinkGroup(
                  title: 'Legal',
                  links: ['Terms & Conditions', 'Privacy Policy', 'Refund Policy'],
                ),
                _FooterLinkGroup(
                  title: 'For Sellers',
                  links: ['Become a Seller', 'Get the Seller App'],
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(color: Colors.white12),
            const SizedBox(height: 16),
            Text(
              '© $year Egoola Limited. All rights reserved.',
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
