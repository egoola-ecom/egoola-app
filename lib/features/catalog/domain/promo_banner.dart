import 'package:flutter/material.dart';

/// A single promotional banner shown at the top of Home, below the location
/// filters — a mock stand-in for the real site's admin-uploaded banner
/// images.
class PromoBanner {
  const PromoBanner({
    required this.title,
    required this.subtitle,
    required this.colors,
  });

  final String title;
  final String subtitle;
  final List<Color> colors;
}
