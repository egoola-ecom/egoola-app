import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/detail_screen_skeleton.dart';
import '../../catalog/data/catalog_providers.dart';
import '../../catalog/presentation/widgets/detail_spec_row.dart';
import '../../catalog/presentation/widgets/listing_feed.dart';
import '../../messaging/presentation/message_seller_sheet.dart';
import '../data/seller_repository.dart';
import '../domain/seller_profile.dart';

/// A seller's public page: profile, business and contact blocks (each only
/// when the seller filled it in), then two tabs listing their products and
/// gigs.
class SellerScreen extends ConsumerWidget {
  const SellerScreen({super.key, required this.sellerId});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sellerAsync = ref.watch(sellerProfileProvider(sellerId));

    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: sellerAsync.when(
        data: (seller) {
          if (seller == null) return const Center(child: Text('This seller could not be found.'));
          return _SellerBody(seller: seller);
        },
        loading: () => const DetailScreenSkeleton(),
        error: (e, s) => const Center(child: Text('Could not load this seller.')),
      ),
    );
  }
}

class _SellerBody extends ConsumerStatefulWidget {
  const _SellerBody({required this.seller});

  final SellerProfile seller;

  @override
  ConsumerState<_SellerBody> createState() => _SellerBodyState();
}

class _SellerBodyState extends ConsumerState<_SellerBody> {
  bool _showGigs = false;

  @override
  Widget build(BuildContext context) {
    final seller = widget.seller;
    final business = seller.business;
    final contact = seller.contact;
    final product = productQuery(sellerId: seller.id);
    final gig = gigQuery(sellerId: seller.id);
    final feedAsync = _showGigs ? ref.watch(gigFeedProvider(gig)) : ref.watch(productFeedProvider(product));
    final feed = feedAsync.value;
    final VoidCallback loadMore = _showGigs
        ? ref.read(gigFeedProvider(gig).notifier).loadMore
        : ref.read(productFeedProvider(product).notifier).loadMore;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundImage: seller.avatarUrl.isEmpty ? null : NetworkImage(seller.avatarUrl),
                child: seller.avatarUrl.isEmpty ? const Icon(Icons.storefront_outlined, size: 28) : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(seller.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    if (seller.memberSince != null)
                      Text(
                        'Member since ${DateFormat('MMM yyyy').format(seller.memberSince!)}',
                        style: const TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                    if (seller.locationText.isNotEmpty)
                      Text(seller.locationText, style: const TextStyle(color: Colors.black54, fontSize: 13)),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: seller.id.isEmpty
                    ? null
                    : () => showMessageSellerSheet(context, ref, sellerId: int.tryParse(seller.id), sellerName: seller.name),
                icon: const Icon(Icons.mail_outline_rounded, size: 18),
                label: const Text('Message'),
              ),
            ],
          ),
        ),
        if (business != null)
          _Block(
            title: 'Business',
            rows: [
              ('Type', business.businessType),
              ('Main Product', business.mainProduct),
              ('Established', business.establishedYear),
              ('Employees', business.employeesRange),
              ('About', business.description),
            ],
          ),
        if (seller.skills != null || seller.education != null || seller.experience != null)
          _Block(
            title: 'Profile',
            rows: [('Skills', seller.skills), ('Education', seller.education), ('Experience', seller.experience)],
          ),
        if (contact != null)
          _Block(title: 'Contact', rows: [for (final e in contact.entries) (_label(e.key), e.value)]),
        const Divider(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: false, label: Text('Products (${seller.productCount})')),
              ButtonSegment(value: true, label: Text('Services (${seller.gigCount})')),
            ],
            selected: {_showGigs},
            onSelectionChanged: (v) => setState(() => _showGigs = v.first),
          ),
        ),
        ListingFeed(
          listingsAsync: feedAsync.whenData((f) => f.items),
          itemLabel: _showGigs ? 'Services' : 'Products',
          totalCount: feed?.count,
          onLoadMore: feed != null && feed.hasMore ? loadMore : null,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  String _label(String key) => switch (key) {
    'public_email' => 'Email',
    'whatsapp' => 'WhatsApp',
    'wechat' => 'WeChat',
    _ => key[0].toUpperCase() + key.substring(1),
  };
}

/// A titled group of label/value rows; rows with a null value are skipped,
/// and the whole block hides if nothing is left.
class _Block extends StatelessWidget {
  const _Block({required this.title, required this.rows});

  final String title;
  final List<(String, String?)> rows;

  @override
  Widget build(BuildContext context) {
    final present = [
      for (final r in rows)
        if (r.$2 != null) (r.$1, r.$2!),
    ];
    if (present.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          for (final r in present) DetailSpecRow(leftLabel: r.$1, leftValue: r.$2),
        ],
      ),
    );
  }
}
