import 'package:flutter/material.dart';

import '../../../../core/widgets/responsive_center.dart';
import '../../../../core/widgets/section_header.dart';

class _Step {
  const _Step(this.icon, this.title, this.description);
  final IconData icon;
  final String title;
  final String description;
}

const _steps = [
  _Step(Icons.search_rounded, 'Search', 'Find the service or product you need nearby.'),
  _Step(Icons.compare_arrows_rounded, 'Compare', 'Check ratings, prices and seller profiles.'),
  _Step(Icons.chat_bubble_outline_rounded, 'Chat & Order', 'Message the seller and place your order.'),
  _Step(Icons.verified_outlined, 'Get It Done', 'Receive your service or product, hassle-free.'),
];

/// Simple 4-step explainer of the buyer flow.
class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveCenter(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'How Egoola Works',
            subtitle: 'From search to done, in four simple steps',
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 640;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (var i = 0; i < _steps.length; i++)
                    SizedBox(
                      width: isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2,
                      child: _StepCard(step: _steps[i], number: i + 1),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.step, required this.number});

  final _Step step;
  final int number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(color: primary.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(step.icon, color: primary, size: 20),
              ),
              const Spacer(),
              Text(
                '0$number',
                style: theme.textTheme.titleLarge?.copyWith(color: primary.withValues(alpha: 0.25)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(step.title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            step.description,
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
