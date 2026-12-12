import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/env.dart';
import '../../../core/widgets/detail_screen_skeleton.dart';
import '../../cart/data/cart_providers.dart';
import '../../cart/data/cart_repository.dart';
import '../../auth/presentation/require_sign_in.dart';
import '../../engagement/data/favourites_providers.dart';
import '../../reviews/presentation/widgets/reviews_section.dart';
import '../../messaging/presentation/message_seller_sheet.dart';
import '../data/catalog_providers.dart';
import '../domain/product_detail.dart';
import 'widgets/detail_image_gallery.dart';
import 'widgets/detail_spec_row.dart';

/// A single product's page — one shared screen for every product type
/// (Used Mall, Village Product, Retail Shop, Wholesale Shop, Brand Wall),
/// loaded from `GET /public/catalog/products/{id}/`. "You may also like" is
/// intentionally left out — on production it's hidden on mobile too.
class ListingDetailScreen extends ConsumerStatefulWidget {
  const ListingDetailScreen({super.key, required this.listingId});

  final String listingId;

  @override
  ConsumerState<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends ConsumerState<ListingDetailScreen> {
  /// Attribute name → chosen value name. `null` until first built from the
  /// product, then defaults to the first in-stock SKU's combination.
  Map<String, String>? _selection;
  int _qty = 1;
  bool _qtyReady = false;
  bool _adding = false;

  void _share(ProductDetail product) {
    final url = '${Env.buyerWebBaseUrl}/buyer/product/${product.id}';
    SharePlus.instance.share(ShareParams(text: '${product.title}\n$url', subject: product.title));
  }

  /// Adds the selected variant to the buyer's cart for this seller. Returns
  /// whether it worked; the server's `400` (stock, invisible…) is shown as is.
  Future<bool> _addToCart(ProductDetail product, ProductSku sku) async {
    if (!requireSignIn(context, ref)) return false;
    setState(() => _adding = true);
    try {
      await ref.read(cartActionsProvider).addProduct(listingId: product.id, skuId: sku.id, qty: _qty);
      return true;
    } on CartException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      return false;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Could not add to cart. Please try again.')));
      }
      return false;
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Map<String, String> _defaultSelection(ProductDetail p) {
    if (p.skus.isEmpty) return {};
    final sku = p.skus.firstWhere((s) => s.inStock, orElse: () => p.skus.first);
    return Map.of(sku.options);
  }

  ProductSku? _selectedSku(ProductDetail p, Map<String, String> selection) {
    for (final sku in p.skus) {
      if (sku.options.length == selection.length && sku.options.entries.every((e) => selection[e.key] == e.value)) {
        return sku;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.listingId));
    final favourites = ref.watch(favouritesProvider);

    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: productAsync.when(
        data: (product) {
          if (product == null) {
            return const Center(child: Text('This product could not be found.'));
          }
          final selection = _selection ??= _defaultSelection(product);
          final sku = _selectedSku(product, selection);
          final unitPrice = sku?.discountedPrice ?? product.discountedPrice;
          final originalPrice = sku?.price ?? product.price;
          final inStock = sku?.inStock ?? product.inStock;
          if (!_qtyReady) {
            // Start at the listing's minimum order, like the web storefront.
            _qty = product.minOrderQty ?? 1;
            _qtyReady = true;
          }
          final maxQty = sku?.availableQty;
          final canBuy = inStock && sku != null && !_adding;
          final isFavourite = favourites.contains(product.id);

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(
                  'Product Information',
                  style: TextStyle(color: Color(0xFF1BAE5C), fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              DetailImageGallery(
                mainImageUrl: product.imageUrls.isEmpty ? '' : product.imageUrls.first,
                galleryImageUrls: product.imageUrls.length > 1 ? product.imageUrls.sublist(1) : const [],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, height: 1.25),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      color: const Color(0xFFF2F3F2),
                      padding: const EdgeInsets.all(12),
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        children: [
                          const Text('Price', style: TextStyle(color: Color(0xFF808080), fontSize: 16)),
                          Text(
                            'BDT ${unitPrice.toStringAsFixed(0)} ৳',
                            style: const TextStyle(color: Colors.redAccent, fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          if (originalPrice > unitPrice)
                            Text(
                              '${originalPrice.toStringAsFixed(0)} ৳',
                              style: const TextStyle(color: Color(0xFF808080), decoration: TextDecoration.lineThrough),
                            ),
                          Text(
                            inStock ? 'In stock' : 'Out of stock',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: inStock ? const Color(0xFF1BAE5C) : Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (sku?.availableQty != null && inStock)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '${sku!.availableQty} available',
                          style: const TextStyle(color: Color(0xFF808080), fontSize: 13),
                        ),
                      ),
                    ..._variantPicker(product, selection),
                    if (inStock)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Row(
                          children: [
                            const Text(
                              'Quantity',
                              style: TextStyle(color: Color(0xFF808080), fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                              icon: const Icon(Icons.remove_circle_outline),
                              tooltip: 'Decrease quantity',
                            ),
                            Text('$_qty', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            IconButton(
                              onPressed: maxQty == null || _qty < maxQty ? () => setState(() => _qty++) : null,
                              icon: const Icon(Icons.add_circle_outline),
                              tooltip: 'Increase quantity',
                            ),
                          ],
                        ),
                      ),
                    if (product.priceTiers.isNotEmpty) _PriceTiersTable(tiers: product.priceTiers),
                    const SizedBox(height: 10),
                    DetailSpecRow(
                      leftLabel: 'Category',
                      leftValue: product.categoryName.isEmpty ? '—' : product.categoryName,
                      rightLabel: 'Brand',
                      rightValue: product.brandName ?? '—',
                    ),
                    DetailSpecRow(
                      leftLabel: 'District',
                      leftValue: product.city ?? product.state ?? '—',
                      rightLabel: 'Thana',
                      rightValue: product.thana ?? '—',
                    ),
                    if (product.model != null || product.origin != null)
                      DetailSpecRow(
                        leftLabel: 'Model',
                        leftValue: product.model ?? '—',
                        rightLabel: 'Origin',
                        rightValue: product.origin ?? '—',
                      ),
                    if (product.warranty != null || product.minOrderQty != null)
                      DetailSpecRow(
                        leftLabel: 'Warranty',
                        leftValue: product.warranty ?? '—',
                        rightLabel: 'Min Order',
                        rightValue: product.minOrderQty == null
                            ? '—'
                            : '${product.minOrderQty}${product.measurementSymbol == null ? '' : ' ${product.measurementSymbol}'}',
                      ),
                    if (product.conditionNote != null)
                      DetailSpecRow(leftLabel: 'Condition', leftValue: product.conditionNote!),
                    for (final entry in product.attributes.entries)
                      DetailSpecRow(leftLabel: entry.key, leftValue: entry.value),
                    const SizedBox(height: 8),
                    _SellerBlock(seller: product.seller),
                    const SizedBox(height: 8),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Text(
                      'Product Description',
                      style: TextStyle(color: Color(0xFF808080), fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.description.isEmpty
                          ? 'No additional description provided by the seller.'
                          : product.description,
                      style: const TextStyle(height: 1.5),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            if (!requireSignIn(context, ref)) return;
                            final saved = await ref.read(favouritesProvider.notifier).toggle(product.id);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(saved ? 'Added to Favourites' : 'Removed from Favourites')),
                            );
                          },
                          icon: Icon(isFavourite ? Icons.star_rounded : Icons.star_border_rounded, size: 18),
                          label: const Text('Favourit'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _share(product),
                          icon: const Icon(Icons.share_outlined, size: 18),
                          label: const Text('Share'),
                        ),
                        OutlinedButton.icon(
                          onPressed: canBuy
                              ? () async {
                                  if (await _addToCart(product, sku)) {
                                    if (!context.mounted) return;
                                    final seller = product.seller.id.isEmpty ? '0' : product.seller.id;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${product.title} added to cart'),
                                        action: SnackBarAction(
                                          label: 'View cart',
                                          onPressed: () => context.go('/cart/view?type=product&seller=$seller'),
                                        ),
                                      ),
                                    );
                                  }
                                }
                              : null,
                          icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                          label: const Text('Add To Cart'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: canBuy
                                ? () async {
                                    if (!await _addToCart(product, sku)) return;
                                    if (!context.mounted) return;
                                    // `go`, not `push`: pushing a nested branch route from a different
                                    // branch's context lands on that branch's root when it hasn't been
                                    // visited yet — a go_router StatefulShellRoute quirk.
                                    context.go(
                                      Uri(
                                        path: '/cart/view',
                                        queryParameters: {
                                          'type': 'product',
                                          'seller': product.seller.id.isEmpty ? '0' : product.seller.id,
                                        },
                                      ).toString(),
                                    );
                                  }
                                : null,
                            child: const Text('Start Order'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: product.seller.id.isEmpty
                                ? null
                                : () => showMessageSellerSheet(
                                      context,
                                      ref,
                                      sellerId: int.tryParse(product.seller.id),
                                      listingId: int.tryParse(product.id),
                                      sellerName: product.seller.name,
                                    ),
                            icon: const Icon(Icons.mail_outline_rounded, size: 18),
                            label: const Text('Contact Supplier'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
              ReviewsSection(listingId: product.id),
            ],
          );
        },
        loading: () => const DetailScreenSkeleton(),
        error: (e, s) => const Center(child: Text('Could not load this product.')),
      ),
    );
  }

  /// One chip group per option (Size, Colour…). A value is enabled only if
  /// some SKU has it together with the other currently-chosen options.
  List<Widget> _variantPicker(ProductDetail product, Map<String, String> selection) {
    final names = <String>[];
    final values = <String, List<String>>{};
    for (final sku in product.skus) {
      for (final e in sku.options.entries) {
        if (!values.containsKey(e.key)) {
          names.add(e.key);
          values[e.key] = [];
        }
        if (!values[e.key]!.contains(e.value)) values[e.key]!.add(e.value);
      }
    }
    if (names.isEmpty) return const [];

    bool exists(String name, String value) {
      return product.skus.any(
        (s) => s.options[name] == value && selection.entries.every((e) => e.key == name || s.options[e.key] == e.value),
      );
    }

    return [
      for (final name in names) ...[
        const SizedBox(height: 12),
        Text(
          name,
          style: const TextStyle(color: Color(0xFF808080), fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final value in values[name]!)
              ChoiceChip(
                label: Text(value),
                selected: selection[name] == value,
                onSelected: (_) => setState(() {
                  _qty = product.minOrderQty ?? 1;
                  final next = Map.of(selection)..[name] = value;
                  if (_selectedSku(product, next) == null) {
                    // The other chosen options don't exist with this value — jump to the nearest real combination.
                    final fallback = product.skus.firstWhere((s) => s.options[name] == value);
                    _selection = Map.of(fallback.options);
                  } else {
                    _selection = next;
                  }
                }),
                // Dim values that don't combine with the current choice, but keep them tappable.
                labelStyle: TextStyle(color: exists(name, value) ? null : Colors.black38),
              ),
          ],
        ),
      ],
    ];
  }
}

class _PriceTiersTable extends StatelessWidget {
  const _PriceTiersTable({required this.tiers});

  final List<PriceTier> tiers;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Wholesale Prices',
            style: TextStyle(color: Color(0xFF808080), fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Table(
            border: TableBorder.all(color: const Color(0xFFE0E0E0)),
            children: [
              const TableRow(
                decoration: BoxDecoration(color: Color(0xFFF2F3F2)),
                children: [_Cell('Quantity', bold: true), _Cell('Price / unit', bold: true)],
              ),
              for (final t in tiers)
                TableRow(
                  children: [
                    _Cell(t.maxQty == null ? '${t.minQty}+' : '${t.minQty} – ${t.maxQty}'),
                    _Cell('BDT ${t.price.toStringAsFixed(0)} ৳'),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.text, {this.bold = false});

  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(text, style: TextStyle(fontSize: 13, fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
    );
  }
}

class _SellerBlock extends StatelessWidget {
  const _SellerBlock({required this.seller});

  final ProductSeller seller;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: seller.id.isEmpty ? null : () => context.push('/seller/${seller.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundImage: seller.avatarUrl.isEmpty ? null : NetworkImage(seller.avatarUrl),
              child: seller.avatarUrl.isEmpty ? const Icon(Icons.storefront_outlined, size: 16) : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Seller : ${seller.name}', style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            if (seller.id.isNotEmpty) const Icon(Icons.chevron_right_rounded, color: Colors.black38),
          ],
        ),
      ),
    );
  }
}
