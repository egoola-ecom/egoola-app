import 'package:dio/dio.dart';

import '../../../core/network/endpoints.dart';
import '../../catalog/data/gig_repository.dart';
import '../../catalog/data/product_repository.dart';
import '../../catalog/domain/listing.dart';
import '../../catalog/domain/paged_listings.dart';

/// Contract for the buyer's wishlist (`/buyer/favourites/`). One flat list
/// per buyer — no seller split — holding products and gigs together.
abstract class FavouritesRepository {
  /// [type] is `product`, `service`, or `null` for both kinds mixed.
  Future<PagedListings> fetchPage({String? type, required int page});

  /// Every saved listing id, for the heart icons.
  Future<Set<String>> fetchAllIds();

  /// Idempotent: saving an already-saved listing succeeds quietly.
  Future<void> save(String listingId);

  /// Idempotent: un-saving something never saved succeeds quietly.
  Future<void> remove(String listingId);
}

class ApiFavouritesRepository implements FavouritesRepository {
  ApiFavouritesRepository(this._dio);

  final Dio _dio;
  static const _pageSize = 20;
  static const _idsPageSize = 100;

  Future<Map<String, dynamic>> _get(String? type, int page, int pageSize) async {
    final response = await _dio.get<Map<String, dynamic>>(
      Endpoints.buyer.favourites.list,
      queryParameters: {'page': page, 'page_size': pageSize, 'type': ?type},
    );
    return response.data!;
  }

  // `listing` has the same shape as the public list row; `catalog_type`
  // says which of the two it is.
  Listing _toListing(Map<String, dynamic> row) {
    final listing = row['listing'] as Map<String, dynamic>;
    return row['catalog_type'] == 'service' ? gigRowToListing(listing) : productRowToListing(listing);
  }

  @override
  Future<PagedListings> fetchPage({String? type, required int page}) async {
    final data = await _get(type, page, _pageSize);
    return PagedListings(
      items: [for (final row in data['results'] as List) _toListing(row as Map<String, dynamic>)],
      count: data['count'] as int,
      page: data['page'] as int,
      totalPages: data['total_pages'] as int,
    );
  }

  @override
  Future<Set<String>> fetchAllIds() async {
    final ids = <String>{};
    var page = 1;
    while (true) {
      final data = await _get(null, page, _idsPageSize);
      for (final row in data['results'] as List) {
        ids.add('${((row as Map<String, dynamic>)['listing'] as Map<String, dynamic>)['id']}');
      }
      if (page >= (data['total_pages'] as int)) break;
      page++;
    }
    return ids;
  }

  @override
  Future<void> save(String listingId) async {
    await _dio.post<dynamic>(Endpoints.buyer.favourites.list, data: {'listing': int.parse(listingId)});
  }

  @override
  Future<void> remove(String listingId) async {
    await _dio.delete<dynamic>(Endpoints.buyer.favourites.detail(listingId));
  }
}
