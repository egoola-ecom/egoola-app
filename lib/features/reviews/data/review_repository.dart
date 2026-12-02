import 'package:dio/dio.dart';

import '../../../core/network/endpoints.dart';
import '../domain/review.dart';

/// A rejected review call, already turned into words the buyer can read —
/// the server answers a duplicate or not-yet-delivered attempt with `400`.
class ReviewException implements Exception {
  const ReviewException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class ReviewRepository {
  /// A listing's public reviews (+ replies), newest first. Pass [cursorUrl]
  /// (the previous page's [ReviewPage.next]) to fetch the next page instead
  /// of the first one.
  Future<ReviewPage> fetchPublicReviews({required String listingId, String? cursorUrl});

  /// The buyer's own reviews, optionally filtered to one order.
  Future<List<Review>> fetchMyReviews({int? orderId});

  /// Write-once: only once [orderId] is delivered, and only once per
  /// (order, listing) — the server rejects anything else with `400`.
  Future<Review> create({required int orderId, required String listingId, required String content});
}

class ApiReviewRepository implements ReviewRepository {
  ApiReviewRepository(this._dio);

  final Dio _dio;

  @override
  Future<ReviewPage> fetchPublicReviews({required String listingId, String? cursorUrl}) async {
    final response = cursorUrl != null
        ? await _dio.get<Map<String, dynamic>>(cursorUrl)
        : await _dio.get<Map<String, dynamic>>(Endpoints.public.reviews, queryParameters: {'listing': listingId});
    final data = response.data!;
    return ReviewPage(
      items: [for (final row in data['results'] as List? ?? const []) Review.fromJson(row as Map<String, dynamic>)],
      next: data['next'] as String?,
    );
  }

  @override
  Future<List<Review>> fetchMyReviews({int? orderId}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      Endpoints.buyer.reviews.list,
      queryParameters: {'order': ?orderId},
    );
    final data = response.data!;
    return [for (final row in data['results'] as List? ?? const []) Review.fromJson(row as Map<String, dynamic>)];
  }

  @override
  Future<Review> create({required int orderId, required String listingId, required String content}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        Endpoints.buyer.reviews.list,
        data: {'order': orderId, 'listing': int.parse(listingId), 'content': content},
      );
      return Review.fromJson(response.data!);
    } on DioException catch (e) {
      final body = e.response?.data;
      if (e.response?.statusCode == 400 && body is Map) {
        final messages = <String>[];
        body.forEach((key, value) {
          final text = value is List ? value.map((m) => '$m').join(' ') : '$value';
          if (text.isNotEmpty) messages.add(text);
        });
        if (messages.isNotEmpty) throw ReviewException(messages.join('\n'));
      }
      rethrow;
    }
  }
}
