import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The site footer — copied from production's content exactly (brand
/// tagline, social links, the "OUR SERVICES" / "OUR QUICK LINK" columns,
/// and the copyright line), not an invented one.
class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  static const _quickLinkRoutes = [
    'about-us',
    'help',
    'privacy-policy',
    'terms',
    'refund-policy',
    'create-account',
    'sell-service',
    'get-service',
  ];

  static const _ourServices = [
    'All Service category',
    'Brand Wall',
    'Retail Shop',
    'Wholesale Shop',
    'Used Mall',
    'Village Products',
  ];

  static const _quickLinks = [
    'About Us',
    'Help & Support',
    'Privacy Policy',
    'Terms & Conditions',
    'Refund Policy',
    'How To Create Account',
    'How To Sell Service',
    'How To Get Service',
  ];

  static const _socialIcons = [
    Icons.facebook_rounded,
    Icons.camera_alt_outlined,
    Icons.play_arrow_rounded,
    Icons.business_center_outlined,
    Icons.alternate_email_rounded,
  ];

  void _comingSoon(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label is coming in a later phase')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF414141),
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          RichText(
            textAlign: TextAlign.center,
            text: const TextSpan(
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              children: [
                TextSpan(text: 'EGOOLA ', style: TextStyle(color: Colors.white)),
                TextSpan(text: 'LIMITED', style: TextStyle(color: Color(0xFF1BAE5C))),
              ],
            ),
          ),
          const SizedBox(height: 10),
          RichText(
            text: const TextSpan(
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
              children: [
                TextSpan(text: 'EASY '),
                TextSpan(text: 'I ', style: TextStyle(color: Color(0xFF1BAE5C))),
                TextSpan(text: 'HELPFUL '),
                TextSpan(text: 'I ', style: TextStyle(color: Color(0xFF1BAE5C))),
                TextSpan(text: 'BEING'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Egoola.com is the part of EGOOLA LIMITED.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final icon in _socialIcons)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.white10,
                    child: Icon(icon, color: Colors.white, size: 16),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _FooterColumn(title: 'OUR SERVICES', links: _ourServices, onTap: (l) => _comingSoon(context, l))),
              Expanded(
                child: _FooterColumn(
                  title: 'OUR QUICK LINK',
                  links: _quickLinks,
                  onTap: (l) => context.push('/${_quickLinkRoutes[_quickLinks.indexOf(l)]}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () => _comingSoon(context, 'The app download page'),
            child: const Text('DOWNLOAD APP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          const Divider(color: Colors.white24, height: 32),
          const Text(
            'Copyright © All Copy Rights To Reserved Egoola Limited',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({required this.title, required this.links, required this.onTap});

  final String title;
  final List<String> links;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
        const SizedBox(height: 10),
        for (final link in links)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () => onTap(link),
              child: Text(link, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
            ),
          ),
      ],
    );
  }
}
