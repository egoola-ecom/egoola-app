/// A browsable category from the public category tree.
///
/// Pure data model (no Flutter imports). The tree has no fixed depth: a
/// category with [hasChildren] opens another level (fetched with its id as
/// `parent_id`); one without opens its listings.
///
/// [type] is `product` or `service`. [imageUrl] is an absolute URL, or
/// `null` when the server has no image (the UI then shows a fallback icon).
class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.name,
    required this.type,
    this.nameBn = '',
    this.imageUrl,
    this.parentId,
    this.hasChildren = false,
  });

  final String id;
  final String name;
  final String nameBn;
  final String type;
  final String? imageUrl;
  final String? parentId;
  final bool hasChildren;
}
