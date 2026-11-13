import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Thin wrapper around [CachedNetworkImage] with a shared placeholder/error
/// look, so every listing/category image degrades gracefully offline.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String url;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return Container(
        height: height,
        width: width,
        color: const Color(0xFFEDF1EF),
        alignment: Alignment.center,
        child: const Icon(Icons.image_outlined, color: Colors.black26),
      );
    }
    final image = CachedNetworkImage(
      imageUrl: url,
      height: height,
      width: width,
      fit: fit,
      placeholder: (context, _) => Container(
        height: height,
        width: width,
        color: const Color(0xFFEDF1EF),
      ),
      errorWidget: (context, _, error) => Container(
        height: height,
        width: width,
        color: const Color(0xFFEDF1EF),
        alignment: Alignment.center,
        child: const Icon(Icons.image_outlined, color: Colors.black26),
      ),
    );

    if (borderRadius == null) return image;
    return ClipRRect(borderRadius: borderRadius!, child: image);
  }
}
