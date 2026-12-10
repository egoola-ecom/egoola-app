import 'package:dio/dio.dart';

import '../../../core/network/endpoints.dart';

/// One row of a geography level — just enough for a dropdown.
class GeoOption {
  const GeoOption({required this.id, required this.name});

  final int id;
  final String name;
}

/// The full Country → State → City → Thana cascade (`/public/geography/…`),
/// unlike [GeographyRepository] in the catalog feature, which only ever
/// fetches Bangladesh's districts/thanas. The address form needs every
/// level so a buyer can address a delivery anywhere, not just Bangladesh.
abstract class FullGeographyRepository {
  Future<List<GeoOption>> fetchCountries();

  Future<List<GeoOption>> fetchStates(int countryId);

  Future<List<GeoOption>> fetchCities({required int countryId, required int stateId});

  Future<List<GeoOption>> fetchThanas({required int countryId, required int stateId, required int cityId});
}

class ApiFullGeographyRepository implements FullGeographyRepository {
  ApiFullGeographyRepository(this._dio);

  final Dio _dio;
  static const _limit = 500; // server maximum for this endpoint

  @override
  Future<List<GeoOption>> fetchCountries() => _fetchAll(Endpoints.public.geography.countries, const {});

  @override
  Future<List<GeoOption>> fetchStates(int countryId) =>
      _fetchAll(Endpoints.public.geography.states, {'country': countryId});

  @override
  Future<List<GeoOption>> fetchCities({required int countryId, required int stateId}) =>
      _fetchAll(Endpoints.public.geography.cities, {'country': countryId, 'state': stateId});

  @override
  Future<List<GeoOption>> fetchThanas({required int countryId, required int stateId, required int cityId}) =>
      _fetchAll(Endpoints.public.geography.thanas, {'country': countryId, 'state': stateId, 'city': cityId});

  Future<List<GeoOption>> _fetchAll(String path, Map<String, dynamic> query) async {
    final result = <GeoOption>[];
    var offset = 0;
    while (true) {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: {...query, 'limit': _limit, 'offset': offset},
      );
      final data = response.data!;
      for (final row in data['results'] as List) {
        final json = row as Map<String, dynamic>;
        result.add(GeoOption(id: json['id'] as int, name: json['name'] as String));
      }
      final results = data['results'] as List;
      if (data['next'] == null || results.isEmpty) break;
      offset += _limit;
    }
    return result;
  }
}
