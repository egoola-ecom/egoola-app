import 'package:dio/dio.dart';
import '../../../core/network/endpoints.dart';

/// A place in the geography tree (a district, a thana…).
class GeoPlace {
  const GeoPlace({required this.id, required this.name, this.countryId, this.stateId});

  final int id;
  final String name;

  /// Parent ids the API returns on city/thana rows (`null` when absent).
  final int? countryId;
  final int? stateId;
}

/// Contract for the public geography dropdowns (`/public/geography/…`).
/// These lists are limit/offset paged, unlike the rest of the public API.
abstract class GeographyRepository {
  /// Districts (cities) of Bangladesh — the app's one operating country.
  Future<List<GeoPlace>> fetchDistricts();

  /// Thanas under [districtId] — often empty, which is normal.
  Future<List<GeoPlace>> fetchThanas(int districtId);

  /// Every country — the top of the full Country→State→City→Thana cascade
  /// (used where a buyer may pick outside Bangladesh, e.g. catalog filters
  /// and the address form — unlike [fetchDistricts], which stays BD-only
  /// for Home's quick location filter).
  Future<List<GeoPlace>> fetchCountries();

  /// States/divisions under [countryId].
  Future<List<GeoPlace>> fetchStates(int countryId);

  /// Cities under [stateId].
  Future<List<GeoPlace>> fetchCitiesOf(int stateId);
}

class ApiGeographyRepository implements GeographyRepository {
  ApiGeographyRepository(this._dio);

  final Dio _dio;
  static const _limit = 1000; // server maximum
  static const _country = 'Bangladesh';

  int? _countryId;

  @override
  Future<List<GeoPlace>> fetchDistricts() async {
    final countryId = _countryId ??= await _findCountryId();
    return _fetchAll(Endpoints.public.geography.cities, {'country': countryId});
  }

  @override
  Future<List<GeoPlace>> fetchThanas(int districtId) {
    return _fetchAll(Endpoints.public.geography.thanas, {'city': districtId});
  }

  @override
  Future<List<GeoPlace>> fetchCountries() {
    return _fetchAll(Endpoints.public.geography.countries, const {});
  }

  @override
  Future<List<GeoPlace>> fetchStates(int countryId) {
    return _fetchAll(Endpoints.public.geography.states, {'country': countryId});
  }

  @override
  Future<List<GeoPlace>> fetchCitiesOf(int stateId) {
    return _fetchAll(Endpoints.public.geography.cities, {'state': stateId});
  }

  Future<int> _findCountryId() async {
    final matches = await _fetchAll(Endpoints.public.geography.countries, {'search': _country});
    return matches.firstWhere((c) => c.name.toLowerCase() == _country.toLowerCase()).id;
  }

  Future<List<GeoPlace>> _fetchAll(String path, Map<String, dynamic> query) async {
    final result = <GeoPlace>[];
    var offset = 0;
    while (true) {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: {...query, 'limit': _limit, 'offset': offset},
      );
      final data = response.data!;
      for (final row in data['results'] as List) {
        final json = row as Map<String, dynamic>;
        result.add(
          GeoPlace(
            id: json['id'] as int,
            name: json['name'] as String,
            countryId: json['country'] as int?,
            stateId: json['state'] as int?,
          ),
        );
      }
      if (data['next'] == null) break;
      offset += _limit;
    }
    return result;
  }
}
