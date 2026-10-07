import 'package:flutter/material.dart';

import '../../../../core/widgets/app_network_image.dart';

/// Main image + a strip of extra photos underneath — used by both detail
/// screens. Production lets you tap a thumbnail to swap the main image; we
/// keep that same interaction here.
class DetailImageGallery extends StatefulWidget {
  const DetailImageGallery({super.key, required this.mainImageUrl, required this.galleryImageUrls});

  final String mainImageUrl;
  final List<String> galleryImageUrls;

  @override
  State<DetailImageGallery> createState() => _DetailImageGalleryState();
}

class _DetailImageGalleryState extends State<DetailImageGallery> {
  late String _active = widget.mainImageUrl;

  @override
  Widget build(BuildContext context) {
    final thumbnails = [widget.mainImageUrl, ...widget.galleryImageUrls];

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 4 / 3,
          child: AppNetworkImage(url: _active),
        ),
        if (thumbnails.length > 1)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: thumbnails.length,
                separatorBuilder: (context, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final url = thumbnails[index];
                  final isActive = url == _active;
                  return InkWell(
                    onTap: () => setState(() => _active = url),
                    child: Container(
                      width: 64,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: isActive ? const Color(0xFF1BAE5C) : Colors.transparent, width: 2),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: AppNetworkImage(url: url),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
