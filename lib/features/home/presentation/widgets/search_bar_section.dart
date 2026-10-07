import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The "What are you looking for ..." search box — matches production's
/// wording and placement (its own section, not inside a hero banner).
class SearchBarSection extends StatelessWidget {
  const SearchBarSection({super.key});

  void _openSearch(BuildContext context, [String query = '']) {
    final q = query.trim();
    context.push(q.isEmpty ? '/search' : '/search?q=${Uri.encodeQueryComponent(q)}');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: TextField(
        readOnly: true,
        onTap: () => _openSearch(context),
        decoration: InputDecoration(
          hintText: 'What are you looking for ...',
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFD8DDDA)),
          ),
          suffixIcon: IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _openSearch(context),
          ),
        ),
      ),
    );
  }
}
