import 'package:dio/dio.dart';

import '../../../core/constants/env.dart';
import '../domain/service_category.dart';
import '../../../core/network/endpoints.dart';

/// Contract for the public category tree (`GET /public/catalog/categories/`).
abstract class CategoryRepository {
  /// Top-level categories of [type] (`product` or `service`).
  Future<List<ServiceCategory>> fetchRoots(String type);

  /// Direct children of [parentId] — empty for a leaf.
  Future<List<ServiceCategory>> fetchChildren(String parentId);

  /// A category previously returned by this repository, or `null`.
  ServiceCategory? cached(String id);
}

class ApiCategoryRepository implements CategoryRepository {
  ApiCategoryRepository(this._dio);

  final Dio _dio;
  static const _pageSize = 100; // server maximum

  /// Every category seen so far, so a screen holding only an id can still
  /// resolve its parent/type (the API has no single-category endpoint).
  final Map<String, ServiceCategory> _cache = {};

  @override
  ServiceCategory? cached(String id) => _cache[id];

  @override
  Future<List<ServiceCategory>> fetchRoots(String type) => _fetchAll({'type': type});

  @override
  Future<List<ServiceCategory>> fetchChildren(String parentId) => _fetchAll({'parent_id': parentId});

  Future<List<ServiceCategory>> _fetchAll(Map<String, dynamic> query) async {
    final result = <ServiceCategory>[];
    var page = 1;
    while (true) {
      final response = await _dio.get<Map<String, dynamic>>(
        Endpoints.public.categories,
        queryParameters: {...query, 'page': page, 'page_size': _pageSize},
      );
      final data = response.data!;
      for (final row in data['results'] as List) {
        final category = _fromJson(row as Map<String, dynamic>);
        _cache[category.id] = category;
        result.add(category);
      }
      if (page >= (data['total_pages'] as int)) break;
      page++;
    }
    return result;
  }

  ServiceCategory _fromJson(Map<String, dynamic> json) => ServiceCategory(
    id: '${json['id']}',
    name: json['name'] as String,
    nameBn: (json['name_bn'] as String?) ?? '',
    type: json['type'] as String,
    imageUrl: Env.absoluteMediaUrl(json['image_url'] as String?),
    parentId: json['parent'] == null ? null : '${json['parent']}',
    hasChildren: json['has_children'] as bool? ?? false,
  );
}
