import 'package:dio/dio.dart';
import 'package:velo_app/features/navigation/data/models/route_model.dart';
import 'package:velo_app/features/navigation/data/models/route_request_model.dart';

class RouteProvider {
  final Dio dio;

  RouteProvider({
    required this.dio,
  });

  Future<RouteModel> getRoute({
    required RouteRequestModel request,
    CancelToken? cancelToken,
  }) async {
    final response = await dio.post(
      '/route',
      data: request.toJson(),
      cancelToken: cancelToken,
    );

    return RouteModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}
