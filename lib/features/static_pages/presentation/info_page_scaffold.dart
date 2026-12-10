import 'package:flutter/material.dart';

/// Shared chrome for a static/info screen: an app bar with [title] and a
/// scrollable body padded for readability. Used by About Us, Privacy
/// Policy, Refund Policy, Terms, and Help.
class InfoPageScaffold extends StatelessWidget {
  const InfoPageScaffold({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: children,
      ),
    );
  }
}

/// A bold section heading, matching the web pages' `font-weight-bold`
/// section titles (e.g. "1. Introduction", "What Information do we collect?").
class InfoHeading extends StatelessWidget {
  const InfoHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
    );
  }
}

/// A body paragraph.
class InfoParagraph extends StatelessWidget {
  const InfoParagraph(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}

/// A bulleted list, matching the web pages' `<ul><li>` lists.
class InfoBulletList extends StatelessWidget {
  const InfoBulletList(this.items, {super.key});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(child: Text(item, style: Theme.of(context).textTheme.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
