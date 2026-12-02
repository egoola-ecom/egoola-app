import 'package:dio/dio.dart';

import '../../../core/network/endpoints.dart';
import '../domain/job.dart';

/// A rejected jobs call. The server sends a bare string, `{detail}`, or
/// `{field: message | [messages]}`; [fields] keeps the per-field ones (`skus`,
/// `category`, `status`, `price_tier_id`…) and [message] the rest.
class JobException implements Exception {
  const JobException({this.fields = const {}, this.message, this.notFound = false});

  final Map<String, String> fields;
  final String? message;
  final bool notFound;

  /// Whatever the buyer should read: the general message, else the first field's.
  String get text => message ?? (fields.isEmpty ? 'Something went wrong. Please try again.' : fields.values.first);

  @override
  String toString() => text;
}

abstract class JobRepository {
  Future<PageOf<JobSummary>> fetchJobs({String? status, String? search, int page = 1});

  Future<Job> fetchJob(int id);

  Future<Job> create(Map<String, dynamic> body);

  /// Edit and status moves are the same PATCH.
  Future<Job> update(int id, Map<String, dynamic> body);

  Future<PageOf<JobBid>> fetchBids(int jobId, {String? status, int page = 1});

  /// [tierId] only when the bid quoted more than one price option.
  Future<AcceptResult> acceptBid(int jobId, int bidId, {int? tierId});
}

class ApiJobRepository implements JobRepository {
  ApiJobRepository(this._dio);

  final Dio _dio;
  static const _pageSize = 10;

  @override
  Future<PageOf<JobSummary>> fetchJobs({String? status, String? search, int page = 1}) async {
    final data = await _guard(
      () => _dio.get<dynamic>(
        Endpoints.buyer.jobs.resource.list,
        queryParameters: {
          'page': page,
          'page_size': _pageSize,
          if (status != null && status.isNotEmpty) 'status': status,
          if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        },
      ),
    );
    return _page(data, JobSummary.fromJson, page);
  }

  @override
  Future<Job> fetchJob(int id) async =>
      Job.fromJson(await _guard(() => _dio.get<dynamic>(Endpoints.buyer.jobs.resource.detail(id))));

  @override
  Future<Job> create(Map<String, dynamic> body) async =>
      Job.fromJson(await _guard(() => _dio.post<dynamic>(Endpoints.buyer.jobs.resource.list, data: body)));

  @override
  Future<Job> update(int id, Map<String, dynamic> body) async =>
      Job.fromJson(await _guard(() => _dio.patch<dynamic>(Endpoints.buyer.jobs.resource.detail(id), data: body)));

  @override
  Future<PageOf<JobBid>> fetchBids(int jobId, {String? status, int page = 1}) async {
    final data = await _guard(
      () => _dio.get<dynamic>(
        Endpoints.buyer.jobs.bids(jobId),
        queryParameters: {'page': page, 'page_size': _pageSize, if (status != null && status.isNotEmpty) 'status': status},
      ),
    );
    return _page(data, JobBid.fromJson, page);
  }

  @override
  Future<AcceptResult> acceptBid(int jobId, int bidId, {int? tierId}) async {
    final data = await _guard(
      () => _dio.post<dynamic>(Endpoints.buyer.jobs.acceptBid(jobId, bidId), data: {'price_tier_id': ?tierId}),
    );
    return AcceptResult.fromJson(data);
  }

  PageOf<T> _page<T>(Map<String, dynamic> data, T Function(Map<String, dynamic>) parse, int page) => PageOf(
        results: [for (final raw in (data['results'] as List? ?? const [])) parse(raw as Map<String, dynamic>)],
        count: data['count'] as int? ?? 0,
        page: data['page'] as int? ?? page,
        totalPages: data['total_pages'] as int? ?? 1,
      );

  Future<Map<String, dynamic>> _guard(Future<Response<dynamic>> Function() call) async {
    try {
      final data = (await call()).data;
      return data is Map<String, dynamic> ? data : const {};
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final body = e.response?.data;
      if (status == 404) throw const JobException(message: "We couldn't find that job.", notFound: true);
      if (status == 400 || status == 403) {
        if (body is String && body.isNotEmpty) throw JobException(message: body);
        if (body is Map) {
          final fields = <String, String>{};
          String? general;
          body.forEach((key, value) {
            final text = _text(value);
            if (text.isEmpty) return;
            if (key == 'detail' || key == 'non_field_errors') {
              general = text;
            } else {
              fields['$key'] = text;
            }
          });
          if (general != null || fields.isNotEmpty) throw JobException(fields: fields, message: general);
        }
      }
      rethrow;
    }
  }

  String _text(Object? v) => switch (v) {
        String s => s,
        List l => l.map(_text).where((s) => s.isNotEmpty).join(' '),
        Map m => m.values.map(_text).where((s) => s.isNotEmpty).join(' '),
        _ => '',
      };
}
