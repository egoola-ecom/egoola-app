/// Which half of the marketplace the buyer is currently browsing.
///
/// The production site keeps two separate worlds — physical products and
/// freelance/home services — switched by a toggle, each with its own
/// category tree and feed. This enum is the mobile equivalent of that
/// switch.
enum MarketplaceMode {
  products,
  services;

  String get label => switch (this) {
        MarketplaceMode.products => 'Products',
        MarketplaceMode.services => 'Services',
      };
}
