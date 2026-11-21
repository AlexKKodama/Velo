import 'package:dio/dio.dart';
import 'package:velo_app/features/search/data/models/mapbox_retrieve_response.dart';
import 'package:velo_app/features/search/data/models/mapbox_suggest_response.dart';

class MapboxProvider {
  final Dio dio;
  final String accessToken;

  MapboxProvider({
    required this.dio,
    required this.accessToken,
  });

  static const _baseUrl =
      'https://api.mapbox.com/search/searchbox/v1';

  Future<MapboxSuggestResponse> suggest({
    required String query,
    required String sessionToken,
    CancelToken? cancelToken,
  }) async {
    final response = await dio.get(
      '$_baseUrl/suggest',
      queryParameters: {
        'q': query,
        'session_token': sessionToken,
        'access_token': accessToken,
        'language': 'pt',
        'limit': 5,
      },
      cancelToken: cancelToken,
    );

    return MapboxSuggestResponse.fromJson(response.data!);
  }

  Future<MapboxRetrieveResponse> retrieve({
    required String mapboxId,
    required String sessionToken,
    CancelToken? cancelToken,
  }) async {
    final response = await dio.get(
      '$_baseUrl/retrieve/${Uri.encodeComponent(mapboxId)}',
      queryParameters: {
        'session_token': sessionToken,
        'access_token': accessToken,
      },
      cancelToken: cancelToken,
    );

    return MapboxRetrieveResponse.fromJson(response.data!);
  }
}
