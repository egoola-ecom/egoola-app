import 'listing.dart';

class ProductSeller {
  const ProductSeller({required this.id, required this.name, required this.avatarUrl});

  final String id;
  final String name;
  final String avatarUrl;
}

/// One purchasable variant of a product (a size/colour combination, or the
/// single default SKU when the product has no options).
class ProductSku {
  const ProductSku({
    required this.id,
    required this.price,
    required this.discountedPrice,
    required this.isDiscountActive,
    required this.inStock,
    required this.availableQty,
    required this.options,
  });

  final String id;
  final double price;
  final double discountedPrice;
  final bool isDiscountActive;
  final bool inStock;
  final int? availableQty;

  /// Attribute name → value name, e.g. `{Size: M, Colour: Red}`. Empty for a
  /// product with no options.
  final Map<String, String> options;
}

/// Wholesale quantity pricing: [minQty]–[maxQty] units cost [price] each.
class PriceTier {
  const PriceTier({required this.minQty, required this.maxQty, required this.price});

  final int minQty;
  final int? maxQty;
  final double price;
}

/// Full public detail of one product (`GET /public/catalog/products/{id}/`).
class ProductDetail {
  const ProductDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryName,
    required this.seller,
    required this.imageUrls,
    required this.price,
    required this.discountedPrice,
    required this.inStock,
    required this.skus,
    required this.priceTiers,
    required this.attributes,
    this.categoryId,
    this.listingType,
    this.brandName,
    this.model,
    this.origin,
    this.warranty,
    this.conditionNote,
    this.minOrderQty,
    this.measurementSymbol,
    this.city,
    this.thana,
    this.state,
    this.country,
  });

  final String id;
  final String title;
  final String description;
  final String? categoryId;
  final String categoryName;
  final String? listingType;
  final String? brandName;
  final String? model;
  final String? origin;
  final String? warranty;
  final String? conditionNote;
  final int? minOrderQty;
  final String? measurementSymbol;
  final String? city;
  final String? thana;
  final String? state;
  final String? country;
  final ProductSeller seller;

  /// Main image first, then the rest of the gallery.
  final List<String> imageUrls;
  final double price;
  final double discountedPrice;
  final bool inStock;
  final List<ProductSku> skus;
  final List<PriceTier> priceTiers;

  /// Free-form spec sheet, rendered as label/value rows.
  final Map<String, String> attributes;

  /// A cart-compatible snapshot at [unitPrice] (the selected SKU's price).
  Listing toListing(double unitPrice) => Listing(
    id: id,
    title: title,
    sellerName: seller.name,
    sellerId: seller.id,
    sellerAvatarUrl: seller.avatarUrl,
    imageUrl: imageUrls.isEmpty ? '' : imageUrls.first,
    price: unitPrice,
    rating: 0,
    reviewCount: 0,
    kind: ListingKind.product,
    categoryId: categoryId,
    subCategoryName: categoryName,
  );
}
