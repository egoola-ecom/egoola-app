import 'package:dio/dio.dart';

import '../../../core/constants/env.dart';
import '../domain/promo_banner.dart';
import '../../../core/network/endpoints.dart';

abstract class BannerRepository {
  /// Live hero banners, in the order the server sends them.
  Future<List<PromoBanner>> fetchHeroBanners();
}

class ApiBannerRepository implements BannerRepository {
  ApiBannerRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<PromoBanner>> fetchHeroBanners() async {
    final response = await _dio.get<List<dynamic>>(
      Endpoints.public.banners,
      queryParameters: {'placement': 'hero'},
    );
    return [
      for (final row in response.data ?? const [])
        if (Env.absoluteMediaUrl((row as Map<String, dynamic>)['image_url'] as String?) case final image?)
          PromoBanner(
            id: '${row['id']}',
            imageUrl: image,
            heading: (row['heading'] as String?) ?? '',
            smallHeading: (row['small_heading'] as String?) ?? '',
            linkUrl: row['link_url'] as String?,
          ),
    ];
  }
}
