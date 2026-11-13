/// A live hero banner from the admin's CMS (`GET /public/cms/banners/`).
class PromoBanner {
  const PromoBanner({required this.id, required this.imageUrl, this.heading = '', this.smallHeading = '', this.linkUrl});

  final String id;

  /// Absolute image URL.
  final String imageUrl;
  final String heading;
  final String smallHeading;

  /// A same-app path (`/x`), a full URL, or `null`/empty for a decorative banner.
  final String? linkUrl;
}
