/// A browsable service/product category shown on the landing page.
///
/// Pure data model (no Flutter imports) so it stays testable and matches the
/// `domain/` layer of a feature. [iconKey] is resolved to an actual icon by
/// the presentation layer (see `catalog/presentation/widgets/category_tile.dart`).
class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.name,
    required this.iconKey,
  });

  final String id;
  final String name;
  final String iconKey;
}
