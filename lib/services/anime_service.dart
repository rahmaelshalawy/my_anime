import 'package:dio/dio.dart';
import 'package:myanime_1/core/api_client.dart';
import 'package:myanime_1/core/api_exception.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/models/anime_page.dart';

/// Talks to the Kitsu anime endpoint. Returns models or throws ApiException.
class AnimeService {
  /// 20 is the maximum page size Kitsu allows.
  static const int pageSize = 20;

  /// Ask only for the fields the screens show.
  static const String _fields =
      'canonicalTitle,synopsis,averageRating,episodeCount,posterImage';

  final Dio _dio = ApiClient.instance.dio;

  /// One page of anime. Optional text search and status filter.
  Future<AnimePage> fetchPage({
    required int page,
    String? text,
    String? status,
  }) {
    return _get('/anime', {
      'page[limit]': pageSize,
      'page[offset]': page * pageSize,
      'fields[anime]': _fields,
      if (text != null && text.isNotEmpty) 'filter[text]': text,
      if (status != null) 'filter[status]': status,
    });
  }

  /// Loads several anime in ONE request: GET /anime?filter[id]=1,5,11
  /// Note: Kitsu returns at most pageSize (20) items per request.
  Future<List<Anime>> fetchByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final page = await _get('/anime', {
      'filter[id]': ids.join(','),
      'page[limit]': pageSize,
      'fields[anime]': _fields,
    });
    return page.animes;
  }

  Future<AnimePage> _get(String path, Map<String, dynamic> query) async {
    try {
      final response = await _dio.get(path, queryParameters: query);
      final body = ApiClient.decodeBody(response.data);
      if (body is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response from the server.');
      }
      return AnimePage.fromJson(body);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Failed to read data from the server.');
    }
  }
}
