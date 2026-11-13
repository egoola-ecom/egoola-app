import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/env.dart';
import '../../../core/network/dio_client.dart';
import '../domain/seller_profile.dart';
import '../../../core/network/endpoints.dart';

abstract class SellerRepository {
  /// `null` when the seller does not exist or is not visible (404).
  Future<SellerProfile?> fetchSeller(String id);
}

class ApiSellerRepository implements SellerRepository {
  ApiSellerRepository(this._dio);

  final Dio _dio;

  @override
  Future<SellerProfile?> fetchSeller(String id) async {
    final Map<String, dynamic> j;
    try {
      final response = await _dio.get<Map<String, dynamic>>(Endpoints.public.sellers.detail(id));
      j = response.data!;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404 || e.response?.statusCode == 400) return null;
      rethrow;
    }

    String? text(Object? v) => v is String && v.trim().isNotEmpty ? v : (v is num ? '$v' : null);
    final location = (j['location'] as Map<String, dynamic>?) ?? const {};
    final business = j['business'] as Map<String, dynamic>?;
    final contact = j['contact'] as Map<String, dynamic>?;
    final contactFields = contact == null
        ? <String, String>{}
        : {
            for (final e in contact.entries)
              if (text(e.value) != null) e.key: text(e.value)!,
          };

    return SellerProfile(
      id: '${j['id']}',
      name: j['name'] as String,
      avatarUrl: Env.absoluteMediaUrl(j['profile_pic_url'] as String?) ?? '',
      memberSince: DateTime.tryParse('${j['member_since']}'),
      productCount: j['product_count'] as int? ?? 0,
      gigCount: j['gig_count'] as int? ?? 0,
      country: text(location['country']),
      state: text(location['state']),
      city: text(location['city']),
      thana: text(location['thana']),
      business: business == null
          ? null
          : SellerBusiness(
              businessType: text(business['business_type']),
              mainProduct: text(business['main_product']),
              description: text(business['description']),
              establishedYear: text(business['established_year']),
              employeesRange: text(business['employees_range']),
            ),
      contact: contactFields.isEmpty ? null : contactFields,
      skills: text(j['skills']),
      education: text(j['education']),
      experience: text(j['experience']),
    );
  }
}

final sellerRepositoryProvider = Provider<SellerRepository>((ref) => ApiSellerRepository(ref.watch(dioProvider)));

final sellerProfileProvider = FutureProvider.family<SellerProfile?, String>((ref, id) {
  return ref.watch(sellerRepositoryProvider).fetchSeller(id);
});
