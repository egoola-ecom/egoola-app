/// One of the 5 fixed product-marketplace sections shown as icons under the
/// home banner (Used Mall, Village Product, Retail Shop, Wholesale Shop,
/// Brand Wall) — always visible regardless of Products/Services mode,
/// exactly like on the production site.
class GrandCategory {
  const GrandCategory({required this.id, required this.name, required this.iconKey});

  final String id;
  final String name;
  final String iconKey;
}
